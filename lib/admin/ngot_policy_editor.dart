import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/ngot_policy_blocks.dart';

class NgotPolicyEditor extends StatefulWidget {
 final Map<String,String> values;
 final Future<void> Function(int,String?) onSave;
 const NgotPolicyEditor({super.key,required this.values,required this.onSave});
 @override State<NgotPolicyEditor> createState()=>_NgotPolicyEditorState();
}
class _NgotPolicyEditorState extends State<NgotPolicyEditor>{
 int index=0; bool preview=false, busy=false, dirty=false;
 late List<Map<String,dynamic>> blocks;
 @override void initState(){super.initState();blocks=policyBlocks(index,widget.values);}
 Future<bool> confirm(String message) async => await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(message),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Tiếp tục'))]))??false;
 void change(void Function() fn)=>setState((){fn();dirty=true;});
 Future<void> edit(int i) async {
 final original=blocks[i]; final result=await showDialog<Map<String,dynamic>>(context:context,builder:(_)=>_BlockDialog(block:original));
 if(result!=null&&mounted)change(()=>blocks[i]=result);
 }
 @override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('Chọn một chính sách. Chỉnh sửa từng khối, xem trước rồi lưu để AutoSync xuất bản.'),const SizedBox(height:12),
 Wrap(spacing:8,runSpacing:8,children:[for(int i=0;i<policyNames.length;i++)ChoiceChip(label:Text(policyNames[i]),selected:index==i,onSelected:busy?null:(_)async{if(i==index)return;if(dirty&&!await confirm('Bỏ thay đổi chưa lưu?'))return;if(!mounted)return;setState((){index=i;blocks=policyBlocks(i,widget.values);dirty=false;});})]),const SizedBox(height:16),
 Wrap(spacing:10,runSpacing:8,children:[FilledButton.icon(onPressed:busy?null:()async{setState(()=>busy=true);try{final encoded=jsonEncode(blocks);if(encoded.length>100000){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Nội dung quá dài.')));return;}await widget.onSave(index,encoded);if(mounted)setState(()=>dirty=false);}finally{if(mounted)setState(()=>busy=false);}},icon:const Icon(Icons.save),label:const Text('Lưu chính sách')),OutlinedButton(onPressed:()=>setState(()=>preview=!preview),child:Text(preview?'Chỉnh sửa':'Xem trước')),TextButton(onPressed:busy?null:()async{if(!await confirm('Khôi phục chính sách theo mẫu mới?'))return;await widget.onSave(index,null);if(mounted)setState((){blocks=policyBlocks(index,widget.values);dirty=false;});},child:const Text('Khôi phục'))]),
 if(dirty)const Text('Có thay đổi chưa lưu'),const SizedBox(height:12),
 if(preview) policyBody(blocks) else ...[
 for(int i=0;i<blocks.length;i++) Card(key:ValueKey('$index-$i'),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Wrap(crossAxisAlignment:WrapCrossAlignment.center,spacing:4,children:[Text('${i+1}. ${blockTypes[blocks[i]['type']]}',style:const TextStyle(fontWeight:FontWeight.bold)),IconButton(tooltip:'Lên',onPressed:i==0?null:()=>change((){final b=blocks.removeAt(i);blocks.insert(i-1,b);}),icon:const Icon(Icons.arrow_upward)),IconButton(tooltip:'Xuống',onPressed:i==blocks.length-1?null:()=>change((){final b=blocks.removeAt(i);blocks.insert(i+1,b);}),icon:const Icon(Icons.arrow_downward)),IconButton(tooltip:'Sửa',onPressed:()=>edit(i),icon:const Icon(Icons.edit)),IconButton(tooltip:'Nhân bản',onPressed:()=>change(()=>blocks.insert(i+1,Map<String,dynamic>.from(jsonDecode(jsonEncode(blocks[i])) as Map))),icon:const Icon(Icons.copy)),IconButton(tooltip:'Xóa',onPressed:()async{if(await confirm('Xóa khối này?')&&mounted)change(()=>blocks.removeAt(i));},icon:const Icon(Icons.delete_outline))]),renderPolicyBlock(blocks[i],sectionNumber:blocks.take(i+1).where((b)=>b['type']=='section').length)]))),
 PopupMenuButton<String>(onSelected:(t)=>change(()=>blocks.add({'type':t,'texts':t=='section'?['Tiêu đề','Nội dung','','','','']:t=='number'?['Tiêu đề','Nội dung']:['Nội dung mới']})),itemBuilder:(_)=>blockTypes.entries.map((e)=>PopupMenuItem(value:e.key,child:Text(e.value))).toList(),child:const Padding(padding:EdgeInsets.all(16),child:Text('+ Thêm khối nội dung')))
 ]]);
}
class _BlockDialog extends StatefulWidget {final Map<String,dynamic> block;const _BlockDialog({required this.block});@override State<_BlockDialog> createState()=>_BlockDialogState();}
class _BlockDialogState extends State<_BlockDialog>{
 late Map<String,dynamic> b;late List<TextEditingController> fields;
 @override void initState(){super.initState();b=Map.of(widget.block);fields=(b['texts'] as List).map((e)=>TextEditingController(text:e.toString())).toList();}
 @override void dispose(){for(final c in fields)c.dispose();super.dispose();}
 Widget color(String key,String label,String fallback)=>Row(children:[Expanded(child:Text(label)),for(final c in [fallback,'#594435','#967443','#EBC2B6','#F7EFEB','#FFFFFF'].toSet()) Padding(padding:const EdgeInsets.all(3),child:InkWell(onTap:()=>setState(()=>b[key]=c),child:Container(width:24,height:24,decoration:BoxDecoration(color:blockColor(c,Colors.white),border:Border.all(color:b[key]==c?Colors.black:Colors.grey),shape:BoxShape.circle))))]);
 @override Widget build(BuildContext context){final t=b['type'];return AlertDialog(title:Text(blockTypes[t]??'Chỉnh sửa'),content:SizedBox(width:650,child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 if(t!='divider'&&t!='space') ...[for(int i=0;i<fields.length;i++)Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[Expanded(child:TextField(controller:fields[i],maxLines:3,decoration:InputDecoration(labelText:t=='section'&&i<6?['Tiêu đề mục','Nội dung','Điểm nhấn 1','Mô tả 1','Điểm nhấn 2','Mô tả 2'][i]:t=='number'?(i.isEven?'Tiêu đề':'Mô tả'):t=='panel'&&b['fee']==true?['Tiêu đề nhỏ','Tiêu đề nổi bật','Mô tả'][i%3]:'Nội dung ${i+1}',border:const OutlineInputBorder()))),if(t!='section'&&t!='number'&&b['fee']!=true)IconButton(onPressed:()=>setState(()=>fields.removeAt(i).dispose()),icon:const Icon(Icons.close))])),if(t!='section'&&b['fee']!=true)TextButton(onPressed:()=>setState((){fields.add(TextEditingController());if(t=='number')fields.add(TextEditingController());}),child:const Text('+ Thêm dòng')),color('ink','Màu chữ','#594435')],
 if(t=='section') ...[DropdownButton<String>(value:policyIcons.containsKey(b['icon'])?b['icon'] as String:'check',items:policyIcons.entries.map((e)=>DropdownMenuItem(value:e.key,child:Icon(e.value))).toList(),onChanged:(v)=>setState(()=>b['icon']=v)),color('accent','Màu biểu tượng','#967443'),color('bg','Màu điểm nhấn','#F5E1E6')],
 if(t=='check') ...[DropdownButton<String>(value:b['symbol']?.toString()??'✓',items:['✓','•','–','✦','→'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>setState(()=>b['symbol']=v)),color('accent','Màu biểu tượng','#967443')],
 if(t=='number') ...[DropdownButton<String>(value:b['shape']?.toString()??'circle',items:['circle','square','plain'].map((s)=>DropdownMenuItem(value:s,child:Text({'circle':'Hình tròn','square':'Hình vuông','plain':'Chỉ số'}[s]!))).toList(),onChanged:(v)=>setState(()=>b['shape']=v)),color('accent','Màu số','#967443')],
 if(t=='panel'||t=='number')color('bg','Màu nền','#F7EFEB'),
 if(t=='panel') ...[SwitchListTile(title:const Text('Đường viền'),value:b['border']!=false,onChanged:(v)=>setState(()=>b['border']=v)),if(b['fee']==true)SwitchListTile(title:const Text('Đường phân cách'),value:b['divider']!=false,onChanged:(v)=>setState(()=>b['divider']=v)),Text('Bo góc: ${b['radius']??14}'),Slider(min:0,max:32,value:(b['radius'] as num? ??14).toDouble(),onChanged:(v)=>setState(()=>b['radius']=v.round()))],
 if(t=='heading'||t=='space') ...[Text(t=='space'?'Khoảng cách':'Cỡ tiêu đề'),Slider(min:12,max:40,value:(b['size'] as num? ??21).toDouble(),onChanged:(v)=>setState(()=>b['size']=v.round()))]
 ]))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Hủy')),FilledButton(onPressed:(){b['texts']=fields.map((c)=>c.text).toList();Navigator.pop(context,b);},child:const Text('Áp dụng'))]);}
}
