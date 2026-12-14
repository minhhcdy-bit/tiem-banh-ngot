require('dotenv').config();
const express=require('express'), sql=require('mssql'), cors=require('cors'), crypto=require('node:crypto'), fs=require('node:fs/promises'), path=require('node:path');
const app=express(); const port=Number(process.env.PORT||3000); const token=process.env.ADMIN_TOKEN||'';
if(!/^[a-f0-9]{64}$/i.test(token)) throw Error('ADMIN_TOKEN must be 64 random hex characters');
const mediaDir=path.join(__dirname,'uploads');
app.use('/api/public',cors());
app.use('/media',cors());
const adminCors=cors({origin:process.env.ADMIN_ORIGIN||'http://localhost:8081'});
app.use((req,res,next)=>req.path.startsWith('/api/public/')||req.path.startsWith('/media/')?next():adminCors(req,res,next));
app.use(express.json({limit:'32mb'}));
app.use('/media',express.static(mediaDir,{setHeaders:r=>r.setHeader('X-Content-Type-Options','nosniff')}));
function auth(req,res,next){const a=Buffer.from(req.get('authorization')||''), b=Buffer.from('Bearer '+token);if(a.length!==b.length||!crypto.timingSafeEqual(a,b))return res.status(401).json({error:'Unauthorized'});next();}
let pool;
app.get('/health',async(req,res)=>{await pool.request().query('SELECT 1');res.json({ok:true});});
app.get('/api/admin/state',auth,async(req,res)=>{const r=await pool.request().query('SELECT Payload FROM dbo.AdminState WHERE Id=1');res.json({state:r.recordset.length?JSON.parse(r.recordset[0].Payload):null});});
app.post('/api/admin/media',auth,async(req,res)=>{const {data}=req.body||{};const m=typeof data==='string'&&/^data:(image\/(?:png|jpeg|webp|gif)|video\/mp4);base64,([A-Za-z0-9+/=]+)$/.exec(data);if(!m)return res.status(400).json({error:'Unsupported file'});const buf=Buffer.from(m[2],'base64');if(buf.length>20*1024*1024)return res.status(413).json({error:'Max 20 MB'});const mime=m[1];const valid=mime==='image/png'?buf.subarray(0,8).equals(Buffer.from('89504e470d0a1a0a','hex')):mime==='image/jpeg'?buf.subarray(0,3).equals(Buffer.from('ffd8ff','hex')):mime==='image/gif'?/^GIF8[79]a$/.test(buf.subarray(0,6).toString()):mime==='image/webp'?buf.subarray(0,4).toString()==='RIFF'&&buf.subarray(8,12).toString()==='WEBP':buf.subarray(4,8).toString()==='ftyp';if(!valid)return res.status(400).json({error:'Invalid file signature'});const ext={'image/png':'png','image/jpeg':'jpg','image/webp':'webp','image/gif':'gif','video/mp4':'mp4'}[mime];const name=crypto.randomUUID()+'.'+ext;await fs.writeFile(path.join(mediaDir,name),buf,{flag:'wx'});res.status(201).json({path:'/media/'+name});});
app.put('/api/admin/state',auth,async(req,res)=>{const s=req.body;if(!s||!Array.isArray(s.products)||!Array.isArray(s.uploads)||!Array.isArray(s.history)||!s.replacements||!s.policies||!s.contact)return res.status(400).json({error:'Invalid state'});const ids=new Set();for(const p of s.products){if(typeof p.id!=='string'||!p.id.trim()||typeof p.name!=='string'||!p.name.trim()||ids.has(p.id)||!Array.isArray(p.photos))return res.status(400).json({error:'Invalid product or duplicate ID'});ids.add(p.id);}if(s.uploads.some(u=>typeof u.data!=='string'||u.data.startsWith('data:')))return res.status(400).json({error:'Upload files first'});await pool.request().input('payload',sql.NVarChar(sql.MAX),JSON.stringify(s)).query('SET XACT_ABORT ON; BEGIN TRAN; UPDATE dbo.AdminState WITH (UPDLOCK,SERIALIZABLE) SET Payload=@payload,UpdatedAt=SYSUTCDATETIME() WHERE Id=1; IF @@ROWCOUNT=0 INSERT dbo.AdminState(Id,Payload) VALUES(1,@payload); COMMIT;');res.json({ok:true});});
// Public catalogue: never expose admin state, contact records or audit logs.
app.get('/api/public/products',async(req,res,next)=>{try{
 const r=await pool.request().query('SELECT Payload FROM dbo.AdminState WHERE Id=1');
 if(!r.recordset.length)return res.json({initialized:false,products:[]});
 const s=JSON.parse(r.recordset[0].Payload);const uploads=new Map((s.uploads||[]).map(u=>[u.id,u.data]));
 const resolve=ref=>{if(typeof ref!=='string')return null;const v=ref.startsWith('upload::')?uploads.get(ref.slice(8)):ref;if(typeof v!=='string')return null;if(/^assets\/[\w./-]+$/i.test(v)&&!v.includes('..'))return v;try{const u=new URL(v,'http://localhost:3000');if(/^\/media\/[a-f0-9-]+\.(png|jpg|webp|gif)$/i.test(u.pathname))return u.pathname;if(u.protocol==='https:')return v;}catch{}return null;};
 const products=(s.products||[]).filter(p=>['Dự kiến hiển thị','Hiển thị (bản nháp)','Hiển thị (bản nhập)'].includes(p.status)).map(p=>({id:p.id,name:p.name,category:p.category,description:p.description||'',photos:p.photos.map(resolve).filter(Boolean)})).filter(p=>p.photos.length);
 res.set('Cache-Control','no-store').json({initialized:true,products});
 }catch(e){next(e);}});
app.use((err,req,res,next)=>{console.error(err.message);res.status(err.status||500).json({error:'Request failed'});});
(async()=>{await fs.mkdir(mediaDir,{recursive:true});pool=await sql.connect({server:process.env.DB_SERVER||'localhost',port:Number(process.env.DB_PORT||1433),database:process.env.DB_DATABASE||'NGOT',user:process.env.DB_USER,password:process.env.DB_PASSWORD,options:{encrypt:process.env.DB_ENCRYPT==='true',trustServerCertificate:process.env.DB_TRUST_CERT==='true'}});app.listen(port,'127.0.0.1',()=>console.log('NGOT API http://localhost:'+port));})().catch(e=>{console.error(e.message);process.exit(1)});
