import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ngot_stage10_stub.dart' if (dart.library.html) 'ngot_stage10_web.dart';
export 'ngot_stage10_stub.dart' if (dart.library.html) 'ngot_stage10_web.dart';
String stage10Money(Object? v)=>(num.tryParse('$v')??0).toInt().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(_)=>'.')+' đ';
String stage10Date(Object? v){final d=DateTime.tryParse('$v');return d==null?'$v':d.toUtc().add(const Duration(hours:7)).toIso8601String().substring(0,19).replaceFirst('T',' ');}
Future<Map<String,dynamic>> stage10Request(String base,String token,String path,{Map<String,dynamic>? data})async{
 final uri=Uri.parse('${base.trim().replaceFirst(RegExp(r'/+$'),'')}$path');final h={'Authorization':'Bearer $token','Content-Type':'application/json'};
 final r=await (data==null?http.get(uri,headers:h):http.post(uri,headers:h,body:jsonEncode(data))).timeout(const Duration(seconds:20));final body=jsonDecode(r.body) as Map;if(r.statusCode>=300)throw Exception('API ${r.statusCode}: ${body['error']}');return Map<String,dynamic>.from(body);
}
class NgotNotifications extends StatefulWidget{
 final String base,token;final VoidCallback openOrders;
 const NgotNotifications({super.key,required this.base,required this.token,required this.openOrders});
 @override State<NgotNotifications> createState()=>_NgotNotificationsState();
}
class _NgotNotificationsState extends State<NgotNotifications>{
 Timer? timer;bool busy=false,sound=false,initialized=false;String error='';final seen=<String>{},known=<String>{};List<Map<String,dynamic>> items=[];
 int get unread=>items.where((r)=>!seen.contains('${r['Id']}')).length;
 @override void initState(){super.initState();poll();timer=Timer.periodic(const Duration(seconds:10),(_)=>poll());}
 @override void dispose(){timer?.cancel();super.dispose();}
 Future<void> poll()async{if(busy)return;busy=true;try{final r=await stage10Request(widget.base,widget.token,'/api/admin/notifications');final rows=(r['items'] as List).map((v)=>Map<String,dynamic>.from(v as Map)).toList();if(!mounted)return;final fresh=rows.any((r)=>!known.contains('${r['Id']}'));setState((){items=rows;known.addAll(rows.map((r)=>'${r['Id']}'));error='';});if(initialized&&fresh&&sound){try{await ngotSound();}catch(_){if(mounted)setState(()=>sound=false);}}initialized=true;}catch(e){if(mounted)setState(()=>error='$e');}finally{busy=false;}}
 Future<void> toggle()async{if(sound){setState(()=>sound=false);return;}try{await ngotSound();if(mounted)setState(()=>sound=true);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Trình duyệt không cho phát âm thanh.')));}}
 Future<void> open()async{await poll();if(!mounted)return;final go=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Yêu cầu đặt bánh mới'),content:SizedBox(width:420,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[if(error.isNotEmpty)Text(error),if(items.isEmpty)const Text('Không có yêu cầu mới'),for(final r in items)ListTile(leading:Icon(seen.contains('${r['Id']}')?Icons.done:Icons.fiber_new),title:Text('${r['ProductName']}'),subtitle:Text(stage10Date(r['CreatedAt'])),onTap:()=>Navigator.pop(c,true))]))),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Đánh dấu đã đọc')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Mở danh sách yêu cầu'))]));if(!mounted||go==null)return;setState(()=>seen.addAll(items.map((r)=>'${r['Id']}')));if(go)widget.openOrders();}
 @override Widget build(BuildContext context)=>Wrap(spacing:8,crossAxisAlignment:WrapCrossAlignment.center,children:[OutlinedButton.icon(onPressed:open,icon:const Icon(Icons.notifications_outlined),label:Text('Thông báo ($unread)')),IconButton(tooltip:sound?'Tắt âm thanh':'Bật và thử âm thanh',onPressed:toggle,icon:Icon(sound?Icons.volume_up:Icons.volume_off)),if(error.isNotEmpty)const Text('Thông báo mất kết nối',style:TextStyle(color:Colors.red))]);
}
class NgotPayments extends StatefulWidget{
 final String base,token,id;final bool canRecord;const NgotPayments({super.key,required this.base,required this.token,required this.id,this.canRecord=true});
 @override State<NgotPayments> createState()=>_NgotPaymentsState();
}
class _NgotPaymentsState extends State<NgotPayments>{
 Map<String,dynamic>? order;List<Map<String,dynamic>> rows=[];bool busy=false;String error='';Map<String,dynamic>? pending;
 final amount=TextEditingController(),note=TextEditingController();String method='Tiền mặt';
 String get path=>'/api/admin/requests/${widget.id}/payments';
 @override void initState(){super.initState();load();}
 @override void dispose(){amount.dispose();note.dispose();super.dispose();}
 Future<void> load()async{if(busy)return;setState(()=>busy=true);try{final r=await stage10Request(widget.base,widget.token,path);if(mounted)setState((){order=Map<String,dynamic>.from(r['order'] as Map);rows=(r['payments'] as List).map((v)=>Map<String,dynamic>.from(v as Map)).toList();error='';});}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}}
 Future<void> save()async{if(busy)return;if(pending==null){final n=int.tryParse(amount.text.replaceAll('.','').trim());if(n==null||n<=0||n>1000000000){setState(()=>error='Nhập số tiền hợp lệ.');return;}final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Xác nhận đã nhận tiền'),content:Text(stage10Money(n)),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Xác nhận'))]));if(yes!=true||!mounted)return;final rng=Random.secure();pending={'id':List.generate(16,(_)=>rng.nextInt(256).toRadixString(16).padLeft(2,'0')).join(),'amount':n,'method':method,'note':note.text.trim()};}setState(()=>busy=true);try{await stage10Request(widget.base,widget.token,path,data:pending);if(!mounted)return;setState((){pending=null;error='';});amount.clear();note.clear();}catch(e){if(mounted)setState((){error='$e';if(error.contains('API 400:')||error.contains('API 409:')||error.contains('API 404:'))pending=null;});}finally{if(mounted)setState(()=>busy=false);}if(mounted&&pending==null)await load();}
 @override Widget build(BuildContext context)=>AlertDialog(title:const Text('Tiền cọc và thanh toán'),content:SizedBox(width:520,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[if(busy)const LinearProgressIndicator(),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),if(order!=null)...[Text('Báo giá: ${stage10Money(order!['Quote'])}'),Text('Đã thu ròng: ${stage10Money(order!['Deposit'])}'),Text('Chênh lệch: ${stage10Money((order!['Quote'] as num)-(order!['Deposit'] as num))}'),Text('Số dư cũ (không có ngày thu): ${stage10Money(order!['OpeningPaid'])}'),const Divider(),for(final r in rows)ListTile(title:Text(stage10Money(r['Amount'])),subtitle:Text('${r['Method']} • ${r['Username']}\n${stage10Date(r['CreatedAt'])}\n${r['Note']}')),const Divider(),if(widget.canRecord)...[TextField(controller:amount,enabled:!busy&&pending==null,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Tiền cọc / thanh toán thêm (đ)')),DropdownButton<String>(value:method,items:['Tiền mặt','Chuyển khoản','Khác'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:busy||pending!=null?null:(v)=>setState(()=>method=v!)),TextField(controller:note,enabled:!busy&&pending==null,maxLength:500,decoration:const InputDecoration(labelText:'Ghi chú')),FilledButton(onPressed:busy?null:save,child:Text(pending!=null?'Thử lại cùng giao dịch':'Ghi khoản đã nhận')),if(pending!=null)const Text('Chưa xác nhận được kết quả. Thử lại cùng giao dịch để tránh ghi trùng.')]]]))),actions:[TextButton(onPressed:busy?null:load,child:const Text('Tải lại')),TextButton(onPressed:busy||pending!=null?null:()=>Navigator.pop(context),child:const Text('Đóng'))]);
}
