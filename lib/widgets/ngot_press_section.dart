import '../services/ngot_cms.dart';
import '../services/ngot_press.dart';
import '../services/ngot_cover_frame.dart';
import 'package:flutter/material.dart';
import 'ngot_burgundy.dart';
import '../services/ngot_link.dart';

class NgotPressSection extends StatelessWidget {
  const NgotPressSection({super.key});
  static const _gold = Color(0xFFA8834F);
  static const _pink = Color(0xFFE7D8CC);
  Widget _image(String asset, String url, Alignment alignment, {BoxFit fit=BoxFit.cover}) {
    const placeholder = ColoredBox(color: _pink, child: Center(child: Icon(Icons.image_outlined, color: _gold, size: 32)));
    Widget network(String v) => v.isEmpty ? placeholder : Image.network(v.startsWith('/media/')?'${NgotCms.base}$v':v,fit:fit,alignment:alignment,width:double.infinity,webHtmlElementStrategy:WebHtmlElementStrategy.fallback,errorBuilder:(_,__,___)=>placeholder);
    return asset.startsWith('assets/') ? Image.asset(asset,fit:fit,alignment:alignment,width:double.infinity,errorBuilder:(_,__,___)=>network(url)) : network(asset);
  }

  Future<void> _open(BuildContext context, String url) async {
    try {
      if (await ngotOpenExternal(Uri.parse(url))) return;
    } catch (_) {}
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể mở bài viết. Vui lòng thử lại.')));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String,String>>(valueListenable:NgotCms.changes,builder:(context,values,_){
    final articles=ngotPressOrdered(ngotPressRows(values[ngotPressKey])).where((r)=>r['visible']==true && ngotPressUrl(r['url'].toString())).toList();
    if(articles.isEmpty)return const SizedBox.shrink();
    final w=MediaQuery.sizeOf(context).width;
    return NbContainer(
      padding: EdgeInsets.only(top: w < 760 ? 60 : 90, bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        NgotCmsText("press.label", 'BÁO CHÍ & TRUYỀN THÔNG', style: NB.mono(12, NB.berry)),
        const SizedBox(height: 14),
        NgotCmsText("press.title", 'Ngọt qua góc nhìn báo chí', style: NB.display(w < 760 ? 34 : 52, color: NB.wine, height: 1.08)),
        const SizedBox(height: 12),
        NgotCmsText("press.subtitle", 'Hành trình đam mê, sáng tạo và nghệ thuật làm bánh.', style: NB.sans(15)),
        const SizedBox(height: 30),
        LayoutBuilder(builder: (context, c) {
          final columns = c.maxWidth >= 1050 ? 4 : c.maxWidth >= 580 ? 2 : 1;
          const gap = 18.0;
          final cardWidth = (c.maxWidth - (columns - 1) * gap) / columns;
          return Wrap(spacing: gap, runSpacing: gap, children: [
            for (int i = 0; i < articles.length; i++)
              SizedBox(width: cardWidth, child: _PressCard(
                number: (i + 1).toString().padLeft(2, '0'),
                article: articles[i],
                image: NgotCoverFrame(x:ngotCoverPosition(articles[i]['x']),y:ngotCoverPosition(articles[i]['y']),zoom:ngotCoverZoom(articles[i]['zoom']),image:(alignment)=>_image(articles[i]['image'].toString(),articles[i]['fallback']?.toString()??'',alignment)),
                onTap: () => _open(context, articles[i]['url'].toString()),
              )),
          ]);
        }),
      ]),
    );
    });
  }
}

class _PressCard extends StatefulWidget {
  final String number;
  final Map<String,dynamic> article;
  final Widget image;
  final VoidCallback onTap;
  const _PressCard({required this.number, required this.article, required this.image, required this.onTap});
  @override State<_PressCard> createState() => _PressCardState();
}
class _PressCardState extends State<_PressCard> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => hover = true),
    onExit: (_) => setState(() => hover = false),
    child: GestureDetector(onTap: widget.onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      transform: Matrix4.translationValues(0, hover ? -6 : 0, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), border: Border.all(color: const Color(0xFFE7D8CC)), boxShadow: const [BoxShadow(color: Color(0x14A8834F), blurRadius: 30, offset: Offset(0, 12))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(18), child: AspectRatio(aspectRatio: 16 / 10, child: ColoredBox(color: NB.shell, child: widget.image))),
        const SizedBox(height: 16),
        Text('${widget.number} · ${widget.article['source']}'.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: NB.mono(11, NB.berry)),
        const SizedBox(height: 12),
        SizedBox(height: 86, child: Text(widget.article['title'].toString(), maxLines: 3, overflow: TextOverflow.ellipsis, style: NB.display(19, weight: FontWeight.w600, height: 1.35))),
        const SizedBox(height: 12),
        Container(height: 1, color: const Color(0xFFE7D8CC)),
        const SizedBox(height: 12),
        Text('Đọc bài viết ↗', style: NB.sans(13, color: NB.berry, weight: FontWeight.w500)),
      ]),
    )),
  );
}
