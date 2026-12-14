import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'admin_page.dart';

const ngotApi='http://localhost:3000';
const ngotRoles={'owner':'Chủ cửa hàng','manager':'Quản lý','consultant':'Tư vấn','baker':'Làm bánh','content':'Nội dung'};
Future<Map<String,dynamic>> ngotAuthRequest(String method,String path,{String token='',Object? data}) async {
 final uri=Uri.parse('$ngotApi$path');
 final headers={'Content-Type':'application/json',if(token.isNotEmpty)'Authorization':'Bearer $token'};
 final r=await (method=='GET'?http.get(uri,headers:headers):method=='PUT'?http.put(uri,headers:headers,body:jsonEncode(data)):method=='DELETE'?http.delete(uri,headers:headers):http.post(uri,headers:headers,body:jsonEncode(data))).timeout(const Duration(seconds:20));
 Map body;
 try{body=jsonDecode(r.body) as Map;}catch(_){throw Exception('API ${r.statusCode}: Phản hồi máy chủ không hợp lệ');}
 if(r.statusCode>=300)throw Exception('API ${r.statusCode}: ${body['error'] ?? 'Không thực hiện được yêu cầu'}');
 return Map<String,dynamic>.from(body);
}
class NgotLogin extends StatefulWidget {const NgotLogin({super.key});@override State<NgotLogin> createState()=>_NgotLoginState();}
class _NgotLoginState extends State<NgotLogin>{
 final name=TextEditingController(), password=TextEditingController(), setupToken=TextEditingController();
 List<String> permissions=[]; String token='',role='',username='',error=''; bool setup=false,busy=true,ready=false,show=false;
 @override void initState(){super.initState();check();}
 @override void dispose(){name.dispose();password.dispose();setupToken.dispose();super.dispose();}
 Future<void> check()async{setState(()=>busy=true);try{final r=await ngotAuthRequest('GET','/api/auth/setup');if(mounted)setState((){setup=r['needed']==true;ready=true;error='';});}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> submit()async{if(busy)return;setState((){busy=true;error='';});try{final u=name.text.trim().toLowerCase(),p=password.text;if(setup){await ngotAuthRequest('POST','/api/auth/setup',data:{'username':u,'password':p,'token':setupToken.text.trim()});setupToken.clear();if(mounted)setState(()=>setup=false);}final r=await ngotAuthRequest('POST','/api/auth/login',data:{'username':u,'password':p});password.clear();if(mounted)setState((){token=r['token'] as String;role=r['role'] as String;username=r['username'] as String;permissions=List<String>.from(r['permissions'] as List);});}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> logout()async{try{await ngotAuthRequest('POST','/api/admin/logout',token:token);}catch(_){}if(mounted)setState((){token='';role='';password.clear();});}
 @override Widget build(BuildContext context){if(token.isNotEmpty)return AdminPage(key:ValueKey(token),sessionToken:token,role:role,username:username,permissions:permissions,onLogout:logout);return Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),child:Card(child:Padding(padding:const EdgeInsets.all(28),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Image.asset('assets/logo.png',height:110),const SizedBox(height:16),Text(setup?'Tạo tài khoản chủ cửa hàng':'Đăng nhập quản trị',textAlign:TextAlign.center,style:const TextStyle(fontSize:26)),if(setup)const Text('Thiết lập một lần. Dùng ADMIN_TOKEN trong .env để xác thực, mật khẩu mới ít nhất 10 ký tự.'),const SizedBox(height:20),TextField(controller:name,enabled:!busy,decoration:const InputDecoration(labelText:'Tên đăng nhập (a-z, 0-9, _, ., -)')),TextField(controller:password,enabled:!busy,obscureText:!show,decoration:InputDecoration(labelText:'Mật khẩu',suffixIcon:IconButton(onPressed:()=>setState(()=>show=!show),icon:Icon(show?Icons.visibility_off:Icons.visibility))),onSubmitted:(_){if(ready)submit();}),if(setup)TextField(controller:setupToken,obscureText:true,enabled:!busy,decoration:const InputDecoration(labelText:'ADMIN_TOKEN thiết lập')),const SizedBox(height:20),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),if(busy)const LinearProgressIndicator(),FilledButton(onPressed:busy?null:ready?submit:check,child:Text(!ready?'Thử kết nối':setup?'Tạo tài khoản và đăng nhập':'Đăng nhập'))])))))));}
}
class NgotAccounts extends StatefulWidget{final String token;final bool audit;const NgotAccounts({super.key,required this.token,this.audit=false});@override State<NgotAccounts> createState()=>_NgotAccountsState();}
class _NgotAccountsState extends State<NgotAccounts>{List<Map<String,dynamic>> rows=[];String error='';bool busy=false;
 @override void initState(){super.initState();load();}
 Future<void> load()async{if(busy)return;setState((){busy=true;error='';});try{final r=await ngotAuthRequest('GET',widget.audit?'/api/admin/audit':'/api/admin/users',token:widget.token);if(mounted)setState(()=>rows=(r[widget.audit?'events':'users'] as List).map((v)=>Map<String,dynamic>.from(v as Map)).toList());}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> edit([Map<String,dynamic>? row]) async {
  final name=TextEditingController(text:row?['Username'] as String? ?? ''),pass=TextEditingController();
  String role=row?['Role'] as String? ?? 'consultant', dialogError='';
  bool active=row?['Active']==true||row==null, saving=false;
  try{
   final result=await showDialog<bool>(context:context,barrierDismissible:false,builder:(c)=>StatefulBuilder(builder:(c,update)=>PopScope(canPop:!saving,child:AlertDialog(
    title:Text(row==null?'Tạo tài khoản':'Sửa tài khoản'),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
     TextField(controller:name,enabled:row==null&&!saving,decoration:const InputDecoration(labelText:'Tên đăng nhập',helperText:'3–40 ký tự: a-z, 0-9, _, ., -')),
     TextField(controller:pass,enabled:!saving,obscureText:true,decoration:InputDecoration(labelText:row==null?'Mật khẩu (ít nhất 10 ký tự)':'Mật khẩu mới (bỏ trống để giữ)')),
     DropdownButton<String>(value:role,items:ngotRoles.entries.where((e)=>e.key!='owner').map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:saving?null:(v)=>update(()=>role=v!)),
     if(row!=null)SwitchListTile(title:const Text('Hoạt động'),value:active,onChanged:saving?null:(v)=>update(()=>active=v)),
     if(dialogError.isNotEmpty)Text(dialogError,style:const TextStyle(color:Colors.red)),if(saving)const LinearProgressIndicator()])),
    actions:[TextButton(onPressed:saving?null:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:saving?null:()async{
     final u=name.text.trim().toLowerCase(),p=pass.text;
     if(!RegExp(r'^[a-z0-9_.-]{3,40}$').hasMatch(u)||u=='admin'){update(()=>dialogError='Tên đăng nhập không hợp lệ hoặc được dành riêng');return;}
     if((row==null||p.isNotEmpty)&&(p.length<10||p.length>128)){update(()=>dialogError='Mật khẩu phải từ 10 đến 128 ký tự');return;}
     update((){saving=true;dialogError='';});
     try{await ngotAuthRequest(row==null?'POST':'PUT',row==null?'/api/admin/users':'/api/admin/users/${Uri.encodeComponent(u)}',token:widget.token,data:{'username':u,'role':role,'active':active,if(row==null||p.isNotEmpty)'password':p});if(c.mounted){update(()=>saving=false);Navigator.pop(c,true);}}
     catch(e){if(c.mounted)update((){saving=false;dialogError='$e';});}
    },child:const Text('Lưu'))]))));
   if(result==true&&mounted)await load();
  }finally{name.dispose();pass.dispose();}
 }
 Future<void> deleteEmployee(Map<String,dynamic> row) async {
  final u='${row['Username']}';
  if(row['Role']=='owner'||u.toLowerCase()=='admin')return;
  final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text('Xóa tài khoản $u?'),content:const Text('Nhân viên sẽ không thể đăng nhập nữa. Lịch sử giao dịch và nhật ký được giữ lại. Tên đăng nhập không thể tái sử dụng.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.red.shade700),onPressed:()=>Navigator.pop(c,true),child:const Text('Xóa tài khoản'))]));
  if(confirmed!=true||!mounted)return;
  setState((){busy=true;error='';});
  try{await ngotAuthRequest('DELETE','/api/admin/users/${Uri.encodeComponent(u)}',token:widget.token);if(mounted){setState(()=>busy=false);await load();}}
  catch(e){if(mounted)setState((){busy=false;error='$e';});}
 }
 Future<void> editPermissions(Map<String,dynamic> row) async {
 final selected=Set<String>.from(row['EffectivePermissions'] as List);
 bool useDefault=row['Permissions']==null;
 const labels={'cms':'Sản phẩm, hình ảnh và nội dung website','orders':'Xem đơn hàng và thông tin khách hàng','order_edit':'Cập nhật đơn hàng và báo giá','payment_history':'Xem lịch sử thanh toán','payment_record':'Ghi nhận tiền cọc và thanh toán','calendar':'Xem lịch nhận bánh','reports':'Xem doanh thu và báo cáo','excel':'Xuất Excel (gồm thông tin khách và giao dịch)','audit':'Xem nhật ký hoạt động','backup':'Xem trạng thái sao lưu (chỉ đọc)'};
 final result=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,update)=>AlertDialog(title:Text("Quyền: ${row['Username']}"),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[SwitchListTile(title:const Text('Dùng quyền mặc định theo vai trò'),value:useDefault,onChanged:(v)=>update(()=>useDefault=v)),Text('Quyền được cấp: ${selected.length}/${labels.length}'),for(final e in labels.entries)CheckboxListTile(title:Text(e.value),value:selected.contains(e.key),onChanged:useDefault?null:(v)=>update((){if(v==true){selected.add(e.key);if(['order_edit','payment_history','payment_record'].contains(e.key))selected.add('orders');if(e.key=='payment_record')selected.add('payment_history');if(e.key=='excel')selected.add('reports');}else{selected.remove(e.key);if(e.key=='orders')selected.removeAll(['order_edit','payment_history','payment_record']);if(e.key=='payment_history')selected.remove('payment_record');if(e.key=='reports')selected.remove('excel');}})),const Text('Thay đổi quyền sẽ thu hồi phiên đăng nhập của nhân viên.') ])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Lưu quyền'))])));
 if(result!=true||!mounted)return;
 try{await ngotAuthRequest('PUT',"/api/admin/permissions/${Uri.encodeComponent('${row['Username']}')}",token:widget.token,data:{'permissions':useDefault?null:selected.toList()});if(mounted)await load();}catch(e){if(mounted)setState(()=>error='$e');}
 }
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Wrap(spacing:12,children:[if(!widget.audit)FilledButton(onPressed:busy?null:()=>edit(),child:const Text('Tạo tài khoản')),OutlinedButton(onPressed:busy?null:load,child:const Text('Làm mới'))]),if(busy)const LinearProgressIndicator(),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),for(final r in rows)Card(child:ListTile(title:Text('${r['Username']}'),subtitle:Text(widget.audit?'${r['Action']} • ${r['CreatedAt']}':'${ngotRoles[r['Role']]} • ${r['Active']==true?'Hoạt động':'Đã khóa'}'),trailing:widget.audit||r['Role']=='owner'||'${r['Username']}'.toLowerCase()=='admin'?null:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(tooltip:'Phân quyền',icon:const Icon(Icons.security),onPressed:busy?null:()=>editPermissions(r)),IconButton(tooltip:'Sửa tài khoản',icon:const Icon(Icons.edit),onPressed:busy?null:()=>edit(r)),IconButton(tooltip:'Xóa tài khoản',icon:const Icon(Icons.delete_outline,color:Colors.red),onPressed:busy?null:()=>deleteEmployee(r))])))]);
}
