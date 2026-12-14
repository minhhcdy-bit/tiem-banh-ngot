import 'ngot_stage10.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
// NGOT_VND_INPUT_V1
String _ngotVndFormat(String digits) {
  if (digits.isEmpty) return '';
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
int? _ngotVndParse(String value) {
  final text = value.trim();
  if (!RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+)$').hasMatch(text)) return null;
  return int.tryParse(text.replaceAll('.', ''));
}
String _ngotVndInitial(Object? value) {
  if (value == null) return '0';
  if (value is num && value.isFinite && value >= 0 && value == value.truncateToDouble()) {
    return _ngotVndFormat(value.toInt().toString());
  }
  final raw = value.toString();
  final parsed = _ngotVndParse(raw);
  return parsed == null ? raw : _ngotVndFormat(parsed.toString());
}
class _NgotVndFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!newValue.composing.isCollapsed) return newValue;
    if (!RegExp(r'^[0-9.]*$').hasMatch(newValue.text)) return oldValue;
    var digits = newValue.text.replaceAll('.', '');
    if (digits.length > 10) return oldValue;
    final offset = newValue.selection.extentOffset.clamp(0, newValue.text.length).toInt();
    var before = newValue.text.substring(0, offset).replaceAll('.', '').length;
    // Backspace on a grouping separator should remove the previous digit.
    if (oldValue.text.length == newValue.text.length + 1 &&
        digits == oldValue.text.replaceAll('.', '') && before > 0 &&
        oldValue.selection.isCollapsed && offset < oldValue.text.length &&
        oldValue.text[offset] == '.' && oldValue.selection.extentOffset == offset + 1) {
      digits = digits.substring(0, before - 1) + digits.substring(before);
      before--;
    }
    final formatted = _ngotVndFormat(digits);
    var cursor = 0;
    var seen = 0;
    while (cursor < formatted.length && seen < before) {
      if (formatted[cursor] != '.') seen++;
      cursor++;
    }
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: cursor));
  }
}
class NgotOrders extends StatefulWidget {
 final String base,token; final int mode; final bool readOnly,canEdit,canHistory,canRecord;
 const NgotOrders({super.key,required this.base,required this.token,required this.mode,this.readOnly=false,this.canEdit=true,this.canHistory=true,this.canRecord=true});
 @override State<NgotOrders> createState()=>_NgotOrdersState();
}
class _NgotOrdersState extends State<NgotOrders>{
 static const statuses=['Mới','Đang tư vấn','Đã xác nhận','Đang làm','Sẵn sàng','Hoàn thành','Đã hủy'];
 DateTime month=DateTime(DateTime.now().year,DateTime.now().month); DateTime? selected;
 String iso(DateTime d)=>d.toIso8601String().substring(0,10);
 List<Map<String,dynamic>> rows=[]; bool busy=false; String error='',search='';
 Map<String,String> get headers=>{'Authorization':'Bearer ${widget.token.trim()}','Content-Type':'application/json'};
 Uri url([String suffix=''])=>Uri.parse('${widget.base.trim().replaceFirst(RegExp(r'/+$'),'')}/api/admin/requests$suffix');
 @override void initState(){super.initState();load();}
 Future<void> load() async {if(busy)return;setState((){busy=true;error='';});try{if(widget.token.trim().isEmpty)throw Exception('Nhập ADMIN_TOKEN trong Cài đặt trước.');final r=await http.get(widget.mode==6?url().replace(path:'/api/admin/calendar',queryParameters:{'start':iso(month),'end':iso(DateTime(month.year,month.month+1))}):url(),headers:headers).timeout(const Duration(seconds:20));if(r.statusCode!=200)throw Exception('API ${r.statusCode}');final list=(jsonDecode(r.body) as Map)['requests'] as List;if(mounted)setState(()=>rows=list.map((v)=>Map<String,dynamic>.from(v as Map)).toList());}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}}
 String date(Map r)=>('${r['PickupDate']??''}').split('T').first;
 Future<List<String>> photos(String id) async {final r=await http.get(url('/$id/photos'),headers:headers).timeout(const Duration(seconds:20));if(r.statusCode!=200)throw Exception('API ${r.statusCode}');return ((jsonDecode(r.body) as Map)['photos'] as List).cast<String>();}
 Future<void> edit(Map<String,dynamic> r) async {final images=photos('${r['Id']}');String status=r['Status'] as String;final q=TextEditingController(text:_ngotVndInitial(r['Quote'])),d=TextEditingController(text:_ngotVndInitial(r['Deposit']));try{final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,update)=>AlertDialog(title:const Text('Chi tiết yêu cầu'),content:SizedBox(width:520,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('${r['Customer']} • ${r['Phone']}'),Text('${date(r)} • ${r['PickupTime']}'),const Divider(),Text('${r['Detail']}'),FutureBuilder<List<String>>(future:images,builder:(context,snapshot){if(snapshot.hasError)return const Text('Không tải được ảnh mẫu');if(!snapshot.hasData)return const LinearProgressIndicator();return Wrap(spacing:8,runSpacing:8,children:[for(final data in snapshot.data!)InkWell(onTap:()=>showDialog<void>(context:context,builder:(c)=>Dialog(child:InteractiveViewer(child:Image.memory(base64Decode(data.split(',').last))))),child:Image.memory(base64Decode(data.split(',').last),width:110,height:110,fit:BoxFit.cover))]);}),const Divider(),DropdownButton<String>(isExpanded:true,value:status,items:statuses.map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>update(()=>status=v!)),TextField(controller:q,keyboardType:TextInputType.number,inputFormatters:[_NgotVndFormatter()],onChanged:(_)=>update((){}),decoration:const InputDecoration(labelText:'Báo giá (đ)')),TextField(controller:d,readOnly:true,keyboardType:TextInputType.number,inputFormatters:[_NgotVndFormatter()],onChanged:(_)=>update((){}),decoration:const InputDecoration(labelText:'Tiền đã thu (đ)')),const Padding(padding:EdgeInsets.only(top:8),child:Text('Để nhập tiền cọc hoặc thanh toán thêm, chọn Lưu và nhập tiền cọc bên dưới.')),const SizedBox(height:16),Builder(builder:(context){final a=_ngotVndParse(q.text),b=_ngotVndParse(d.text);if(a==null||b==null||b>a||a>1000000000)return const Text('Nhập số tiền hợp lệ (tối đa 1 tỷ đồng), tiền cọc không vượt báo giá.',style:TextStyle(color:Colors.red));return Text('Số tiền còn phải thanh toán: ${_ngotVndFormat((a-b).toString())} đ',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600));})]))),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Hủy')),if(widget.canRecord&&widget.canHistory)TextButton(onPressed:(){final a=_ngotVndParse(q.text),b=_ngotVndParse(d.text);if(a==null||b==null||a<=b||a>1000000000||status=='Đã hủy'){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Cần báo giá lớn hơn số đã thu và đơn chưa hủy.')));return;}Navigator.pop(c,{'status':status,'quote':a,'deposit':b,'openPayment':true});},child:const Text('Lưu và nhập tiền cọc')),FilledButton(onPressed:(){final a=_ngotVndParse(q.text),b=_ngotVndParse(d.text);if(a==null||b==null||a<0||b<0||b>a||a>1000000000){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Kiểm tra báo giá và tiền cọc.')));return;}Navigator.pop(c,{'status':status,'quote':a,'deposit':b});},child:const Text('Lưu'))])));if(result==null||!mounted)return;final openPayment=result.remove('openPayment')==true;final response=await http.put(url('/${r['Id']}'),headers:headers,body:jsonEncode(result)).timeout(const Duration(seconds:20));if(response.statusCode!=200)throw Exception('API ${response.statusCode}');if(mounted&&openPayment){await showDialog<void>(context:context,barrierDismissible:false,builder:(c)=>NgotPayments(base:widget.base,token:widget.token,id:'${r['Id']}',canRecord:widget.canRecord));}if(mounted)await load();}catch(e){if(mounted)setState(()=>error=e.toString());}finally{q.dispose();d.dispose();}}
 Widget calendar(){final offset=month.weekday-1, days=DateTime(month.year,month.month+1,0).day;return Column(children:[Row(children:[IconButton(onPressed:busy?null:()=>move(-1),icon:const Icon(Icons.chevron_left)),Expanded(child:Text('Tháng ${month.month}/${month.year}',textAlign:TextAlign.center)),IconButton(onPressed:busy?null:()=>move(1),icon:const Icon(Icons.chevron_right))]),Row(children:[for(final d in ['T2','T3','T4','T5','T6','T7','CN'])Expanded(child:Text(d,textAlign:TextAlign.center))]),for(var w=0;w<(offset+days+6)~/7;w++)Row(children:[for(var j=0;j<7;j++)Expanded(child:cell(w*7+j-offset+1,days))]),TextButton(onPressed:()=>setState(()=>selected=null),child:const Text('Xem cả tháng'))]);}
 void move(int step){setState((){month=DateTime(month.year,month.month+step);selected=null;rows=[];});load();}
 Widget cell(int n,int days){if(n<1||n>days)return const SizedBox(height:68);final d=DateTime(month.year,month.month,n);final count=rows.where((r)=>date(r)==iso(d)).length;return Padding(padding:const EdgeInsets.all(2),child:InkWell(onTap:()=>setState(()=>selected=d),child:Container(height:64,decoration:BoxDecoration(color:selected==d?const Color(0xFFEBC2B6):count>0?const Color(0xFFF7E4D0):const Color(0xFFFFFDF9),borderRadius:BorderRadius.circular(8)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('$n'),if(count>0)Text('$count đơn',style:const TextStyle(fontSize:11))]))));}
 @override Widget build(BuildContext context){final visible=rows.where((r){final s=r['Status'];final match=widget.mode==5?['Mới','Đang tư vấn'].contains(s):widget.mode==4?!['Mới','Đang tư vấn'].contains(s):widget.mode==6?['Đã xác nhận','Đang làm','Sẵn sàng','Hoàn thành'].contains(s):true;return match&&'${r['Customer']} ${r['Phone']} ${r['ProductName']} ${r['Id']}'.toLowerCase().contains(search.toLowerCase());}).toList();if(widget.mode==6&&selected!=null)visible.removeWhere((r)=>date(r)!=iso(selected!));if(widget.mode==6)visible.sort((a,b)=>('${date(a)} ${a['PickupTime']}').compareTo('${date(b)} ${b['PickupTime']}'));final customers=<String,Map<String,dynamic>>{};for(final r in visible){customers.putIfAbsent('${r['Phone']}',()=>r);}return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[if(widget.mode==6)calendar(),Row(children:[Expanded(child:TextField(onChanged:(s)=>setState(()=>search=s),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Tìm tên, điện thoại, mẫu bánh...'))),IconButton(onPressed:busy?null:load,icon:const Icon(Icons.refresh))]),if(busy)const LinearProgressIndicator(),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),const SizedBox(height:12),Text('${widget.mode==7?customers.length:visible.length} kết quả${widget.mode==6?' trong lịch':' (tối đa 500 yêu cầu gần nhất)'}'),if(widget.mode==7)for(final r in customers.values)Card(child:ListTile(title:Text('${r['Customer']}'),subtitle:Text('${r['Phone']}'),trailing:Text('${visible.where((x)=>x['Phone']==r['Phone']).length} yêu cầu')))else for(final r in visible)Card(child:ListTile(title:Text(widget.readOnly?'${r['ProductName']}':'${r['ProductName']} — ${r['Customer']}'),subtitle:Text(widget.readOnly?'${date(r)} ${r['PickupTime']} • ${r['Status']} • SL ${r['Quantity']}':'${date(r)} ${r['PickupTime']} • ${r['Status']}\n${r['Phone']} • SL ${r['Quantity']} • Báo giá ${_ngotVndInitial(r['Quote'])} đ • Đã thu ${_ngotVndInitial(r['Deposit'])} đ'),isThreeLine:true,trailing:widget.readOnly||!widget.canHistory?const Icon(Icons.visibility_outlined):IconButton(tooltip:'Lịch sử thanh toán',icon:const Icon(Icons.payments_outlined),onPressed:busy?null:()async{await showDialog<void>(context:context,barrierDismissible:false,builder:(c)=>NgotPayments(base:widget.base,token:widget.token,id:'${r['Id']}',canRecord:widget.canRecord));if(mounted)await load();}),onTap:busy?null:widget.readOnly||!widget.canEdit?()=>showDialog<void>(context:context,builder:(c)=>AlertDialog(title:Text('${r['ProductName']}'),content:SingleChildScrollView(child:Text('${r['Detail']}')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Đóng'))])):()=>edit(r))),if(!busy&&visible.isEmpty&&error.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('Chưa có dữ liệu.'))]);}
}
