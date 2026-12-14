import 'services/ngot_request_form.dart';
import 'services/ngot_catalog_entry.dart';
// NGOT_CMS_IMAGE_V1
import 'services/ngot_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/ngot_navbar.dart';
import 'widgets/ngot_burgundy.dart';
import 'designer_page.dart';
import 'services/contact_service.dart';

const _brown = Color(0xFF3A2620);
const _gold = Color(0xFFA8834F);
const _ivory = Color(0xFFF4E8E2);
const _pink = Color(0xFFE7D8CC);
const _line = Color(0xFFE7D8CC);

class CakeProduct {
  final String id, name, category, description;
  final List<String> photos;
  final Map<String,List<String>> options;
  final String priceMode;
  final int? price;
  String get priceLabel=>ngotPriceLabel(priceMode,price);
  const CakeProduct({required this.id, required this.name, required this.category, required this.description, required this.photos,this.options=const {},this.priceMode='consult',this.price});
}

class CakeDetailPage extends StatefulWidget {
  final CakeProduct product;
  final List<CakeProduct> related;
  final Set<String> favorites;
  const CakeDetailPage({super.key, required this.product, required this.related, required this.favorites});
  @override
  State<CakeDetailPage> createState() => _CakeDetailPageState();
}

class _CakeDetailPageState extends State<CakeDetailPage> {
  static const palette = <String, Color>{'Trắng kem':Color(0xFFF5EBDD),'Hồng pastel':Color(0xFFF4BAA9),'Xanh pastel':Color(0xFFA7C9D9),'Tím lavender':Color(0xFFC5B2DA),'Vàng kem':Color(0xFFF3DB96),'Xanh mint':Color(0xFFA9D5BF),'Chocolate':Color(0xFF805943)};
  int photo=0, qty=1, step=0, policy=1;
  String color='Trắng kem', size='16 cm', flavor='Cần tư vấn thêm', filling='Cần tư vấn thêm';
  final toppings=<String>{};
  final otherNotes=List.generate(5, (_) => TextEditingController());
  static const groups=['Màu kem','Kích thước','Cốt bánh','Nhân bánh','Trang trí'];
  List<String> available(int i) {
    if(i==3)return const ['Dâu','Nho','Khóm','Việt quất']; // NGOT_FILLING_V1
    final defaults=<List<String>>[palette.keys.toList(),['12 cm','14 cm','16 cm','18 cm','20 cm','24 cm','Tùy chỉnh'],['Vanilla','Chocolate','Matcha','Red Velvet','Cần tư vấn thêm'],['Dâu tây','Việt quất','Chocolate','Kem sữa','Cần tư vấn thêm'],['Dâu tây','Việt quất','Hoa kem','Nơ','Ngọc trai','Vàng trang trí','Nến','Nhân vật 3D']];
    return {...(product.options[groups[i]] ?? defaults[i]), 'Khác'}.toList();
  }
  String validChoice(int i,String value) => available(i).contains(value)?value:(available(i).isEmpty?'':available(i).first);
  void resetChoices(){color=validChoice(0,'Trắng kem');size=validChoice(1,'16 cm');flavor=validChoice(2,'Cần tư vấn thêm');filling=validChoice(3,'Dâu');toppings.clear();for(final c in otherNotes){c.clear();}}
  String chosenText(int i,String value)=>value.isEmpty?'Không có tùy chọn':value=='Khác'?'Khác: ${otherNotes[i].text.trim().isEmpty?'Chưa nhập yêu cầu':otherNotes[i].text.trim()}':value;

  final message=TextEditingController(), note=TextEditingController();
  DateTime? date;
  final customKey=GlobalKey();
  final scroll=ScrollController();
  late CakeProduct product;
  @override void initState(){super.initState(); product=widget.product; resetChoices(); debugPrint("NGOT_DETAIL_POLICY_V2: ${product.id}");}
  @override void dispose(){for(final c in otherNotes){c.dispose();}message.dispose();note.dispose();scroll.dispose();super.dispose();}
  String get dateText=>date==null?'Chưa chọn':'${date!.day}/${date!.month}/${date!.year}';
  Map<String,String> get selections=>{'Mẫu bánh':product.name,'Màu kem':chosenText(0,color),'Kích thước':chosenText(1,size),'Nhân bánh':chosenText(3,filling),'Trang trí':toppings.isEmpty?'Theo mẫu / cần tư vấn':toppings.map((t)=>chosenText(4,t)).join(', '),'Lời chúc':message.text.isEmpty?'Chưa nhập':message.text,'Số lượng':'$qty','Ngày nhận':dateText,'Ghi chú':note.text.isEmpty?'Không có':note.text};
  String get summary=>'YÊU CẦU TƯ VẤN – Ngọt CUSTOM CAKE\nMã bánh: ${product.id}\n${selections.entries.map((e)=>'${e.key}: ${e.value}').join('\n')}';
  Future<void> copy() async {try {await Clipboard.setData(ClipboardData(text:summary));if(!mounted)return;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Đã sao chép. Dán vào Messenger để gửi.')));} catch (_) {if(!mounted)return;ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Không thể sao chép. Vui lòng thử lại.')));}}
  void jump(){final c=customKey.currentContext;if(c!=null) Scrollable.ensureVisible(c,duration:const Duration(milliseconds:350));}
  void nav(int i){if(i==3){ContactService.openMessenger(context);return;}Navigator.pop(context,i==2?null:['home', 'about', 'collection', 'contact', 'policy'][i]);}
  Widget heading(String text,{double font=28})=>Text(text,style:GoogleFonts.playfairDisplay(fontSize:font,color:_brown));
  Widget image(String path,{BoxFit fit=BoxFit.cover})=> (path.startsWith('http://')||path.startsWith('https://')) ? Image.network(path,fit:fit,width:double.infinity,height:double.infinity,filterQuality:FilterQuality.high,errorBuilder:(_,_,_)=>const ColoredBox(color:_ivory,child:Center(child:Icon(Icons.image_outlined,color:_gold)))) : NgotMedia.image(path,fit:fit,width:double.infinity,height:double.infinity,filterQuality:FilterQuality.high,errorBuilder:(_,_,_)=>const ColoredBox(color:_ivory,child:Center(child:Icon(Icons.image_outlined,color:_gold))));
  Widget gallery() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Stack(fit: StackFit.expand, children: [
          image(product.photos[photo], fit: BoxFit.cover),
        ]),
      ),
    ),
    const SizedBox(height: 12),
    if (product.photos.length > 1)
      Row(children: [
        for (int i = 0; i < product.photos.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: InkWell(
            onTap: () => setState(() => photo = i),
            borderRadius: BorderRadius.circular(10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(aspectRatio: 1, child: Stack(fit: StackFit.expand, children: [
                image(product.photos[i], fit: BoxFit.cover),
                IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
                  border: Border.all(color: photo == i ? _gold : _line, width: photo == i ? 2 : 1),
                  borderRadius: BorderRadius.circular(10),
                ))),
              ])),
            ),
          )),
        ],
      ]),
    const SizedBox(height: 8),
    Text('Hình ảnh sản phẩm • ${photo + 1}/${product.photos.length}', textAlign: TextAlign.center, style: const TextStyle(color: _gold, fontSize: 12)),
  ]);
  Widget policyHeading(String title) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 6),
    child: Text(title, style: const TextStyle(color: _brown, fontWeight: FontWeight.w600)),
  );

  Widget policyText(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(color: _brown, fontSize: 13, height: 1.6)),
  );

  Widget shippingFees() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _line), borderRadius: BorderRadius.circular(10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      policyHeading('Đơn hàng từ 300.000đ'),
      const Text('0đ – FREESHIP', style: TextStyle(color: Color(0xFF285B4C), fontSize: 19, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      policyText('Miễn phí giao hàng trong nội ô Cà Mau, tối đa 5 km tính từ tiệm.'),
      const Divider(color: _line),
      policyHeading('Đơn hàng dưới 300.000đ'),
      policyText('Khách hàng thanh toán toàn bộ phí vận chuyển theo mức giá thực tế của đơn vị giao hàng.'),
    ]),
  );

  Widget policyContent(int index) {
    final List<Widget> items;
    if (index == 0) {
      items = [
        policyText('• Bảo quản bánh trong ngăn mát tủ lạnh theo hướng dẫn của tiệm.'),
        policyText('• Tránh ánh nắng trực tiếp, nhiệt độ cao và môi trường ẩm nóng.'),
        policyText('• Khi vận chuyển, giữ bánh trên bề mặt bằng phẳng, hạn chế nghiêng và va chạm.'),
        policyText('• Thưởng thức trong thời hạn sử dụng được nhân viên tư vấn để đảm bảo chất lượng và hương vị.'),
      ];
    } else if (index == 1) {
      items = [
        policyText('Ngọt hỗ trợ giao bánh thông qua các đơn vị vận chuyển thứ ba.'),
        policyHeading('1. Giao hàng nội ô thành phố Cà Mau'),
        shippingFees(),
        const SizedBox(height: 8),
        policyText('Địa chỉ ngoài phạm vi 5 km cần liên hệ để kiểm tra khả năng giao hàng và mức phí. Phụ phí phát sinh (nếu có) được thông báo và thống nhất trước khi xác nhận đơn.'),
        policyHeading('2. Giao hàng ngoại ô thành phố Cà Mau'),
        policyText('• Cung cấp địa chỉ nhận bánh cụ thể và phương tiện mong muốn (xe máy, ô tô hoặc phương tiện phù hợp khác).'),
        policyText('• Ngọt liên hệ đơn vị vận chuyển để kiểm tra khả năng giao hàng và thông báo phí dự kiến.'),
        policyText('• Khách hàng thanh toán toàn bộ phí vận chuyển; không áp dụng Freeship cho khu vực ngoại ô.'),
        policyHeading('3. Quy trình giao hàng'),
        policyText('1. Xác nhận sản phẩm, giá trị đơn, địa chỉ và thời gian nhận bánh.\n2. Kiểm tra và thông báo phí vận chuyển dự kiến.\n3. Đặt giao hàng sau khi khách đồng ý.\n4. Bàn giao bánh cho tài xế.'),
        policyText('Ngọt hỗ trợ đặt đơn vận chuyển thay khách. Với khoản phí do khách chịu, khách thanh toán trực tiếp cho tài xế hoặc theo phương thức của đơn vị vận chuyển; Ngọt không thu khoản phí này.'),
        policyHeading('4. Lưu ý khi nhận bánh'),
        policyText('• Cung cấp đúng địa chỉ, số điện thoại và đảm bảo có người nhận bánh.'),
        policyText('• Thời gian giao phụ thuộc vào giao thông và khả năng tiếp nhận của đơn vị vận chuyển.'),
        policyText('• Kiểm tra tình trạng bánh ngay khi nhận. Nếu có hư hỏng hoặc bất thường, vui lòng chụp ảnh và liên hệ Ngọt sớm để được hỗ trợ.'),
      ];
    } else {
      items = [
        policyText('• Giá bánh được tư vấn theo kích thước, hương vị, nguyên liệu và độ phức tạp của thiết kế.'),
        policyText('• Xác nhận mẫu bánh, nội dung trang trí, số lượng và thời gian nhận trước khi đặt hàng.'),
        policyText('• Thông tin đặt cọc và phương thức thanh toán được thống nhất khi xác nhận đơn.'),
        policyText('• Nếu cần thay đổi hoặc hủy đơn, vui lòng liên hệ Ngọt sớm để được hỗ trợ.'),
        policyText('• Yêu cầu và chi phí phát sinh được trao đổi trước khi thực hiện.'),
      ];
    }
    return Container(
      width: double.infinity, color: _ivory, padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ...items,
        const SizedBox(height: 6),
        consult('Liên hệ Ngọt để được hỗ trợ'),
      ]),
    );
  }

  Widget policies() {
    const titles = ['Hướng dẫn bảo quản sản phẩm', 'Chính sách giao hàng', 'Chính sách bán hàng / thanh toán'];
    const icons = [Icons.ac_unit, Icons.local_shipping_outlined, Icons.account_balance_wallet_outlined];
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFFBF7F2), border: Border.all(color: _line), borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (int i = 0; i < titles.length; i++) ...[
          InkWell(onTap: () => setState(() => policy = policy == i ? -1 : i),
            child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
              Icon(icons[i], color: _gold, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titles[i], style: const TextStyle(color: _brown, fontWeight: FontWeight.w500)),
                if (i == 1) const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Freeship nội ô: từ 300.000đ, tối đa 5 km',
                    style: TextStyle(color: _gold, fontSize: 12, height: 1.4)),
                ),
              ])),
              Icon(policy == i ? Icons.expand_less : Icons.expand_more, color: _gold),
            ]))),
          AnimatedSize(duration: const Duration(milliseconds: 250), alignment: Alignment.topCenter,
            child: policy == i ? policyContent(i) : const SizedBox(width: double.infinity, height: 0)),
          if (i != titles.length - 1) const Divider(height: 1, color: _line),
        ],
      ]),
    );
  }
  Widget consult(String label)=>FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:_pink,foregroundColor:_brown,shape:const StadiumBorder(),padding:const EdgeInsets.symmetric(horizontal:20,vertical:17)),onPressed:()=>ContactService.openMessenger(context),icon:const Icon(Icons.chat_bubble_outline),label:Text(label));
  Widget info()=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('${product.category.toUpperCase()} • ${product.id}',style:const TextStyle(color:_gold,letterSpacing:2)),const SizedBox(height:10),heading(product.name,font:30),const SizedBox(height:12),Text(product.priceLabel,style:const TextStyle(color:_gold,fontSize:21,fontWeight:FontWeight.w600)),const SizedBox(height:14),Text(product.description,style:const TextStyle(height:1.7,color:_brown)),const SizedBox(height:16),for(final t in ['Thiết kế theo yêu cầu','Tùy chỉnh màu sắc và kích thước','Lựa chọn hương vị yêu thích','Phù hợp cho những dịp đặc biệt'])Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[const Icon(Icons.check,color:_gold,size:19),const SizedBox(width:8),Expanded(child:Text(t))])),const SizedBox(height:10),policies(),const SizedBox(height:16),Row(children:[const Text('Số lượng'),const Spacer(),IconButton(onPressed:qty>1?()=>setState(()=>qty--):null,icon:const Icon(Icons.remove)),Text('$qty'),IconButton(onPressed:()=>setState(()=>qty++),icon:const Icon(Icons.add))]),const SizedBox(height:12),Row(children:[Expanded(child:consult('Liên hệ tư vấn')),const SizedBox(width:8),IconButton(tooltip:'Yêu thích',onPressed:()=>setState((){if(!widget.favorites.add(product.id))widget.favorites.remove(product.id);}),icon:Icon(widget.favorites.contains(product.id)?Icons.favorite:Icons.favorite_border,color:const Color(0xFFDC7295)))]),TextButton(onPressed:jump,child:const Text('Tùy chỉnh chiếc bánh của bạn ↓',style:TextStyle(color:_gold))),const Text('Chi phí được xác nhận theo thiết kế thực tế.',style:TextStyle(color:_gold,fontSize:12))]);
  Widget choices(List<String> items,String current,ValueChanged<String> change)=>Wrap(spacing:9,runSpacing:9,children:[for(final s in items)ChoiceChip(label:Text(s),selected:current==s,selectedColor:_pink,onSelected:(_)=>setState(()=>change(s)))]);
  Widget options(){
    if(step>=5)return optionBody();
    final other=step==4?toppings.contains('Khác'):[color,size,flavor,filling][step]=='Khác';
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(available(step).isEmpty) const Text('Không có tùy chọn cho mục này.') else optionBody(),
      if(other)...[const SizedBox(height:12),TextField(controller:otherNotes[step],maxLines:3,onChanged:(_)=>setState((){}),decoration:InputDecoration(labelText:'Ghi chú ${groups[step]}',hintText:'Nhập yêu cầu riêng của bạn...',border:const OutlineInputBorder()))],
    ]);
  }
  Widget optionBody(){switch(step){case 0:return LayoutBuilder(builder:(context,box){final columns=box.maxWidth>=850?7:box.maxWidth>=420?4:2;final w=(box.maxWidth-(columns-1)*10)/columns;return Wrap(spacing:10,runSpacing:10,children:[for(final e in palette.entries.where((e)=>available(0).contains(e.key)))InkWell(onTap:()=>setState(()=>color=e.key),child:Container(width:w,padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:_ivory,border:Border.all(color:color==e.key?_gold:_pink,width:color==e.key?2:1),borderRadius:BorderRadius.circular(10)),child:Column(children:[Stack(children:[SizedBox(height:78,width:100,child:CustomPaint(painter:_CakeSketch(e.value,const {},''))),if(color==e.key)const Positioned(top:0,right:0,child:Icon(Icons.check_circle,color:_gold,size:18))]),Text(e.key,textAlign:TextAlign.center,style:const TextStyle(fontSize:12))]))),if(available(0).contains('Khác')) ChoiceChip(label:const Text('Khác'),selected:color=='Khác',selectedColor:_pink,onSelected:(_)=>setState(()=>color='Khác'))]);});case 1:return choices(available(1),size,(v)=>size=v);case 2:return choices(available(2),flavor,(v)=>flavor=v);case 3:return choices(available(3),filling,(v)=>filling=v);case 4:return Wrap(spacing:8,runSpacing:8,children:[for(final t in available(4))FilterChip(label:Text(t),selected:toppings.contains(t),selectedColor:_pink,onSelected:(v)=>setState(()=>v?toppings.add(t):toppings.remove(t)))]);default:return TextField(controller:message,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Nội dung ghi trên bánh',border:OutlineInputBorder()));}}
  Future<void> pickDate() async {final now=DateTime.now();final d=await showDatePicker(context:context,initialDate:date??now,firstDate:DateTime(now.year,now.month,now.day),lastDate:now.add(const Duration(days:730)));if(d!=null&&mounted)setState(()=>date=d);}
  Widget customizer()=>Container(key:customKey,padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFFFFFDFA),border:Border.all(color:const Color(0xFFE7D8CC)),borderRadius:BorderRadius.circular(32),boxShadow:const [BoxShadow(color:Color(0x22A8834F),blurRadius:40,offset:Offset(0,18))]),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('Thiết kế chiếc bánh của riêng bạn'),const SizedBox(height:8),const Text('Mỗi chiếc bánh, một câu chuyện riêng. Hãy lựa chọn thiết kế phù hợp với bạn.'),const SizedBox(height:18),LayoutBuilder(builder:(context,box){final columns=box.maxWidth>=850?5:box.maxWidth>=420?3:2;final w=(box.maxWidth-(columns-1)*8)/columns;return Wrap(spacing:8,runSpacing:8,children:[for(final i in const [0,1,3,4,5])SizedBox(width:w,child:TextButton(style:TextButton.styleFrom(backgroundColor:step==i?_pink:const Color(0xFFF4E8E2),foregroundColor:_brown,shape:const StadiumBorder(),padding:const EdgeInsets.symmetric(vertical:13,horizontal:4)),onPressed:()=>setState(()=>step=i),child:Text(['Màu kem','Kích thước','Cốt bánh','Nhân bánh','Trang trí','Lời chúc'][i],textAlign:TextAlign.center)))]);}),const SizedBox(height:18),options(),const SizedBox(height:20),const Divider(color:_line),const SizedBox(height:12),LayoutBuilder(builder:(context,box){final day=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('Ngày dự kiến nhận bánh'),const SizedBox(height:8),OutlinedButton.icon(onPressed:pickDate,icon:const Icon(Icons.calendar_today_outlined),label:Text(date==null?'Chọn ngày nhận':dateText))]);final notes=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const Text('Ghi chú thiết kế'),const SizedBox(height:8),TextField(controller:note,onChanged:(_)=>setState((){}),maxLines:2,decoration:const InputDecoration(hintText:'Yêu cầu riêng của bạn...',border:OutlineInputBorder()))]);return box.maxWidth<420?Column(children:[day,const SizedBox(height:12),notes]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:day),const SizedBox(width:16),Expanded(child:notes)]);}),const SizedBox(height:20),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:_ivory,borderRadius:BorderRadius.circular(14),border:Border.all(color:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[heading('Thiết kế bạn đã lựa chọn',font:22),const SizedBox(height:12),LayoutBuilder(builder:(c,box){final sketch=Column(children:[Container(height:190,width:190,padding:const EdgeInsets.all(8),decoration:BoxDecoration(color:const Color(0xFFFBF7F2),borderRadius:BorderRadius.circular(12)),child:CustomPaint(painter:_CakeSketch(palette[color]??palette['Trắng kem']!,Set.of(toppings),message.text))),const Text('Minh họa màu và trang trí',style:TextStyle(color:_gold,fontSize:12))]);final text=Column(crossAxisAlignment:CrossAxisAlignment.start,children:[for(final e in selections.entries)Padding(padding:const EdgeInsets.only(bottom:7),child:Text('${e.key}: ${e.value}',style:const TextStyle(color:_brown,height:1.4)))]);return box.maxWidth<500?Column(children:[sketch,const SizedBox(height:16),text]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[sketch,const SizedBox(width:24),Expanded(child:text)]);}),const Divider(color:_line),const Row(children:[Expanded(child:Text('Chi phí thiết kế',style:TextStyle(color:_brown,fontWeight:FontWeight.w600))),Text('Liên hệ báo giá',style:TextStyle(color:_gold,fontWeight:FontWeight.w600))]),const SizedBox(height:12),/* NGOT_REQUESTS_INSTALL_V1 */ FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:NB.berry,foregroundColor:NB.cream,minimumSize:const Size.fromHeight(52),shape:const StadiumBorder()),onPressed:()=>openCakeRequest(context,productId:product.id,detail:summary,quantity:qty,date:date),icon:const Icon(Icons.shopping_bag_outlined),label:const Text('Gửi yêu cầu đặt bánh')),const SizedBox(height:10),OutlinedButton.icon(style:OutlinedButton.styleFrom(foregroundColor:NB.wine,side:const BorderSide(color:NB.berry),minimumSize:const Size.fromHeight(52),shape:const StadiumBorder()),onPressed:copy,icon:const Icon(Icons.copy),label:const Text('Sao chép yêu cầu thiết kế')),const SizedBox(height:10),consult('Liên hệ tư vấn qua Messenger'),const SizedBox(height:8),const Text('Sao chép yêu cầu rồi dán vào cuộc trò chuyện. Hình minh họa không phải ảnh bánh thành phẩm.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:_gold))]))]));
  // NGOT_BURGUNDY_V2 — băng mời thiết kế riêng theo BDetail.
  Future<void> openDesigner() async {
    final target=await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder:(_)=>const DesignerPage()));
    if(!mounted||target==null)return;
    Navigator.pop(context,target);
  }
  Widget designerBand()=>ClipRRect(borderRadius:BorderRadius.circular(24),child:Container(
    padding:const EdgeInsets.all(28),
    decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[NB.wineDeep,NB.wineMid])),
    child:Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:18,runSpacing:18,children:[
      Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
        Text('Muốn thay đổi màu, nhân, trang trí?',style:NB.display(26,color:NB.petal,height:1.2)),
        const SizedBox(height:6),
        Text('Mở trang thiết kế để tự tay tạo chiếc bánh của riêng bạn.',style:NB.sans(14,color:NB.pinkText)),
      ]),
      InkWell(borderRadius:BorderRadius.circular(30),onTap:openDesigner,child:Container(height:52,padding:const EdgeInsets.fromLTRB(8,0,24,0),decoration:BoxDecoration(color:NB.cream,borderRadius:BorderRadius.circular(30)),child:Row(mainAxisSize:MainAxisSize.min,children:[
        Container(width:36,height:36,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.berry,shape:BoxShape.circle),child:const Text('+',style:TextStyle(color:NB.cream,fontSize:24,height:1))),
        const SizedBox(width:10),
        Text('Thiết kế bánh riêng',style:NB.sans(14,color:NB.wine,weight:FontWeight.w500,height:1.2)),
      ]))),
    ]),
  ));
  void selectRelated(CakeProduct p){setState((){product=p;photo=0;qty=1;step=0;policy=1;resetChoices();message.clear();note.clear();date=null;});scroll.jumpTo(0);}
  Widget related()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Có thể bạn cũng thích'),const SizedBox(height:16),LayoutBuilder(builder:(c,b)=>Wrap(spacing:12,runSpacing:12,children:[for(final p in [widget.product,...widget.related].where((p)=>p.id!=product.id).take(3))SizedBox(width:(b.maxWidth-24)/ (b.maxWidth<500?2:3),child:Card(elevation:0,clipBehavior:Clip.antiAlias,color:_ivory,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12),side:const BorderSide(color:_line)),child:InkWell(onTap:()=>selectRelated(p),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[AspectRatio(aspectRatio:1,child:image(p.photos.first)),Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.name,maxLines:2,overflow:TextOverflow.ellipsis),const SizedBox(height:6),Text(p.priceLabel,style:const TextStyle(color:_gold)),const SizedBox(height:8),OutlinedButton(style:OutlinedButton.styleFrom(foregroundColor:_brown,side:const BorderSide(color:_gold),shape:const StadiumBorder()),onPressed:()=>selectRelated(p),child:const Text('Tư vấn'))]))]))))]))]);
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:_ivory,floatingActionButton:NbScrollTopButton(controller:scroll),body:SafeArea(child:Column(children:[NgotNavbar(activeIndex:2,onNavigate:nav),Expanded(child:SingleChildScrollView(controller:scroll,child:Column(children:[Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1200),child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back),label:Text('Trang chủ / Bộ sưu tập / ${product.category} / ${product.id}'))),const SizedBox(height:12),LayoutBuilder(builder:(c,b)=>b.maxWidth<540?Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[gallery(),const SizedBox(height:24),info()]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:gallery()),const SizedBox(width:28),Expanded(child:info())])),const SizedBox(height:36),designerBand(),const SizedBox(height:36),customizer(),const SizedBox(height:36),related(),const SizedBox(height:24)])))),NbFooter(onNavigate:nav)])))])));
}

class _CakeSketch extends CustomPainter {
  final Color color;final Set<String> toppings;final String message;
  _CakeSketch(this.color,this.toppings,this.message);
  @override void paint(Canvas canvas,Size size){canvas.save();canvas.scale(size.width/180,size.height/190);final p=Paint()..color=const Color(0xFFD7C5B8);canvas.drawOval(const Rect.fromLTWH(11,151,158,24),p);p.color=color;canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(25,69,130,91),const Radius.circular(16)),p);canvas.drawOval(const Rect.fromLTWH(25,48,130,46),p);p.color=_gold.withValues(alpha:.3);p.style=PaintingStyle.stroke;canvas.drawOval(const Rect.fromLTWH(25,48,130,46),p);p.style=PaintingStyle.fill;if(toppings.isEmpty && message.isEmpty){for(final x in [38.0,59.0,80.0,101.0,122.0,143.0]){p.color=color;final peak=Path()..moveTo(x-8,62)..quadraticBezierTo(x-13,54,x,34)..quadraticBezierTo(x+2,47,x+8,55)..quadraticBezierTo(x+12,65,x-8,62)..close();canvas.drawPath(peak,p);p.color=_gold.withValues(alpha:.25);p.style=PaintingStyle.stroke;canvas.drawPath(peak,p);p.style=PaintingStyle.fill;}}if(toppings.contains('Dâu tây')){p.color=const Color(0xFFCE5155);for(final x in [42.0,65.0,91.0,118.0,139.0])canvas.drawOval(Rect.fromCenter(center:Offset(x,65),width:16,height:20),p);}if(toppings.contains('Việt quất')){p.color=const Color(0xFF45546F);for(final x in [35.0,56.0,78.0,109.0,128.0,147.0])canvas.drawCircle(Offset(x,79),5,p);}if(toppings.contains('Nến')){p.color=_gold;p.strokeWidth=3;for(final x in [68.0,90.0,112.0])canvas.drawLine(Offset(x,64),Offset(x,20),p);}if(toppings.contains('Ngọc trai')){p.color=Colors.white;for(double x=40;x<145;x+=14)canvas.drawCircle(Offset(x,149),4,p);}if(toppings.contains('Hoa kem')){p.color=_pink;for(final x in [45.0,90.0,135.0])canvas.drawCircle(Offset(x,95),10,p);}if(toppings.contains('Nơ')){p.color=_pink;canvas.drawOval(const Rect.fromLTWH(54,110,36,23),p);canvas.drawOval(const Rect.fromLTWH(90,110,36,23),p);}if(toppings.contains('Vàng trang trí')){p.color=_gold;for(final x in [43.0,65.0,117.0,140.0])canvas.drawCircle(Offset(x,140),3,p);}final tp=TextPainter(text:TextSpan(text:message,style:const TextStyle(color:_brown,fontSize:11)),textDirection:TextDirection.ltr,maxLines:2,ellipsis:'…',textAlign:TextAlign.center)..layout(maxWidth:110);tp.paint(canvas,Offset(90-tp.width/2,115));canvas.restore();}
  @override bool shouldRepaint(covariant _CakeSketch old)=>true;
}
