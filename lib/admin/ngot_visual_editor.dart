import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart' show Home;
import '../about_page.dart' show AboutPage;
import '../collection_page.dart' show CollectionPage;
import '../services/ngot_cms.dart';
import '../services/ngot_visual_scope.dart';

class NgotVisualEditor extends StatefulWidget {
  final Map<String,String> content, media;
  final List<String> slots;
  final Future<void> Function(String,String?,String?) saveText;
  final Future<void> Function(String) editMedia, resetMedia;
  final VoidCallback openPolicies;
  const NgotVisualEditor({super.key,required this.content,required this.media,required this.slots,required this.saveText,required this.editMedia,required this.resetMedia,required this.openPolicies});
  @override State<NgotVisualEditor> createState()=>_NgotVisualEditorState();
}
class _NgotVisualEditorState extends State<NgotVisualEditor> {
  int page=0, device=0;
  bool editing=false;
  static const pages=['Trang chủ','Về NGỌT','Bộ sưu tập','Liên hệ'];
  static const widths=[1280.0,768.0,390.0];
  Iterable<MapEntry<String,(String,String,String)>> get fields=>ngotCmsFields.entries.where((e)=>ngotVisualField(e.key)&& (e.key.startsWith('footer.') || e.value.$1==pages[page] || (page==1&&e.value.$1=='Báo chí')));
  Future<void> editText(String field) async {
    if(editing||!mounted||!ngotVisualField(field))return;
    editing=true;
    try {
      final result=await showDialog<_VisualResult>(context:context,builder:(_)=>_VisualTextDialog(field:field,content:widget.content));
      if(result!=null&&mounted)await widget.saveText(field,result.text,result.style);
    } finally {editing=false;}
  }
  Future<void> editImage(String path) async {
    if(editing||!mounted)return;
    editing=true;
    try {
      final action=await showDialog<String>(context:context,builder:(c)=>AlertDialog(title:const Text('Chỉnh sửa hình ảnh / video'),content:Text(path),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Hủy')),if(widget.media.containsKey(path))TextButton(onPressed:()=>Navigator.pop(c,'reset'),child:const Text('Khôi phục ảnh gốc')),FilledButton(onPressed:()=>Navigator.pop(c,'replace'),child:const Text('Chọn từ thư viện'))]));
      if(!mounted)return;
      if(action=='replace')await widget.editMedia(path);
      if(action=='reset')await widget.resetMedia(path);
    } finally {editing=false;}
  }
  Widget customerPage()=>switch(page){0=>const Scaffold(body:Home()),1=>const AboutPage(),2=>const CollectionPage(),_=>const AboutPage(initialContact:true)};
  @override Widget build(BuildContext context) {
    final w=widths[device];
    final slots=widget.slots.where((s)=>s=='assets/logo.png'||(page==0&&s.contains('/frames/'))||(page==1&&s.contains('/images/'))||(page==2&&s.contains('/collection/'))||(page==3&&s.contains('store'))).toSet().toList()..sort();
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Bấm trực tiếp vào chữ hoặc ảnh đã kết nối CMS. Thay đổi chỉ được lưu khi xác nhận trong cửa sổ chỉnh sửa. Dùng thanh chọn trang hoặc menu website để chuyển trang xem trước.'),
      const SizedBox(height:12),
      Wrap(spacing:8,runSpacing:8,children:[for(var i=0;i<pages.length;i++)ChoiceChip(label:Text(pages[i]),selected:page==i,onSelected:(_)=>setState(()=>page=i))]),
      const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[for(var i=0;i<3;i++)ChoiceChip(avatar:Icon([Icons.desktop_windows,Icons.tablet_mac,Icons.phone_iphone][i]),label:Text(['Máy tính','Máy tính bảng','Điện thoại'][i]),selected:device==i,onSelected:(_)=>setState(()=>device=i)),OutlinedButton(onPressed:widget.openPolicies,child:const Text('Block Editor chính sách'))]),
      const SizedBox(height:8),
      // Secondary access for text inside buttons or animated backgrounds.
      DropdownButtonFormField<String>(key:ValueKey('fields-$page'),isExpanded:true,decoration:const InputDecoration(labelText:'Chọn nội dung để sửa'),items:fields.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value.$2,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)editText(v);}),
      if(slots.isNotEmpty)DropdownButtonFormField<String>(key:ValueKey('slots-$page'),isExpanded:true,decoration:const InputDecoration(labelText:'Chọn ảnh / video (kể cả ảnh chuyển động)'),items:slots.map((s)=>DropdownMenuItem(value:s,child:Text(s,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)editImage(v);}),
      const SizedBox(height:12),
      LayoutBuilder(builder:(context,c){
        final h= device==2?820.0:850.0;
        final scale=(c.maxWidth/w).clamp(0.1,1.0).toDouble();
        return Center(child:SizedBox(width:w*scale,height:h*scale,child:ClipRect(child:FittedBox(fit:BoxFit.contain,child:SizedBox(width:w,height:h,child:
          MediaQuery(data:MediaQuery.of(context).copyWith(size:Size(w,h),padding:EdgeInsets.zero,viewPadding:EdgeInsets.zero,viewInsets:EdgeInsets.zero),child:
            Theme(data:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFFEBC2B6)),scaffoldBackgroundColor:const Color(0xFFFFFDF9),fontFamily:GoogleFonts.beVietnamPro().fontFamily),child:
              NgotVisualScope(content:widget.content,media:widget.media,editText:editText,editMedia:editImage,navigate:(i){if(mounted&&i>=0&&i<pages.length)setState(()=>page=i);},child:
                HeroControllerScope.none(child:Navigator(key:ValueKey('preview-$page-$device'),onGenerateRoute:(_)=>MaterialPageRoute<String>(builder:(_)=>customerPage())))
              )
            )
          )
        )))));
      }),
      const SizedBox(height:8),const Text('Bản xem trước sử dụng kích thước mô phỏng. Để kiểm tra cuối cùng hãy mở website khách hàng. Video và bản đồ được hiển thị dưới dạng khối chỉnh sửa.'),
    ]);
  }
}
class _VisualResult {
  final String? text,style;
  const _VisualResult(this.text,this.style);
}
class _VisualTextDialog extends StatefulWidget {
  final String field;
  final Map<String,String> content;
  const _VisualTextDialog({required this.field,required this.content});
  @override State<_VisualTextDialog> createState()=>_VisualTextDialogState();
}
class _VisualTextDialogState extends State<_VisualTextDialog> {
  late final TextEditingController text,color;
  late double scale;
  late String weight,italic,align;
  late bool hidden;
  String? error;
  @override void initState(){super.initState();final s=ngotVisualStyle(widget.content['style.${widget.field}']);
    text=TextEditingController(text:widget.content[widget.field]??ngotCmsFields[widget.field]!.$3);
    color=TextEditingController(text:s['color'] is String?s['color'] as String:'');
    scale=s['scale'] is num?(s['scale'] as num).toDouble().clamp(.6,1.6).toDouble():1;
    weight=s['bold']==true?'bold':s['bold']==false?'normal':'original';
    italic=s['italic']==true?'italic':s['italic']==false?'normal':'original';
    align=['left','center','right'].contains(s['align'])?s['align'] as String:'original';hidden=s['hidden']==true;
  }
  @override void dispose(){text.dispose();color.dispose();super.dispose();}
  void save(){final v=text.text.trim();final c=color.text.trim();
    if(v.isEmpty||v.length>12000){setState(()=>error='Nội dung cần từ 1 đến 12.000 ký tự.');return;}
    if(widget.field=='contact.messenger'&&!NgotCms.validMessenger(v)){setState(()=>error='Chỉ sử dụng liên kết HTTPS m.me.');return;}
    if(c.isNotEmpty&&ngotVisualColor(c)==null){setState(()=>error='Màu chữ phải có dạng #594435.');return;}
    final s=<String,dynamic>{if(c.isNotEmpty)'color':c,if(scale!=1)'scale':scale,if(weight!='original')'bold':weight=='bold',if(italic!='original')'italic':italic=='italic',if(align!='original')'align':align,if(hidden)'hidden':true};
    Navigator.pop(context,_VisualResult(v,s.isEmpty?null:jsonEncode(s)));
  }
  Widget dropdown(String label,String value,Map<String,String> options,ValueChanged<String> onChanged)=>DropdownButtonFormField<String>(initialValue:value,decoration:InputDecoration(labelText:label),items:options.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),onChanged:(v){if(v!=null)setState(()=>onChanged(v));});
  @override Widget build(BuildContext context)=>AlertDialog(title:Text(ngotCmsFields[widget.field]!.$2),content:SizedBox(width:560,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    TextField(controller:text,maxLines:5,decoration:const InputDecoration(labelText:'Nội dung',border:OutlineInputBorder())),
    if(!['contact.map','contact.messenger','contact.orderhours'].contains(widget.field))...[const SizedBox(height:12),TextField(controller:color,decoration:const InputDecoration(labelText:'Màu chữ HEX (để trống dùng màu gốc)',hintText:'#594435'),onChanged:(_)=>setState((){})),
      Wrap(spacing:8,children:[for(final c in ['#594435','#967443','#B99A60','#EBC2B6','#285B4C','#FFFFFF'])ActionChip(avatar:CircleAvatar(backgroundColor:ngotVisualColor(c)),label:Text(c),onPressed:()=>setState(()=>color.text=c))]),
      Text('Cỡ chữ: ${(scale*100).round()}% so với thiết kế gốc'),Slider(min:.6,max:1.6,divisions:20,value:scale,onChanged:(v)=>setState(()=>scale=v)),
      dropdown('Độ đậm',weight,{'original':'Gốc','bold':'Đậm','normal':'Thường'},(v)=>weight=v),
      dropdown('Kiểu chữ',italic,{'original':'Gốc','italic':'Nghiêng','normal':'Thẳng'},(v)=>italic=v),
      dropdown('Căn chữ',align,{'original':'Gốc','left':'Trái','center':'Giữa','right':'Phải'},(v)=>align=v),
      if(ngotVisualCanHide(widget.field))SwitchListTile(title:const Text('Ẩn phần chữ trên website'),value:hidden,onChanged:(v)=>setState(()=>hidden=v))],
    if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),
  ]))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Hủy')),TextButton(onPressed:()=>Navigator.pop(context,const _VisualResult(null,null)),child:const Text('Khôi phục gốc')),FilledButton(onPressed:save,child:const Text('Lưu thay đổi'))]);
}
