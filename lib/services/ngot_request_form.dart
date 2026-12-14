import 'ngot_reference_picker_stub.dart' if (dart.library.html) 'ngot_reference_picker_web.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<void> openCakeRequest(BuildContext context,{required String productId,required String detail,required int quantity,DateTime? date})=>showDialog<void>(context:context,builder:(_)=>_RequestForm(productId:productId,detail:detail,quantity:quantity,date:date));
class _RequestForm extends StatefulWidget {
 final String productId,detail; final int quantity; final DateTime? date;
 const _RequestForm({required this.productId,required this.detail,required this.quantity,this.date});
 @override State<_RequestForm> createState()=>_RequestFormState();
}
class _RequestFormState extends State<_RequestForm>{
 final name=TextEditingController(),phone=TextEditingController();
 final id=List.generate(16,(_)=>Random.secure().nextInt(256).toRadixString(16).padLeft(2,'0')).join();
 final photos=<String>[]; bool picking=false;
 Future<void> pick() async {setState(()=>picking=true);try{final v=await pickReferencePhotos(3-photos.length);if(mounted)setState(()=>photos.addAll(v));}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>picking=false);}}
 DateTime? day; TimeOfDay? time; bool consent=false,busy=false; String error='',sent='';
 @override void initState(){super.initState();day=widget.date;}
 @override void dispose(){name.dispose();phone.dispose();super.dispose();}
 String get dayText=>day==null?'Chọn ngày nhận':day!.toIso8601String().substring(0,10);
 Future<void> submit() async {
 if(name.text.trim().isEmpty||phone.text.trim().isEmpty||day==null||time==null||!consent){setState(()=>error='Vui lòng nhập đủ thông tin và đồng ý gửi yêu cầu.');return;}
 setState((){busy=true;error='';});
 try{const base=String.fromEnvironment('NGOT_API',defaultValue:'http://localhost:3000');final r=await http.post(Uri.parse('$base/api/public/requests'),headers:{'Content-Type':'application/json'},body:jsonEncode({'id':id,'productId':widget.productId,'detail':widget.detail,'quantity':widget.quantity,'customer':name.text,'phone':phone.text,'date':dayText,'time':'${time!.hour.toString().padLeft(2,'0')}:${time!.minute.toString().padLeft(2,'0')}','consent':consent,'photos':photos})).timeout(const Duration(seconds:25));if(r.statusCode!=201)throw Exception('Không gửi được yêu cầu (${r.statusCode}). Kiểm tra thông tin và thử lại.');if(mounted)setState(()=>sent=id);}catch(e){if(mounted)setState(()=>error=e.toString());}finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>PopScope(canPop:!busy,child:AlertDialog(title:Text(sent.isEmpty?'Gửi yêu cầu đặt bánh':'Đã gửi yêu cầu'),content:SizedBox(width:460,child:SingleChildScrollView(child:sent.isNotEmpty?Text('Mã yêu cầu: $sent\nNgọt sẽ liên hệ báo giá và xác nhận lịch nhận. Đây chưa phải đơn hàng đã xác nhận.'):Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[TextField(controller:name,enabled:!busy,maxLength:120,decoration:const InputDecoration(labelText:'Họ và tên')),TextField(controller:phone,enabled:!busy,keyboardType:TextInputType.phone,maxLength:30,decoration:const InputDecoration(labelText:'Số điện thoại')),OutlinedButton(onPressed:busy?null:()async{final now=DateTime.now();final d=await showDatePicker(context:context,initialDate:day??now,firstDate:DateTime(now.year,now.month,now.day),lastDate:now.add(const Duration(days:730)));if(d!=null&&mounted)setState(()=>day=d);},child:Text(dayText)),OutlinedButton(onPressed:busy?null:()async{final t=await showTimePicker(context:context,initialTime:time??const TimeOfDay(hour:10,minute:0));if(t!=null&&mounted)setState(()=>time=t);},child:Text(time?.format(context)??'Chọn giờ nhận')),const Divider(),Text(widget.detail),const SizedBox(height:12),const Text('Ảnh mẫu (không bắt buộc) — tối đa 3 ảnh, 2 MB/ảnh'),Wrap(spacing:8,runSpacing:8,children:[for(var i=0;i<photos.length;i++)Stack(children:[Image.memory(base64Decode(photos[i].split(',').last),width:100,height:100,fit:BoxFit.cover),Positioned(right:0,top:0,child:IconButton(onPressed:busy||picking?null:()=>setState(()=>photos.removeAt(i)),icon:const Icon(Icons.cancel,color:Colors.white)))])]),OutlinedButton.icon(onPressed:busy||picking||photos.length>=3?null:pick,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(picking?'Đang chọn ảnh...':'Thêm ảnh mẫu')),CheckboxListTile(value:consent,onChanged:busy?null:(v)=>setState(()=>consent=v??false),title:const Text('Tôi đồng ý gửi thông tin để Ngọt liên hệ tư vấn đơn bánh.')),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red))]))),actions:[TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:Text(sent.isEmpty?'Đóng':'Hoàn tất')),if(sent.isEmpty)FilledButton(onPressed:busy||picking?null:submit,child:Text(busy?'Đang gửi...':'Gửi yêu cầu'))]));
}
