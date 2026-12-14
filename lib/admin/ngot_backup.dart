import 'dart:async';
import 'package:flutter/material.dart';
import 'ngot_login.dart';

class NgotBackup extends StatefulWidget {
  final String token; final bool readOnly;
  const NgotBackup({super.key, required this.token,this.readOnly=false});
  @override State<NgotBackup> createState()=>_NgotBackupState();
}
class _NgotBackupState extends State<NgotBackup> {
  Map<String,dynamic> data={};
  String error=''; bool loading=false, sending=false;
  final time=TextEditingController(text:'02:00');
  Timer? timer;
  @override void initState(){super.initState();refresh();timer=Timer.periodic(const Duration(seconds:5),(_)=>refresh());}
  @override void dispose(){timer?.cancel();time.dispose();super.dispose();}
  Future<void> refresh() async {
    if(loading||!mounted)return;loading=true;
    try{final v=await ngotAuthRequest('GET','/api/admin/backup/status',token:widget.token);if(mounted)setState((){if(data.isEmpty&&v['settings'] is Map&&v['settings']['time'] is String)time.text=v['settings']['time'] as String;data=v;error='';});}
    catch(e){if(mounted)setState(()=>error='$e');}finally{loading=false;}
  }
  Future<void> action(Map<String,dynamic> body)async{
    if(sending)return;setState(()=>sending=true);
    try{await ngotAuthRequest('POST','/api/admin/backup/action',token:widget.token,data:body);await refresh();}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>sending=false);}
  }
  @override Widget build(BuildContext context){
    final settings=data['settings'] as Map? ?? {};final job=data['job'] as Map? ?? {};final list=data['list'] as List? ?? [];
    final busy=sending||job['status']=='running'||data['scheduledBusy']==true;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Sao lưu và phục hồi',style:TextStyle(fontSize:24,fontWeight:FontWeight.w600)),
      Text(widget.readOnly?'Bạn chỉ có quyền xem trạng thái sao lưu.':'Chỉ chủ cửa hàng được thực hiện thao tác. Bản sao chứa dữ liệu riêng tư; không tải xuống qua website. Windows cần bật và đăng nhập để chạy lịch.'),
      const SizedBox(height:12),
      if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),
      Wrap(spacing:12,runSpacing:8,children:[if(!widget.readOnly)FilledButton.icon(onPressed:busy||data.isEmpty?null:()=>action({'action':'backup'}),icon:const Icon(Icons.backup_outlined),label:const Text('Sao lưu ngay')),OutlinedButton(onPressed:refresh,child:const Text('Làm mới'))]),
      if(busy)const LinearProgressIndicator(),
      if(job.isNotEmpty)Text('Tác vụ: ${job['action']} — ${job['status']} ${job['message']??''}'),
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Lịch sao lưu hằng ngày',style:TextStyle(fontWeight:FontWeight.bold)),
        Text(settings['time']==null?'Chưa có giờ được lưu qua phiên bản này. Lịch Windows cũ không bị xóa.':'Giờ đã đăng ký: ${settings['time']}'),
        if(!widget.readOnly)TextField(controller:time,enabled:!busy,decoration:const InputDecoration(labelText:'Giờ HH:mm')),
        if(!widget.readOnly)OutlinedButton(onPressed:busy||data.isEmpty?null:()=>action({'action':'schedule','time':time.text.trim()}),child:const Text('Lưu lịch')),
        const SizedBox(height:12),const Text('Thời gian giữ bản sao (luôn giữ ít nhất 2 bản mới nhất)'),
        DropdownButton<int>(value:[0,7,14,30,60].contains(settings['days'])?settings['days'] as int:0,items:[for(final d in [0,7,14,30,60])DropdownMenuItem(value:d,child:Text(d==0?'Không tự xóa':'$d ngày'))],onChanged:widget.readOnly||busy||data.isEmpty?null:(v)async{if(v==null)return;final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Xác nhận lưu trữ'),content:Text(v==0?'Tắt tự động xóa bản cũ?':'Sau lần sao lưu thành công tiếp theo, bản đã xác minh quá $v ngày có thể bị xóa. Luôn giữ 2 bản mới nhất.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Xác nhận'))]));if(ok==true&&mounted)await action({'action':'retention','days':v});}),
      ]))),
      const SizedBox(height:12),const Text('Lịch sử sao lưu',style:TextStyle(fontSize:18,fontWeight:FontWeight.w600)),
      if(list.isEmpty)const Text('Chưa có bản sao hiển thị.'),
      for(final id in list)Card(child:ListTile(title:Text('$id'),subtitle:const Text('Kiểm tra SHA-256 và SQL RESTORE VERIFYONLY'),trailing:widget.readOnly?null:Wrap(spacing:8,children:[OutlinedButton(onPressed:busy?null:()=>action({'action':'verify','id':id}),child:const Text('Kiểm tra')),OutlinedButton(onPressed:busy?null:()async{final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Phục hồi thử'),content:const Text('Tạo database NGOT_Recovery riêng từ bản sao, không ghi đè NGOT. Cần đủ dung lượng đĩa. Bản phục hồi sẽ chứa dữ liệu riêng tư và không tự xóa.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Phục hồi thử'))]));if(ok==true&&mounted)await action({'action':'restore-test','id':id,'confirm':'RESTORE_TEST'});},child:const Text('Phục hồi thử'))]))),
      const Text('Phục hồi thử tạo database riêng và chạy DBCC CHECKDB. Không ghi đè NGOT, không thay ảnh hoặc cấu hình đang chạy.'),
    ]);
  }
}
