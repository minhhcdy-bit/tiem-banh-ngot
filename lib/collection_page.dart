import 'services/ngot_cover_frame.dart';
// NGOT_CMS_IMAGE_V1
import 'services/ngot_cms.dart';
import 'services/ngot_catalog_entry.dart';
import 'services/ngot_categories.dart';
import 'services/ngot_visual_scope.dart';
import 'services/ngot_media.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'widgets/ngot_navbar.dart';
import 'cake_detail_page.dart';
import 'designer_page.dart';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'widgets/ngot_burgundy.dart';
import 'services/ngot_link.dart';

const _ivory = Color(0xFFF4E8E2);
const _pink = Color(0xFFF4E8E2);
const _gold = Color(0xFFA8834F);
const _line = Color(0xFFE7D8CC);

class _Cake {
  final String name;
  final int category;
  final List<String> photos;
  final String? serverId, serverDescription;
  final Map<String,List<String>> options;
  final String? albumUrl;
  final double coverX,coverY,coverZoom;
  final bool pinned;
  final String priceMode;
  final int? price;
  bool get isAlbum => albumUrl!=null;
  String get priceLabel=>ngotPriceLabel(priceMode,price);
  const _Cake(this.name, this.category, {this.photos = const [], this.serverId, this.serverDescription,this.options=const {},this.albumUrl,this.priceMode='consult',this.price,this.coverX=0,this.coverY=0,this.coverZoom=1,this.pinned=false});
  String get id => serverId ?? (photos.isEmpty ? 'cake_$category' : 'SN-002');
  List<String> get gallery => photos.isEmpty ? [image] : photos;
  String get image => photos.isNotEmpty ? photos.first : 'assets/collection/cake_${category.toString().padLeft(2, '0')}.webp';
}

const _cakes = [
  _Cake('Bánh sinh nhật dâu tây',1),
  _Cake('Bánh sinh nhật dâu tây & việt quất',1, photos: [
    'assets/collection/birthday_berry_2.webp',
    'assets/collection/birthday_berry_1.webp',
    'assets/collection/birthday_berry_3.webp',
  ]),
  _Cake('Bánh kỷ niệm Ribbon',6),
  _Cake('Bánh thôi nôi Gấu con',2),
  _Cake('Bánh tạo hình 3D Thỏ hồng',5),
  _Cake('Cupcake hoa kem',8),
  _Cake('Bánh cưới Classic',3),
  _Cake('Bánh Bento Love',4),
  _Cake('Bánh kem khai trương',7),
  _Cake('Bánh thiết kế riêng',9),
  _Cake('Mâm cúng đầy tháng – thôi nôi',10),
  _Cake('Tiệc bánh ngọt',11),
  _Cake('Bánh sự kiện doanh nghiệp',12),
];
double _coverValue(dynamic v)=>v is num&&v.isFinite?v.toDouble().clamp(-1.0,1.0).toDouble():0.0;
Widget _photo(String path, {BoxFit fit = BoxFit.cover, Alignment alignment=Alignment.center}) => (path.startsWith('http://')||path.startsWith('https://')) ?  Image.network(path,fit:fit,alignment:alignment,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>const ColoredBox(color:_pink,child:Center(child:Icon(Icons.image_outlined,color:_gold,size:36)))) :  NgotMedia.image(path,fit:fit,alignment:alignment,width:double.infinity,height:double.infinity,errorBuilder:(_,__,___)=>const ColoredBox(color:_pink,child:Center(child:Icon(Icons.image_outlined,color:_gold,size:36))));

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});
  @override
  State<CollectionPage> createState()=>_CollectionPageState();
}
class _CollectionPageState extends State<CollectionPage> {
  int category=0, page=0;
  List<Map<String,dynamic>> _categoryRows=ngotCategoryRows(null);
  List<String> get _categories=>['Tất cả',..._categoryRows.map((r)=>r['name'] as String)];
  String query='', sort='Mặc định';
  bool onlyFavorites=false;
  static final favorites=<String>{};
  final search=TextEditingController();
  final _categoryScroll=ScrollController();
  final _pageScroll=ScrollController(); // NGOT_SCROLL_TOP_V1
  final catalogKey=GlobalKey();
  // NGOT_PUBLIC_CATALOG_V1
  static String get apiBase=>ngotApiBase;
  List<_Cake> liveCakes=_cakes.map((c)=>_Cake(c.name,ngotCategoryIndex(ngotLegacyCategories[c.category-1]),photos:c.gallery,serverId:c.id,serverDescription:c.serverDescription,options:c.options,albumUrl:c.albumUrl,priceMode:c.priceMode,price:c.price)).toList();
  // NGOT_CATALOG_POLL_V2
  Timer? _catalogTimer;
  bool _catalogBusy=false;
  String? _lastCatalogBody;
  @override void initState(){super.initState();loadCatalog();_catalogTimer=Timer.periodic(const Duration(seconds:5),(_)=>loadCatalog());}
  Future<void> loadCatalog() async {
    if(_catalogBusy || !mounted)return;
    _catalogBusy=true;
    try {
      final response=await http.get(Uri.parse(ngotApiUrl('/api/public/products'))).timeout(const Duration(seconds:5));
      if(response.statusCode!=200 || response.body==_lastCatalogBody)return;
      final data=jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      if(data['initialized']!=true)return;
      final rows=ngotCategoryRows(data['categories']).where((r)=>r['visible']==true).toList();
      final names=rows.map((r)=>r['name'] as String).toList();
      final selected=_categories[category];
      final next=<_Cake>[];
      for(final raw in data['products'] as List){
        final p=raw as Map;
        final name=p['category']?.toString()??'';
        final cat=names.indexOf(data['categories'] is List?name:ngotCategory(name))+1;
        if(cat==0)continue;
        final photos=(p['photos'] as List).cast<String>().map((v)=>v.startsWith('/media/')?'$apiBase$v':v).toList();
        if(photos.isEmpty)continue;
        final album=p['kind']=='album';
        final albumUrl=album?ngotFacebookAlbum(p['albumUrl']?.toString()??''):null;
        if(album&&albumUrl==null)continue;
        next.add(_Cake(p['name'] as String,cat,photos:photos,serverId:p['id'] as String,serverDescription:p['description'] as String,albumUrl:albumUrl?.toString(),coverX:_coverValue(p['coverX']),coverY:_coverValue(p['coverY']),coverZoom:ngotCoverZoom(p['coverZoom']),pinned:p['pinned']==true,priceMode:p['priceMode']?.toString()??'consult',price:p['price'] is int?p['price'] as int:null,options:{for(final e in (p['options'] as Map? ?? {}).entries) if(e.value is List) e.key.toString():List<String>.from(e.value)}));
      }
      if(mounted){_lastCatalogBody=response.body;setState((){_categoryRows=rows;liveCakes=next;category=selected=='Tất cả'?0:names.indexOf(selected)+1;page=0;});}
    }catch(e){debugPrint('NGOT catalogue fallback: $e');}finally{_catalogBusy=false;}
  }

  @override void dispose(){_catalogTimer?.cancel();_categoryScroll.dispose();_pageScroll.dispose();search.dispose();super.dispose();}
  void choose(int i)=>setState((){category=i;page=0;onlyFavorites=false;});
  void favorite(_Cake cake)=>setState((){if(!favorites.add(cake.id)) favorites.remove(cake.id);});
  void jump(){final c=catalogKey.currentContext;if(c!=null)Scrollable.ensureVisible(c,duration:const Duration(milliseconds:350));}
  void notice(String message)=>showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('NGỌT – CUSTOM CAKE'),content:Text(message),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Đóng'))]));
  Future<void> details(_Cake cake) async {
    if(cake.isAlbum){
      final uri=ngotFacebookAlbum(cake.albumUrl!);
      try {if(uri!=null&&await ngotOpenExternal(uri))return;}catch(_){}
      if(mounted)notice('Không thể mở album Facebook. Vui lòng thử lại.');return;
    }
    final target = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (_) => CakeDetailPage(
      product: product(cake), related: liveCakes.where((e)=>e.id!=cake.id&&!e.isAlbum).take(3).map(product).toList(), favorites: favorites,
    )));
    if (!mounted) return;
    setState(() {});
    if (target != null) {final preview=NgotVisualScope.of(context);if(preview!=null){final i=['home', 'about', 'collection', 'contact', 'policy'].indexOf(target);if(i>=0)preview.navigate(i);}else{Navigator.pop(context,target);}}
  }
  CakeProduct product(_Cake c)=>CakeProduct(id:c.id,name:c.name,category:_categories[c.category],photos:c.gallery,options:c.options,priceMode:c.priceMode,price:c.price,description:c.serverDescription ?? (c.photos.isNotEmpty?'Bánh kem trang trí dâu tây, việt quất, lá xanh và chi tiết vàng.':'Mẫu bánh tham khảo, có thể trao đổi thiết kế riêng với Ngọt.'));
  // NGOT_DESIGNER_ENTRY_V1
  Future<void> openDesigner() async {
    final target = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (_) => const DesignerPage()));
    if (!mounted) return;
    if (target != null) {final preview=NgotVisualScope.of(context);if(preview!=null){final i=['home','about','collection','contact'].indexOf(target);if(i>=0)preview.navigate(i);}else{Navigator.pop(context,target);}}
  }
  void navigate(int index) {
    if (index == 2) { jump(); return; }
    final preview=NgotVisualScope.of(context);if(preview!=null){preview.navigate(index);return;}
    Navigator.pop(context, ['home', 'about', 'collection', 'contact', 'policy'][index]);
  }
  // NGOT_BURGUNDY_V1 — hero burgundy + tìm kiếm, sắp xếp, đếm mẫu.
  static const _sorts=['Mặc định','Tên A–Z','Tên Z–A'];
  Widget hero(bool mobile, List<_Cake> filtered) {
    final w=MediaQuery.sizeOf(context).width;
    final title=NB.display(mobile?56:w<1100?76:96,color:NB.petal,spacing:-2,height:1);
    final nCake=filtered.where((e)=>!e.isAlbum).length, nAlbum=filtered.where((e)=>e.isAlbum).length;
    final count=[if(nCake>0)'$nCake mẫu',if(nAlbum>0)'$nAlbum album'].join(' · ');
    final left=Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Row(mainAxisSize:MainAxisSize.min,children:[Container(width:44,height:1,color:NB.pinkLine),const SizedBox(width:14),NgotCmsText('collection.label','BỘ SƯU TẬP NGỌT',style:NB.mono(12,NB.pinkLine))]),
      const SizedBox(height:20),
      Text.rich(TextSpan(children:[TextSpan(text:'Danh mục ',style:title),WidgetSpan(alignment:PlaceholderAlignment.baseline,baseline:TextBaseline.alphabetic,child:NbGradientText('bánh',style:title.copyWith(fontStyle:FontStyle.italic,fontWeight:FontWeight.w600),gradient:NB.lightGradient))])),
      const SizedBox(height:18),
      ConstrainedBox(constraints:const BoxConstraints(maxWidth:460),child:NgotCmsText('collection.subtitle','Khám phá những mẫu bánh được yêu thích nhất tại Ngọt – liên hệ để xác nhận mẫu và báo giá.',style:NB.sans(16,color:NB.pinkText,weight:FontWeight.w300,height:1.7))),
    ]);
    final tools=ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Container(height:58,padding:const EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:const Color(0xE6FFFFFF),borderRadius:BorderRadius.circular(30),border:Border.all(color:NB.line)),child:Row(children:[
        const Icon(Icons.search,color:NB.pinkLine,size:20),const SizedBox(width:12),
        Expanded(child:TextField(controller:search,onChanged:(v)=>setState((){query=v;page=0;}),cursorColor:NB.petal,style:NB.sans(15,color:NB.petal,height:1.3),decoration:InputDecoration(isCollapsed:true,filled:false,border:InputBorder.none,enabledBorder:InputBorder.none,focusedBorder:InputBorder.none,hintText:'Tìm kiếm mẫu bánh...',hintStyle:NB.sans(15,color:NB.muted,height:1.3)))),
      ])),
      const SizedBox(height:12),
      Wrap(spacing:10,runSpacing:10,children:[
        InkWell(borderRadius:BorderRadius.circular(30),onTap:()=>setState((){sort=_sorts[(_sorts.indexOf(sort)+1)%_sorts.length];page=0;}),child:Container(height:48,padding:const EdgeInsets.symmetric(horizontal:22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),border:Border.all(color:NB.line)),child:Row(mainAxisSize:MainAxisSize.min,children:[Text('Sắp xếp: $sort',style:NB.sans(13.5,color:NB.petal,height:1.2))]))),
        Container(height:48,padding:const EdgeInsets.symmetric(horizontal:18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),color:const Color(0x66FFFFFF)),child:Row(mainAxisSize:MainAxisSize.min,children:[Text('${count.isEmpty?'':'${count.toUpperCase()} · '}${favorites.length} ♥',style:NB.mono(11,NB.pinkLine))])),
      ]),
    ]));
    return NbHeroBackground(child:Column(children:[
      NgotNavbar(activeIndex:2,transparent:true,onNavigate:navigate),
      NbContainer(padding:EdgeInsets.only(top:mobile?16:30,bottom:56),child:w>=1100
        ?Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Expanded(flex:6,child:left),const SizedBox(width:32),Expanded(flex:5,child:Align(alignment:Alignment.bottomRight,child:tools))])
        :Column(crossAxisAlignment:CrossAxisAlignment.start,children:[left,const SizedBox(height:28),tools])),
    ]));
  }
  Widget pill(String label,bool on,VoidCallback onTap)=>Padding(padding:const EdgeInsets.only(right:8),child:InkWell(borderRadius:BorderRadius.circular(26),onTap:onTap,child:AnimatedContainer(duration:const Duration(milliseconds:200),height:46,padding:const EdgeInsets.symmetric(horizontal:22),alignment:Alignment.center,decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),color:on?NB.berry:const Color(0xB3FFFFFF),border:Border.all(color:on?NB.berry:_line)),child:Text(label,style:NB.sans(13.5,color:on?NB.cream:NB.ink,height:1.2)))));
  Widget chips()=>SingleChildScrollView(controller:_categoryScroll,scrollDirection:Axis.horizontal,child:Row(children:[
    Padding(padding:const EdgeInsets.only(right:8),child:InkWell(borderRadius:BorderRadius.circular(26),onTap:openDesigner,child:Container(height:46,padding:const EdgeInsets.fromLTRB(6,0,20,0),decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:NB.wineGradient,boxShadow:const [BoxShadow(color:Color(0x448A6A3B),blurRadius:22,offset:Offset(0,8))]),child:Row(mainAxisSize:MainAxisSize.min,children:[Container(width:34,height:34,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.cream,shape:BoxShape.circle),child:const Text('+',style:TextStyle(fontSize:24,height:1,color:NB.wine))),const SizedBox(width:10),Text('Thiết kế bánh riêng',style:NB.sans(13.5,color:NB.cream,weight:FontWeight.w500,height:1.2))])))),
    for(int i=0;i<_categories.length;i++)pill(_categories[i],category==i&&!onlyFavorites,()=>choose(i)),
    pill('♥ Yêu thích',onlyFavorites,()=>setState((){onlyFavorites=!onlyFavorites;category=0;page=0;})),
  ]));
  // NGOT_PHONE_GRID_V1 — điện thoại (ô hẹp): thẻ gọn, tên bánh nằm dưới ảnh thay vì trong khung kính.
  Widget designerCard({bool compact=false})=>compact?InkWell(borderRadius:BorderRadius.circular(24),onTap:openDesigner,child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[NB.wineDeep,NB.wineMid]),boxShadow:const [BoxShadow(color:Color(0x22A8834F),blurRadius:24,offset:Offset(0,10))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    Container(width:58,height:58,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.cream,shape:BoxShape.circle,boxShadow:[BoxShadow(color:Color(0x18FFFFFF),spreadRadius:8)]),child:const Text('+',style:TextStyle(fontSize:36,height:1,fontWeight:FontWeight.w300,color:NB.wine))),
    const SizedBox(height:14),
    Text('Thiết kế bánh của riêng bạn',textAlign:TextAlign.center,maxLines:2,style:NB.display(17,color:NB.petal,height:1.2)),
    const SizedBox(height:8),
    Text('Bấm để bắt đầu',textAlign:TextAlign.center,maxLines:1,style:NB.sans(12,color:NB.pinkText,height:1.2)),
  ]))):InkWell(borderRadius:BorderRadius.circular(32),onTap:openDesigner,child:Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(32),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[NB.wineDeep,NB.wineMid]),boxShadow:const [BoxShadow(color:Color(0x22A8834F),blurRadius:36,offset:Offset(0,16))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    Container(width:92,height:92,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.cream,shape:BoxShape.circle,boxShadow:[BoxShadow(color:Color(0x18FFFFFF),spreadRadius:12)]),child:const Text('+',style:TextStyle(fontSize:56,height:1,fontWeight:FontWeight.w300,color:NB.wine))),
    const SizedBox(height:18),
    FittedBox(fit:BoxFit.scaleDown,child:Text('Thiết kế chiếc bánh\ncủa riêng bạn',textAlign:TextAlign.center,style:NB.display(24,color:NB.petal,height:1.2))),
    const SizedBox(height:18),
    Text('Bấm để bắt đầu thiết kế',textAlign:TextAlign.center,style:NB.sans(13,color:NB.pinkText)),
  ])));
  Widget compactCard(_Cake cake)=>GestureDetector(onTap:()=>details(cake),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:_HoverCard(radius:22,onTap:()=>details(cake),image:NgotCoverFrame(x:cake.coverX,y:cake.coverY,zoom:cake.coverZoom,image:(alignment)=>_photo(cake.image,alignment:alignment)),children:[
      if(!cake.isAlbum)Positioned(top:8,right:8,child:Material(color:const Color(0xE6FFFDFA),shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:()=>favorite(cake),child:SizedBox(width:34,height:34,child:Icon(favorites.contains(cake.id)?Icons.favorite:Icons.favorite_border,color:NB.berry,size:17))))),
    ])),
    const SizedBox(height:9),
    Text(cake.isAlbum?albumHeading(cake):cake.priceLabel,maxLines:1,overflow:TextOverflow.ellipsis,style:cake.isAlbum?NB.mono(9.5,NB.berry):NB.sans(11.5,color:NB.berry,weight:FontWeight.w500,height:1.2)),
    const SizedBox(height:3),
    SizedBox(height:36,child:Text(cake.name,maxLines:2,overflow:TextOverflow.ellipsis,style:NB.display(14.5,height:1.22))),
  ]));
  Widget card(_Cake cake)=>cake.isAlbum?albumCard(cake):_HoverCard(onTap:()=>details(cake),image:NgotCoverFrame(x:cake.coverX,y:cake.coverY,zoom:cake.coverZoom,image:(alignment)=>_photo(cake.image,alignment:alignment)),children:[
    Positioned(top:14,right:14,child:Material(color:NB.petal,shape:const CircleBorder(),child:InkWell(customBorder:const CircleBorder(),onTap:()=>favorite(cake),child:SizedBox(width:46,height:46,child:Icon(favorites.contains(cake.id)?Icons.favorite:Icons.favorite_border,color:NB.berry,size:20))))),
    Positioned(left:10,right:10,bottom:10,child:ClipRRect(borderRadius:BorderRadius.circular(22),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:14,sigmaY:14),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xD9FFFFFF),Color(0x80FFFFFF)]),border:Border.all(color:const Color(0xE6FFFFFF))),child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text(cake.name,maxLines:2,overflow:TextOverflow.ellipsis,style:NB.display(17,height:1.2)),const SizedBox(height:3),Text(cake.priceLabel,style:NB.sans(12,color:NB.berry,weight:FontWeight.w500,height:1.3))])),
      const SizedBox(width:10),
      Container(width:38,height:38,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.berry,shape:BoxShape.circle),child:const Icon(Icons.north_east,color:NB.cream,size:18)),
    ]))))),
  ]);
  String albumHeading(_Cake cake) {
    return _categories[cake.category]=='Bánh cưới – Wedding Cake'?'THE WEDDING EDIT':'THE COLLECTION';
  }
  Widget albumCard(_Cake cake)=>_HoverCard(onTap:()=>details(cake),image:NgotCoverFrame(x:cake.coverX,y:cake.coverY,zoom:cake.coverZoom,image:(alignment)=>_photo(cake.image,alignment:alignment)),children:[
    Positioned(left:10,right:10,bottom:10,child:ClipRRect(borderRadius:BorderRadius.circular(22),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:14,sigmaY:14),child:Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xD9FFFFFF),Color(0x80FFFFFF)]),border:Border.all(color:const Color(0xE6FFFFFF))),child:Row(children:[
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text(albumHeading(cake),maxLines:1,overflow:TextOverflow.ellipsis,style:NB.mono(10,NB.berry)),const SizedBox(height:3),Text(cake.name,maxLines:2,overflow:TextOverflow.ellipsis,style:NB.display(17,height:1.2))])),
      const SizedBox(width:10),
      Container(width:38,height:38,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.berry,shape:BoxShape.circle),child:const Icon(Icons.north_east,color:NB.cream,size:18)),
    ]))))),
  ]);
  // NGOT_ALBUM_GROUPS_V1 — khu "Chọn nhóm, mở album" theo BAlbum, dựng từ album thật.
  static const _albumGroups=<String,List<String>>{
    'Theo dịp':['Bánh 8/3','Bánh Valentine 14/2','Bánh 30/4','Bánh 20/10','Bánh 20/11','Bánh mừng thọ','Bánh khai trương – Kỷ niệm doanh nghiệp','Mâm cúng thôi nôi – Đầy tháng'],
    'Cho bé':['Baby Cake – Bánh bé 2025–2026','Baby Cake – Bánh bé 2022–2023','Bánh bé 2021','Set quà xinh yêu cho bé','Album bánh cho bé','Pinata – Bánh đập'],
    'Bánh nữ – nam':['Bánh nữ 2025–2026','Bánh nữ 2022–2023','Bánh nữ 2021','Bánh nữ – For Girl','Bánh nam 2025–2026','Bánh nam 2022–2023','Bánh nam 2021','Đẳng cấp quý ông'],
    'Cưới & tiệc':['Bánh cưới – Wedding Cake','Teabreak – Setup bàn tiệc bánh','Tháp Donut nhà Ngọt','Cupcake & Cookie','Cookie vẽ'],
    'Bánh có sẵn & mini':['Bánh kem có sẵn – Bento & Mini','Bánh size mini siêu cưng','Birthday Cake Size Mini','Bánh hoa kem','Bánh bông lan trứng muối','Bánh sinh nhật rau câu','Jelly Cake Birthday','Korea Birthday Cake Style'],
  };
  int albumGroup=0;
  List<MapEntry<String,List<_Cake>>> albumGroups(){
    final albums=liveCakes.where((c)=>c.isAlbum).toList();
    final out=<String,List<_Cake>>{for(final k in [..._albumGroups.keys,'Mix & khác'])k:[]};
    for(final c in albums){
      final cat=_categories[c.category];
      final g=_albumGroups.entries.where((e)=>e.value.contains(cat)).map((e)=>e.key).firstOrNull??'Mix & khác';
      out[g]!.add(c);
    }
    for(final e in out.entries){final order=_albumGroups[e.key];if(order!=null)e.value.sort((a,b)=>order.indexOf(_categories[a.category]).compareTo(order.indexOf(_categories[b.category])));}
    return out.entries.where((e)=>e.value.isNotEmpty).toList();
  }
  Widget albumSection(bool mobile){
    final groups=albumGroups();
    if(groups.isEmpty)return const SizedBox.shrink();
    final cur=albumGroup.clamp(0,groups.length-1).toInt();
    final list=Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      for(int i=0;i<groups.length;i++)Container(decoration:const BoxDecoration(border:Border(top:BorderSide(color:Color(0xFFE7D8CC)))),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        MouseRegion(onEnter:mobile?null:(_)=>setState(()=>albumGroup=i),child:InkWell(onTap:()=>setState(()=>albumGroup=i),child:Padding(padding:const EdgeInsets.symmetric(vertical:20,horizontal:4),child:Row(children:[
          SizedBox(width:36,child:Text((i+1).toString().padLeft(2,'0'),style:NB.mono(12,NB.rose))),
          SizedBox(width:mobile?8:20),
          Expanded(child:AnimatedDefaultTextStyle(duration:const Duration(milliseconds:300),style:NB.display(mobile?24:32,color:cur==i?NB.berry:NB.rose,weight:FontWeight.w600,height:1.1),child:Text(groups[i].key))),
          Text('${groups[i].value.length} ALBUM',style:NB.mono(11,NB.rose)),
          SizedBox(width:mobile?10:20),
          AnimatedContainer(duration:const Duration(milliseconds:300),width:40,height:40,alignment:Alignment.center,decoration:BoxDecoration(shape:BoxShape.circle,color:cur==i?NB.berry:NB.cream),child:Text(cur==i?'–':'+',style:NB.sans(18,color:cur==i?NB.cream:NB.wine,height:1))),
        ])))),
        AnimatedSize(duration:const Duration(milliseconds:300),alignment:Alignment.topCenter,child:cur!=i?const SizedBox(width:double.infinity):Padding(padding:EdgeInsets.fromLTRB(mobile?4:56,0,4,26),child:Wrap(spacing:10,runSpacing:10,children:[
          for(final c in groups[i].value)InkWell(borderRadius:BorderRadius.circular(26),onTap:()=>details(c),child:Container(height:46,padding:const EdgeInsets.fromLTRB(20,0,8,0),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(26),border:Border.all(color:_line)),child:Row(mainAxisSize:MainAxisSize.min,children:[
            Text(c.name,style:NB.sans(14.5,color:NB.ink,height:1.2)),const SizedBox(width:10),
            Container(width:30,height:30,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.berry,shape:BoxShape.circle),child:const Icon(Icons.north_east,color:NB.cream,size:15)),
          ]))),
        ]))),
      ])),
      Container(height:1,color:const Color(0xFFE7D8CC)),
    ]);
    final first=groups[cur].value.first;
    final arch=AspectRatio(aspectRatio:4/5.4,child:Container(decoration:const BoxDecoration(borderRadius:BorderRadius.vertical(top:Radius.circular(200),bottom:Radius.circular(32)),boxShadow:[BoxShadow(color:Color(0x40A8834F),blurRadius:70,offset:Offset(0,30))]),child:ClipRRect(borderRadius:const BorderRadius.vertical(top:Radius.circular(200),bottom:Radius.circular(32)),child:Stack(fit:StackFit.expand,children:[
      const ColoredBox(color:NB.shell),
      for(int i=0;i<groups.length;i++)AnimatedOpacity(opacity:cur==i?1:0,duration:const Duration(milliseconds:900),child:AnimatedScale(scale:cur==i?1:1.12,duration:const Duration(milliseconds:1600),curve:Curves.easeOutExpo,child:_photo(groups[i].value.first.image))),
      Positioned(left:14,right:14,bottom:14,child:ClipRRect(borderRadius:BorderRadius.circular(26),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:14,sigmaY:14),child:InkWell(onTap:()=>details(first),child:Container(padding:const EdgeInsets.symmetric(horizontal:18,vertical:14),decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xD9FFFFFF),Color(0x80FFFFFF)]),border:Border.all(color:const Color(0xE6FFFFFF))),child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Text('ALBUM FACEBOOK',style:NB.mono(10,NB.berry)),const SizedBox(height:2),Text(groups[cur].key,maxLines:1,overflow:TextOverflow.ellipsis,style:NB.display(21,weight:FontWeight.w700))])),
        Container(width:40,height:40,alignment:Alignment.center,decoration:const BoxDecoration(color:NB.berry,shape:BoxShape.circle),child:const Icon(Icons.north_east,color:NB.cream,size:18)),
      ])))))),
    ]))));
    return NbContainer(padding:EdgeInsets.only(top:mobile?64:90),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('KHÁM PHÁ THEO NHÓM',style:NB.mono(12,NB.berry)),
      const SizedBox(height:14),
      Text('Chọn nhóm, mở album',style:NB.display(mobile?34:50,color:NB.wine,height:1.08)),
      const SizedBox(height:10),
      Text('Album mở trong tab mới trên Facebook của Ngọt, bạn vẫn giữ nguyên trang web.',style:NB.sans(14.5,color:NB.body,height:1.6)),
      const SizedBox(height:40),
      MediaQuery.sizeOf(context).width<1000
        ?Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:360),child:arch)),const SizedBox(height:32),list])
        :Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:list),const SizedBox(width:56),SizedBox(width:400,child:arch)]),
    ]));
  }
  List<_Cake> filteredCakes(){
    final filtered=liveCakes.where((e)=>(category==0||e.category==category)&&(!onlyFavorites||favorites.contains(e.id))&&('${e.name} ${_categories[e.category]}').toLowerCase().contains(query.toLowerCase())).toList();
    if(sort=='Mặc định'){final ordered=[...filtered.where((p)=>p.pinned),...filtered.where((p)=>!p.pinned)];filtered..clear()..addAll(ordered);}
    if(sort=='Tên A–Z') filtered.sort((a,b)=>a.name.compareTo(b.name));
    if(sort=='Tên Z–A') filtered.sort((a,b)=>b.name.compareTo(a.name));
    return filtered;
  }
  Widget catalog(bool mobile,List<_Cake> filtered)=>LayoutBuilder(builder:(context,c){
    final gap=mobile?12.0:20.0;
    final columns=mobile?2:((c.maxWidth+gap)/(270+gap)).floor().clamp(1,5);
    const perPage=8;final pages=(filtered.length/perPage).ceil();final current=pages==0?0:page.clamp(0,pages-1).toInt();final shown=filtered.skip(current*perPage).take(perPage).toList();
    final tileW=(c.maxWidth-gap*(columns-1))/columns;
    final compact=tileW<220;
    final tiles=<Widget>[if(current==0&&!onlyFavorites)designerCard(compact:compact),...shown.map(compact?compactCard:card)];
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      chips(),
      const SizedBox(height:26),
      Wrap(spacing:gap,runSpacing:mobile?14:22,children:[for(final t in tiles)SizedBox(width:tileW,height:tileW*5/4+(compact?58:0),child:t)]),
      if(shown.isEmpty)Padding(padding:const EdgeInsets.all(48),child:Center(child:Text(onlyFavorites?'Bạn chưa có bánh yêu thích.':'Không tìm thấy mẫu bánh phù hợp.',style:NB.sans(15)))),
      const SizedBox(height:40),
      if(pages>1)Wrap(alignment:WrapAlignment.center,spacing:8,runSpacing:8,children:[for(int i=0;i<pages;i++)InkWell(borderRadius:BorderRadius.circular(25),onTap:()=>setState(()=>page=i),child:Container(constraints:const BoxConstraints(minWidth:50),height:50,padding:const EdgeInsets.symmetric(horizontal:16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),color:current==i?NB.berry:const Color(0xB3FFFFFF),border:Border.all(color:current==i?NB.berry:_line)),child:Center(widthFactor:1,child:Text('${i+1}',style:NB.sans(14,color:current==i?NB.cream:NB.ink,height:1.2)))))]),
    ]);
  });
  Widget ctaBand(bool mobile)=>NbContainer(padding:EdgeInsets.only(top:72,bottom:mobile?60:90),child:ClipRRect(borderRadius:BorderRadius.circular(40),child:Container(
    padding:EdgeInsets.symmetric(horizontal:mobile?26:MediaQuery.sizeOf(context).width*.05,vertical:52),
    decoration:const BoxDecoration(gradient:NB.heroGradient),
    child:Stack(clipBehavior:Clip.none,children:[
      Positioned(right:-20,top:mobile?-60:-130,child:IgnorePointer(child:Text('Ngọt',style:NB.script(mobile?160:320,color:const Color(0x33FFFFFF))))),
      Wrap(alignment:WrapAlignment.spaceBetween,crossAxisAlignment:WrapCrossAlignment.center,spacing:24,runSpacing:24,children:[
        Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
          Text('Chưa thấy mẫu ưng ý?',style:NB.display(mobile?32:48,color:NB.petal,height:1.1)),
          const SizedBox(height:12),
          NgotCmsText('collection.quote','Cùng Ngọt thiết kế một chiếc bánh riêng cho khoảnh khắc của bạn.',style:NB.sans(15,color:NB.pinkText)),
        ]),
        Wrap(spacing:12,runSpacing:12,children:[
          NbButton('Gọi ${NgotCms.value('contact.phone','0911 398 999').split(RegExp(r'[–\n]')).first.trim()}',kind:NbButtonKind.light,onTap:NgotNavbar.callHotline),
          NbButton('Gửi ý tưởng',kind:NbButtonKind.lightOutline,onTap:openDesigner),
        ]),
      ]),
    ]),
  )));
  @override Widget build(BuildContext context){
    final mobile=MediaQuery.sizeOf(context).width<760;
    final filtered=filteredCakes();
    return Scaffold(backgroundColor:_ivory,floatingActionButton:NbScrollTopButton(controller:_pageScroll),body:SingleChildScrollView(controller:_pageScroll,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      hero(mobile,filtered),
      NbContainer(key:catalogKey,padding:const EdgeInsets.only(top:28),child:catalog(mobile,filtered)),
      albumSection(mobile),
      ctaBand(mobile),
      NbFooter(onNavigate:navigate),
    ])),
    bottomNavigationBar:mobile?NavigationBarTheme(data:NavigationBarThemeData(backgroundColor:NB.wine,indicatorColor:NB.cream,labelTextStyle:WidgetStatePropertyAll(NB.sans(11,color:NB.bg,height:1.2)),iconTheme:WidgetStateProperty.resolveWith((s)=>IconThemeData(color:s.contains(WidgetState.selected)?NB.wine:NB.bg))),child:NavigationBar(selectedIndex:onlyFavorites?2:1,onDestinationSelected:(i){if(i==0)navigate(0);if(i==1){choose(0);jump();}if(i==2){setState((){onlyFavorites=true;category=0;page=0;});jump();}if(i==3)openDesigner();},destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'Trang chủ'),NavigationDestination(icon:Icon(Icons.grid_view),label:'Bộ sưu tập'),NavigationDestination(icon:Icon(Icons.favorite_border),label:'Yêu thích'),NavigationDestination(icon:Icon(Icons.add_circle_outline),label:'Thiết kế')])):null);
  }
}

class _HoverCard extends StatefulWidget {
  final Widget image;
  final List<Widget> children;
  final VoidCallback onTap;
  final double radius;
  const _HoverCard({required this.image,required this.children,required this.onTap,this.radius=32});
  @override State<_HoverCard> createState()=>_HoverCardState();
}
class _HoverCardState extends State<_HoverCard>{
  bool hover=false;
  @override Widget build(BuildContext context)=>MouseRegion(cursor:SystemMouseCursors.click,onEnter:(_)=>setState(()=>hover=true),onExit:(_)=>setState(()=>hover=false),child:GestureDetector(onTap:widget.onTap,child:Container(
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(widget.radius),color:NB.shell,boxShadow:const [BoxShadow(color:Color(0x22A8834F),blurRadius:36,offset:Offset(0,16))]),
    child:ClipRRect(borderRadius:BorderRadius.circular(widget.radius),child:Stack(fit:StackFit.expand,children:[
      AnimatedScale(scale:hover?1.07:1,duration:const Duration(milliseconds:900),curve:Curves.easeOut,child:widget.image),
      ...widget.children,
    ])),
  )));
}
