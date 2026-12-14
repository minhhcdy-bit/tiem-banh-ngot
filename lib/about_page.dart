import 'widgets/ngot_customer_letters.dart';
import 'services/ngot_visual_scope.dart';
// NGOT_CMS_IMAGE_V1
// NGOT_BURGUNDY_V1 — trang "Về Ngọt" theo thiết kế burgundy.
import 'services/ngot_cms.dart';
import 'services/ngot_media.dart';
import 'widgets/ngot_burgundy.dart';
import 'widgets/ngot_press_section.dart';
import 'widgets/ngot_customer_marquee.dart';
import 'widgets/ngot_navbar.dart';
import 'widgets/ngot_quick_contact.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'package:video_player/video_player.dart';
import 'services/ngot_link.dart';

const Color ivory = NB.bg;
const Color pink = NB.shell;
const Color blush = Color(0xFFE7D8CC);
const Color gold = NB.rose;
const Color brown = NB.ink;
const Color cream = Color(0xFFF4E8E2);
const Color green = Color(0xFF285B4C);

class AboutPage extends StatefulWidget {
  final bool initialContact;
  const AboutPage({super.key, this.initialContact = false});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final _scroll = ScrollController();
  final _brand = GlobalKey();
  final _press = GlobalKey();
  final _products = GlobalKey();
  final _map = GlobalKey();
  late int _active;
  @override
  void initState() {
    super.initState();
    _active = widget.initialContact ? 3 : 1;
    if (widget.initialContact) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(_map);
      });
    }
  }
  @override
  void dispose() { _scroll.dispose(); super.dispose(); }
  void _show(GlobalKey key) {
    final target = key.currentContext;
    if (target == null || !_scroll.hasClients) return;
    Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }
  void _navigate(int index) {
    final preview=NgotVisualScope.of(context);
    if(preview!=null){preview.navigate(index);return;}
    if (index == 0) { Navigator.pop(context, 'home'); return; }
    if (index == 2) { Navigator.pop(context, 'collection'); return; }
    if (index == 4) { Navigator.pop(context, 'policy'); return; } // NGOT_POLICY_PAGE_V1
    setState(() => _active = index);
    if (index == 3) { _show(_map); }
    else if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    }
  }
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 900;
    return Scaffold(
      backgroundColor: NB.bg,
      floatingActionButton: NbScrollTopButton(controller: _scroll), // NGOT_SCROLL_TOP_V1
      bottomNavigationBar: NbQuickContactBar.forWidth(context), // NGOT_QUICK_CONTACT_V1
      body: SingleChildScrollView(controller: _scroll, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _AboutHeroSection(mobile: mobile, active: _active, onNavigate: _navigate, onExplore: () => _show(_brand)),
        const _FeatureBar(),
        KeyedSubtree(key: _brand, child: _BrandSection(mobile: mobile)),
        KeyedSubtree(key: _products, child: const NgotCustomerLetters()), // NGOT_CUSTOMER_LETTERS_V1 thay cho "Đa dạng cho mọi khoảnh khắc"
        const NgotCustomerMarquee(), // NGOT_CUSTOMER_MARQUEE_V3 — ảnh khách thật, dưới "Đa dạng cho mọi khoảnh khắc"
        KeyedSubtree(key: _press, child: const NgotPressSection()),
        KeyedSubtree(key: _map, child: _StoreMapSection(mobile: mobile)),
        const SizedBox(height: 70),
        NbFooter(onNavigate: _navigate),
      ])),
    );
  }
}

class _AboutHeroSection extends StatelessWidget {
  final bool mobile;
  final int active;
  final ValueChanged<int> onNavigate;
  final VoidCallback onExplore;
  const _AboutHeroSection({required this.mobile, required this.active, required this.onNavigate, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final title = NB.display(w < 760 ? 54 : 84, color: NB.petal, spacing: -2, height: 1.02);
    Widget stat(String n, String l) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(color: const Color(0x66FFFFFF), borderRadius: BorderRadius.circular(22), border: Border.all(color: NB.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(n, style: NB.display(34, color: NB.petal, height: 1)),
        const SizedBox(height: 8),
        Text(l.toUpperCase(), style: NB.mono(10, NB.pinkLine)),
      ]),
    );
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(width: 44, height: 1, color: NB.pinkLine), const SizedBox(width: 14), Text('CÂU CHUYỆN', style: NB.mono(12, NB.pinkLine))]),
      const SizedBox(height: 22),
      Text('Câu chuyện', style: title),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'của ', style: title),
        WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: NbGradientText('NGỌT', style: title.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600), gradient: NB.lightGradient)),
      ])),
      const SizedBox(height: 20),
      NgotCmsText("about.tagline", 'Ngọt ngào trong từng khoảnh khắc.', style: NB.display(22, color: NB.glow, weight: FontWeight.w500, style: FontStyle.italic, height: 1.3)),
      const SizedBox(height: 18),
      ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: NgotCmsText("about.story", 'Ra đời từ cuối năm 2019 tại Cà Mau, Ngọt – CUSTOM CAKE mang trong mình mong muốn biến những chiếc bánh thành món quà lưu giữ cảm xúc và những kỷ niệm đáng nhớ.',
        style: NB.sans(15.5, color: NB.pinkText, weight: FontWeight.w300, height: 1.85))),
      const SizedBox(height: 28),
      Wrap(spacing: 12, runSpacing: 12, children: [
        NbButton('Khám phá hành trình →', field: 'about.cta', kind: NbButtonKind.light, onTap: onExplore),
        NbButton('Xem bộ sưu tập', kind: NbButtonKind.lightOutline, onTap: () => onNavigate(2)),
      ]),
      const SizedBox(height: 40),
      Wrap(spacing: 12, runSpacing: 12, children: [stat('2019', 'Ra đời tại Cà Mau'), stat('9', 'Dòng bánh theo dịp'), stat('100%', 'Thiết kế theo yêu cầu')]),
    ]);
    // NGOT_ABOUT_HERO_FRAME_V2 — ảnh bánh trong khung vòm nhiều lớp: vòm nền lệch, viền ngà, đường viền mảnh, nhãn nổi.
    const arch = BorderRadius.vertical(top: Radius.circular(400), bottom: Radius.circular(36));
    const inner = BorderRadius.vertical(top: Radius.circular(400), bottom: Radius.circular(28));
    final photo = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: mobile ? 330 : 440),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Stack(clipBehavior: Clip.none, children: [
          // Vòm nền lệch phía sau.
          Positioned(left: 22, top: 26, right: -22, bottom: -26, child: IgnorePointer(child: Container(
            decoration: const BoxDecoration(borderRadius: arch, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE7D8CC), Color(0xFFE7D8CC)])),
          ))),
          // Đường viền mảnh bao ngoài.
          Positioned(left: -12, top: -12, right: -12, bottom: -12, child: IgnorePointer(child: Container(
            decoration: BoxDecoration(borderRadius: const BorderRadius.vertical(top: Radius.circular(400), bottom: Radius.circular(44)), border: Border.all(color: const Color(0x66A8834F))),
          ))),
          // Ảnh với viền ngà.
          Positioned.fill(child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDFA),
              borderRadius: arch,
              boxShadow: [BoxShadow(color: Color(0x4D3A2620), blurRadius: 60, offset: Offset(0, 28)), BoxShadow(color: Color(0x1A3A2620), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: ClipRRect(
              borderRadius: inner,
              child: NgotMedia.image('assets/images/about_hero_cake.webp', fit: BoxFit.cover, alignment: const Alignment(0, -.2), filterQuality: FilterQuality.high),
            ),
          )),
          // Nhãn nổi góc dưới.
          Positioned(
            left: mobile ? -10 : -28, bottom: mobile ? 22 : 34,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
              decoration: BoxDecoration(
                color: const Color(0xF2FFFDFA),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0x33A8834F)),
                boxShadow: const [BoxShadow(color: Color(0x2E3A2620), blurRadius: 26, offset: Offset(0, 12))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 34, height: 34, alignment: Alignment.center,
                  decoration: const BoxDecoration(color: NB.berry, shape: BoxShape.circle),
                  child: const Icon(Icons.auto_awesome, size: 17, color: NB.cream),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Nặn tay từng chi tiết', style: NB.sans(13.5, color: NB.ink, weight: FontWeight.w700, height: 1.25)),
                  Text('Bánh điêu khắc 3D', style: NB.sans(11.5, color: NB.muted, height: 1.3)),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
    return NbHeroBackground(child: Column(children: [
      NgotNavbar(activeIndex: active, transparent: true, onNavigate: onNavigate),
      NbContainer(
        padding: EdgeInsets.only(top: 30, bottom: mobile ? 80 : 120),
        child: mobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 48), Center(child: Padding(padding: const EdgeInsets.all(14), child: photo))])
          : Row(children: [Expanded(child: text), const SizedBox(width: 48), Expanded(child: Center(child: photo))]),
      ),
    ]));
  }
}

class _FeatureBar extends StatelessWidget {
  const _FeatureBar();
  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.cake_outlined, 'Thiết kế theo yêu cầu', 'Cá nhân hóa theo ý tưởng của bạn'),
      (Icons.eco_outlined, 'Nguyên liệu chất lượng', 'Tươi ngon, an toàn'),
      (Icons.favorite_border, 'Tỉ mỉ trong từng chi tiết', 'Chăm chút như một món quà'),
      (Icons.card_giftcard_outlined, 'Đồng hành mọi dịp', 'Sinh nhật, thôi nôi, kỷ niệm, sự kiện...'),
    ];
    final w = MediaQuery.sizeOf(context).width;
    Widget item((IconData, String, String) e) => Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: const Color(0x66FFFFFF), borderRadius: BorderRadius.circular(24), border: Border.all(color: NB.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0x66FFFFFF), borderRadius: BorderRadius.circular(16)), child: Icon(e.$1, color: NB.petal, size: 26)),
        const SizedBox(height: 12),
        Text(e.$2, style: NB.display(19, color: NB.petal, weight: FontWeight.w600, height: 1.25)),
        const SizedBox(height: 12),
        Text(e.$3, style: NB.sans(13, color: NB.pinkText, weight: FontWeight.w300)),
      ]),
    );
    final cols = w >= 1000 ? 4 : w >= 560 ? 2 : 1;
    return Transform.translate(
      offset: const Offset(0, -44),
      child: NbContainer(child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: NB.heroGradient, borderRadius: BorderRadius.circular(32), boxShadow: const [BoxShadow(color: Color(0x408A6A3B), blurRadius: 50, offset: Offset(0, 24))]),
        child: LayoutBuilder(builder: (context, b) {
          final iw = (b.maxWidth - 16 * (cols - 1)) / cols;
          return Wrap(spacing: 16, runSpacing: 16, children: [for (final e in items) SizedBox(width: iw, child: item(e))]);
        }),
      )),
    );
  }
}

// NGOT_BRAND_LETTER_V4 — "Lá thư của Ngọt" bản gọn: giữ nguyên toàn bộ câu chuyện, chỉ xếp lại
// thành 3 tầng: (1) video khung giấy | tiêu đề + mở đầu, (2) lưới "những đôi tay",
// (3) chân thư: hai đoạn cuối + lời ký. Bỏ câu trích lặp và khối liên hệ (đã có ở "Ghé thăm Ngọt").
class _BrandSection extends StatelessWidget {
  final bool mobile;
  const _BrandSection({required this.mobile});

  static const _p1 = 'Ngọt bắt đầu từ năm 2019, ở một góc nhỏ của Cà Mau, với một ý nghĩ giản dị: mỗi chiếc bánh nên mang theo câu chuyện của người đặt nó.';
  static const _p2 = 'Từ chiếc bánh cá khô bổi đầu tiên, một món quê được nặn bằng kem, Ngọt hiểu rằng khách không chỉ tìm một chiếc bánh đẹp. Khách tìm một cách để nói điều khó nói thành lời: lời chúc dành cho mẹ, lời hẹn với người thương, niềm vui ngày con tròn tuổi.';
  static const _p3 = 'Ở Ngọt, chiếc bánh không thuộc về riêng ai. Có người đứng ở quầy, lắng nghe khách kể, ghi lại từng màu, từng chữ. Có người thức sớm nhóm lò, nướng những lớp bánh đầu ngày. Có người đánh kem, chà láng, kiên nhẫn đến khi mặt bánh mịn như lụa. Có người nặn từng cánh hoa, từng nhân vật nhỏ xíu. Có người cẩn thận đặt bánh vào hộp, thắt nơ, gửi đi. Và có những người lặng lẽ phía sau, để mọi việc luôn được chu toàn.';
  static const _p4 = 'Mỗi chiếc bánh rời Ngọt là kết quả của nhiều đôi tay như thế: tỉ mỉ, lặng lẽ và thương nghề.';
  static const _p5 = 'Bảy năm qua, Ngọt được kể lại qua hàng nghìn chiếc bánh mỗi năm. Điều Ngọt giữ gìn nhất vẫn là khoảnh khắc khách mở hộp và mỉm cười.';
  static const _p6 = 'Nay, Ngọt mở thêm một ô cửa, tiembanhngot.vn, để khách ghé xem những câu chuyện đã được kể, và kể cho Ngọt nghe câu chuyện tiếp theo.';
  static const _roles = ['Lắng nghe', 'Nhóm lò', 'Chà láng', 'Nặn hoa', 'Thắt nơ', 'Phía sau'];
  static const _hair = Color(0x47B79A7E);
  static const _paper = Color(0xFFFFFDFA);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;
    final body = NB.sans(mobile ? 14.5 : 15.5, color: NB.body, height: 1.75);

    final p3 = NgotCms.value('about.brand.p3', _p3);
    final sentences = RegExp(r'[^.!?]+[.!?]').allMatches(p3).map((m) => m.group(0)!.trim()).toList();
    final hands = sentences.length == 7 ? sentences.sublist(1) : null;
    final lead = hands != null ? sentences.first : p3;

    // Video trong khung giấy, hơi nghiêng.
    final mat = Container(
      padding: EdgeInsets.all(mobile ? 9 : 12),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0x26B79A7E)),
        boxShadow: const [
          BoxShadow(color: Color(0x1F8A6A3B), blurRadius: 36, offset: Offset(0, 22)),
          BoxShadow(color: Color(0x0F8A6A3B), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AspectRatio(aspectRatio: 1320 / 1734, child: ClipRRect(borderRadius: BorderRadius.circular(2), child: const _BrandVideo())),
        Padding(
          padding: EdgeInsets.fromLTRB(4, mobile ? 10 : 12, 4, 2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Một ngày ở Ngọt', maxLines: 1, style: NB.script(mobile ? 24 : 28, color: NB.berry)))),
            const SizedBox(width: 8),
            Text('CÀ MAU · 2019', style: NB.mono(9.5, NB.rose)),
          ]),
        ),
      ]),
    );
    final framed = Transform.rotate(angle: mobile ? 0 : -0.024, child: mat);

    // Tầng 1: tiêu đề + mở đầu (chữ hoa lớn) + đoạn 2 + câu đúc kết.
    final p1 = NgotCms.value('about.brand.p1', _p1);
    final intro = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      NgotCmsText('about.brand.label', 'VỀ THƯƠNG HIỆU', style: NB.mono(11.5, NB.berry)),
      SizedBox(height: mobile ? 12 : 14),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Ngọt – ', style: NB.display(mobile ? 32 : 44, color: NB.wine, height: 1.12)),
        TextSpan(text: 'những đôi tay cùng kể một câu chuyện', style: NB.display(mobile ? 32 : 44, color: const Color(0xFFA8834F), weight: FontWeight.w600, style: FontStyle.italic, height: 1.12)),
      ])),
      SizedBox(height: mobile ? 20 : 26),
      if (p1.isNotEmpty)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 2),
            child: Text(p1.characters.first, style: NB.display(mobile ? 58 : 72, color: NB.berry, weight: FontWeight.w600, height: .92)),
          ),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(p1.characters.skip(1).toString(), style: body))),
        ]),
      SizedBox(height: mobile ? 12 : 14),
      NgotCmsText('about.brand.p2', _p2, style: body),
      SizedBox(height: mobile ? 18 : 22),
      Container(
        padding: EdgeInsets.only(left: mobile ? 16 : 20),
        decoration: const BoxDecoration(border: Border(left: BorderSide(color: NB.berry, width: 1.5))),
        child: NgotCmsText('about.brand.p4', _p4,
            style: NB.display(mobile ? 19 : 22, color: NB.wine, weight: FontWeight.w500, style: FontStyle.italic, height: 1.4)),
      ),
    ]);

    // Tầng 2: "những đôi tay" — câu dẫn + lưới 6 ô (giữ nguyên từng câu).
    Widget hand(int i, int cols) {
      final col = i % cols, rowIdx = i ~/ cols, rows = (6 / cols).ceil();
      return Container(
        padding: EdgeInsets.fromLTRB(col == 0 ? 0 : (mobile ? 12 : 24), mobile ? 14 : 18, mobile ? 12 : 24, mobile ? 14 : 18),
        decoration: BoxDecoration(
          border: Border(
            right: col < cols - 1 ? const BorderSide(color: _hair) : BorderSide.none,
            bottom: rowIdx < rows - 1 ? const BorderSide(color: _hair) : BorderSide.none,
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_roles[i], style: NB.script(mobile ? 26 : 30, color: NB.berry)),
          const SizedBox(height: 6),
          Text(hands![i], style: NB.sans(mobile ? 13 : 14, color: NB.muted, height: 1.6)),
        ]),
      );
    }

    final cols = wide ? 3 : 2;
    final handsBlock = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Flexible(child: Text(lead, style: NB.display(mobile ? 20 : 24, color: NB.wine, weight: FontWeight.w500, style: FontStyle.italic, height: 1.35))),
        if (wide) ...[const SizedBox(width: 24), Expanded(child: Container(height: 1, color: _hair))],
      ]),
      SizedBox(height: mobile ? 8 : 10),
      if (hands != null)
        for (int r = 0; r < (6 / cols).ceil(); r++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (int c = 0; c < cols; c++) Expanded(child: r * cols + c < 6 ? hand(r * cols + c, cols) : const SizedBox()),
            ]),
          )
      else
        Text(p3, style: body),
    ]);

    // Tầng 3: chân thư — hai đoạn cuối + lời ký.
    final signature = Column(crossAxisAlignment: wide ? CrossAxisAlignment.end : CrossAxisAlignment.center, children: [
      NgotCmsText('about.brand.closing', 'Mỗi chiếc bánh, một câu chuyện ngọt ngào.',
          style: NB.script(mobile ? 30 : 36, color: NB.berry), textAlign: wide ? TextAlign.right : TextAlign.center),
      const SizedBox(height: 8),
      Text('— NGỌT, CÀ MAU', style: NB.mono(10.5, NB.rose)),
    ]);
    final closing = Container(
      padding: EdgeInsets.only(top: mobile ? 22 : 30),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _hair))),
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 4, child: NgotCmsText('about.brand.p5', _p5, style: body)),
              const SizedBox(width: 36),
              Expanded(flex: 4, child: NgotCmsText('about.brand.p6', _p6, style: body)),
              const SizedBox(width: 36),
              Expanded(flex: 4, child: signature),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              NgotCmsText('about.brand.p5', _p5, style: body),
              const SizedBox(height: 12),
              NgotCmsText('about.brand.p6', _p6, style: body),
              SizedBox(height: mobile ? 26 : 32),
              signature,
            ]),
    );

    final top = wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SizedBox(width: w >= 1240 ? 340 : 300, child: framed),
            SizedBox(width: w >= 1240 ? 80 : 56),
            Expanded(child: intro),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            intro,
            SizedBox(height: mobile ? 30 : 40),
            Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: mobile ? 260 : 320), child: framed)),
          ]);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00FFFDFA), Color(0xFFFFFDFA), Color(0xFFFFFDFA), Color(0x00FFFDFA)], stops: [0, .08, .92, 1]),
      ),
      child: NbContainer(
        padding: EdgeInsets.only(top: mobile ? 52 : 84, bottom: mobile ? 44 : 72),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              top,
              SizedBox(height: mobile ? 44 : 64),
              handsBlock,
              SizedBox(height: mobile ? 34 : 44),
              closing,
            ]),
          ),
        ),
      ),
    );
  }
}

class _ProductSection extends StatelessWidget {
  final bool mobile;
  final VoidCallback onExplore;
  const _ProductSection({required this.mobile, required this.onExplore});
  static const products = [
    ('Bánh sinh nhật', 'assets/images/about_category_01.png'),
    ('Bánh đầy tháng – thôi nôi', 'assets/images/about_category_02.png'),
    ('Bánh cưới', 'assets/images/about_category_03.png'),
    ('Bánh Bento', 'assets/images/about_category_04.png'),
    ('Bánh kỷ niệm', 'assets/images/about_category_05.png'),
    ('Bánh khai trương', 'assets/images/about_category_06.png'),
    ('Cupcake', 'assets/images/about_category_07.png'),
    ('Tiệc bánh ngọt', 'assets/images/about_category_08.png'),
    ('Bánh sự kiện doanh nghiệp', 'assets/images/about_category_09.png'),
  ];
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // NGOT_PRODUCTS_PHONE_V1 — điện thoại: tiêu đề gọn hơn, thẻ nhỏ vuốt ngang thay cho lưới 2 cột.
    final phone = w < 600;
    return NbContainer(
      padding: EdgeInsets.only(top: phone ? 48 : 80, bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, spacing: 16, runSpacing: 16, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            NgotCmsText("about.categories.label", 'SẢN PHẨM CỦA NGỌT', style: NB.mono(phone ? 11 : 12, NB.berry)),
            SizedBox(height: phone ? 10 : 14),
            NgotCmsText("about.categories", 'Đa dạng cho mọi khoảnh khắc', style: NB.display(phone ? 27 : w < 760 ? 34 : 52, color: NB.wine, height: 1.12)),
          ]),
          if (!phone) NbButton('Khám phá bộ sưu tập →', height: 52, onTap: onExplore),
        ]),
        SizedBox(height: phone ? 20 : 34),
        phone
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _PhoneCarousel(onTap: onExplore),
              const SizedBox(height: 18),
              Align(alignment: Alignment.centerLeft, child: NbButton('Khám phá bộ sưu tập →', height: 44, onTap: onExplore)),
            ])
          : w >= 1000
          ? SizedBox(height: 460, child: _ExpandingPanels(onTap: onExplore))
          : LayoutBuilder(builder: (context, b) {
              final cols = b.maxWidth >= 600 ? 3 : 2;
              final tw = (b.maxWidth - 12 * (cols - 1)) / cols;
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (int i = 0; i < products.length; i++) SizedBox(width: tw, height: tw * 1.25, child: _Panel(index: i, expanded: true, onTap: onExplore)),
              ]);
            }),
      ]),
    );
  }
}

/// Dải ảnh xếp dọc, mở rộng khi rê chuột (thiết kế "xp").
class _ExpandingPanels extends StatefulWidget {
  final VoidCallback onTap;
  const _ExpandingPanels({required this.onTap});
  @override
  State<_ExpandingPanels> createState() => _ExpandingPanelsState();
}

class _ExpandingPanelsState extends State<_ExpandingPanels> {
  int open = 0;
  @override
  Widget build(BuildContext context) => Row(children: [
    for (int i = 0; i < _ProductSection.products.length; i++) ...[
      if (i > 0) const SizedBox(width: 10),
      Expanded(
        flex: open == i ? 5 : 1,
        child: MouseRegion(onEnter: (_) => setState(() => open = i), child: _Panel(index: i, expanded: open == i, onTap: widget.onTap)),
      ),
    ],
  ]);
}

/// NGOT_PHONE_CAROUSEL_V2 — dải thẻ 3D cho điện thoại: thẻ giữa nổi lên, thẻ hai bên nghiêng
/// và lùi lại, ánh sáng lướt qua thẻ đang xem, tự chạy và dừng khi khách vuốt.
class _PhoneCarousel extends StatefulWidget {
  final VoidCallback onTap;
  const _PhoneCarousel({required this.onTap});
  @override
  State<_PhoneCarousel> createState() => _PhoneCarouselState();
}

class _PhoneCarouselState extends State<_PhoneCarousel> with TickerProviderStateMixin {
  static final int n = _ProductSection.products.length;
  late final PageController page = PageController(viewportFraction: .52, initialPage: n * 200);
  late final AnimationController shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();
  late final AnimationController intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  Timer? timer;
  int current = 0;

  @override
  void initState() {
    super.initState();
    _startAuto();
  }

  void _startAuto() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 3400), (_) {
      if (!mounted || !page.hasClients) return;
      page.nextPage(duration: const Duration(milliseconds: 750), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    page.dispose();
    shine.dispose();
    intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          height: 268,
          child: NotificationListener<ScrollNotification>(
            onNotification: (e) {
              if (e is ScrollStartNotification && e.dragDetails != null) timer?.cancel();
              if (e is ScrollEndNotification) _startAuto();
              return false;
            },
            child: OverflowBox(
              maxWidth: MediaQuery.sizeOf(context).width,
              child: PageView.builder(
                controller: page,
                clipBehavior: Clip.none,
                onPageChanged: (i) => setState(() => current = i % n),
                itemBuilder: (_, i) => AnimatedBuilder(
                  animation: Listenable.merge([page, intro]),
                  builder: (context, _) {
                    final pos = page.hasClients && page.position.haveDimensions ? page.page! : (n * 200).toDouble();
                    final d = (pos - i).clamp(-2.0, 2.0);
                    final t = d.abs().clamp(0.0, 1.0);
                    // thẻ xuất hiện lần lượt khi vừa vào trang
                    final delay = ((i - n * 200 + 1).clamp(0, 3)) * .18;
                    final enter = Curves.easeOutCubic.transform(((intro.value - delay) / (1 - delay)).clamp(0.0, 1.0));
                    return Opacity(
                      opacity: (1 - t * .35) * enter,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .0012)
                          ..translate(0.0, 18 * t + 40 * (1 - enter))
                          ..rotateY(d * .42)
                          ..rotateZ(d * -.035)
                          ..scale(1 - .16 * t),
                        child: _MiniCard(index: i % n, focus: 1 - t, shine: shine, onTap: () {
                          if (t > .5) {
                            page.animateToPage(i, duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic);
                          } else {
                            widget.onTap();
                          }
                        }),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // thanh tiến độ: đoạn đang xem kéo dài thành viên thuốc
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int k = 0; k < n; k++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: k == current ? 26 : 6,
              height: 6,
              decoration: BoxDecoration(color: k == current ? NB.berry : const Color(0x558A6A3B), borderRadius: BorderRadius.circular(3)),
            ),
        ]),
      ]);
}

/// Thẻ nhỏ cho điện thoại: ảnh bo tròn, tên bánh trên nền tối mờ ở đáy.
class _MiniCard extends StatelessWidget {
  final int index;
  final double focus; // 1 = thẻ ở giữa
  final Animation<double> shine;
  final VoidCallback onTap;
  const _MiniCard({required this.index, required this.focus, required this.shine, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = _ProductSection.products[index];
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: NB.shell,
            boxShadow: [BoxShadow(color: Color.lerp(const Color(0x14A8834F), const Color(0x558A6A3B), focus)!, blurRadius: 10 + 22 * focus, offset: Offset(0, 4 + 12 * focus))],
            border: Border.all(color: Color.lerp(const Color(0x00FFFFFF), const Color(0xCCFFFDFA), focus)!, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(fit: StackFit.expand, children: [
              Transform.scale(
                scale: 1.08 - .08 * focus,
                child: NgotMedia.image(p.$2, fit: BoxFit.cover, alignment: Alignment(0, index == 2 || index == 8 ? .85 : .4), filterQuality: FilterQuality.high),
              ),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment(0, .05), end: Alignment.bottomCenter, colors: [Color(0x002A1C16), Color(0xC02A1C16)]))),
              // ánh sáng lướt chéo qua thẻ đang xem
              if (focus > .6)
                AnimatedBuilder(
                  animation: shine,
                  builder: (_, __) {
                    final x = -1.6 + shine.value * 3.6;
                    return Opacity(
                      opacity: (focus - .6) / .4,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                        begin: Alignment(x - .5, -1), end: Alignment(x + .5, 1),
                        colors: const [Color(0x00FFFFFF), Color(0x40FFFFFF), Color(0x00FFFFFF)],
                        stops: const [.35, .5, .65],
                      ))),
                    );
                  },
                ),
              Positioned(
                left: 10, top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xCCFFFDFA), borderRadius: BorderRadius.circular(10)),
                  child: Text((index + 1).toString().padLeft(2, '0'), style: NB.mono(10, NB.wine)),
                ),
              ),
              Positioned(
                left: 12, right: 12, bottom: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(p.$1, maxLines: 2, overflow: TextOverflow.ellipsis, style: NB.display(15.5, color: NB.cream, weight: FontWeight.w600, height: 1.2)),
                  // nút "Xem mẫu" trồi lên khi thẻ ở giữa
                  ClipRect(
                    child: Align(
                      alignment: Alignment.topLeft,
                      heightFactor: focus,
                      child: Opacity(
                        opacity: focus,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: NB.berry, borderRadius: BorderRadius.circular(20)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('Xem mẫu', style: NB.sans(11.5, color: NB.cream, weight: FontWeight.w500, height: 1.2)),
                              const SizedBox(width: 4),
                              Transform.rotate(angle: -math.pi / 4, child: const Icon(Icons.arrow_forward_rounded, size: 13, color: NB.cream)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final int index;
  final bool expanded;
  final VoidCallback onTap;
  const _Panel({required this.index, required this.expanded, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = _ProductSection.products[index];
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), color: NB.shell, boxShadow: const [BoxShadow(color: Color(0x22A8834F), blurRadius: 30, offset: Offset(0, 12))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(fit: StackFit.expand, children: [
              NgotMedia.image(p.$2, fit: BoxFit.cover, alignment: Alignment(0, index == 2 || index == 8 ? .85 : .4), filterQuality: FilterQuality.high),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: expanded ? 0 : 1,
                child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x338A6A3B), Color(0xCC8A6A3B)]))),
              ),
              Positioned(left: 14, top: 14, child: Text((index + 1).toString().padLeft(2, '0'), style: NB.mono(11, NB.petal))),
              if (!expanded)
                Positioned(left: 0, right: 0, bottom: 18, top: 50, child: Center(child: RotatedBox(quarterTurns: 3, child: Text(p.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: NB.display(17, color: NB.petal, weight: FontWeight.w600, height: 1))))),
              if (expanded)
                Positioned(left: 10, right: 10, bottom: 10, child: NbGlass(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text(p.$1, maxLines: 2, overflow: TextOverflow.ellipsis, style: NB.display(18, height: 1.2))),
                    Container(width: 36, height: 36, decoration: const BoxDecoration(color: NB.berry, shape: BoxShape.circle), child: const Icon(Icons.north_east, color: NB.cream, size: 17)),
                  ]),
                )),
            ]),
          ),
        ),
      ),
    );
  }
}

class _StoreMapSection extends StatelessWidget {
  final bool mobile;
  const _StoreMapSection({required this.mobile});

  static const location = '54RQ+5J8, An Xuyen, Ca Mau, Vietnam';

  Future<void> openDirections(BuildContext context) async {
    final preview=NgotVisualScope.of(context);if(preview!=null){preview.editText('contact.map');return;}
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1', 'destination': NgotCms.value('contact.map', location),
    });
    try {
      if (await ngotOpenExternal(uri)) return;
    } catch (_) {}
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Không thể mở Google Maps. Vui lòng thử lại.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: NB.heroGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NGỌT – CUSTOM CAKE', style: NB.display(28, color: NB.petal, height: 1.2)),
          const SizedBox(height: 24),
          _info(Icons.location_on_outlined, 'Địa chỉ', 'HG2-05 Vincom, phường An Xuyên, Cà Mau'),
          _info(Icons.phone_outlined, 'Hotline', '0911 398 999 – 0915 160 170'),
          _info(Icons.access_time_outlined, 'Giờ mở cửa', '08:00 – 19:00'),
          _info(Icons.calendar_month_outlined, 'Nhận đặt bánh trong ngày', '08:00 – 17:00'),
          const SizedBox(height: 12),
          NbButton('Chỉ đường đến Ngọt →', kind: NbButtonKind.light, onTap: () => openDirections(context)),
        ],
      ),
    );
    final preview=NgotVisualScope.of(context);
    final map = Container(
      width: double.infinity,
      height: mobile ? 320 : null,
      constraints: const BoxConstraints(minHeight: 420),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: NB.line), boxShadow: const [BoxShadow(color: Color(0x22A8834F), blurRadius: 34, offset: Offset(0, 10))]),
      child: preview==null&&ngotSnapshot?_StaticStoreMap(onTap: () => openDirections(context)):preview!=null?preview.target(Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.location_on_outlined,size:40,color:gold),const Text('Bản đồ — bấm để chỉnh địa điểm'),Padding(padding:const EdgeInsets.all(12),child:Text(preview.content['contact.map']??location,textAlign:TextAlign.center))])),()=>preview.editText('contact.map')):ValueListenableBuilder<Map<String,String>>(valueListenable: NgotCms.changes, builder: (context, values, _) => KeyedSubtree(key: ValueKey(NgotCms.value('contact.map', location)), child: HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (Object element) {
          final iframe = element as web.HTMLIFrameElement;
          iframe.src = 'https://maps.google.com/maps?q=${Uri.encodeComponent(NgotCms.value('contact.map', location))}&z=16&output=embed';
          iframe.style.width = '100%';
          iframe.style.height = '100%';
          iframe.style.border = '0';
          iframe.setAttribute('title', 'Vị trí cửa hàng Ngọt');
          iframe.setAttribute('loading', 'lazy');
          iframe.setAttribute('allowfullscreen', '');
        },
      ))),
    );
    return NbContainer(
      padding: EdgeInsets.only(top: mobile ? 60 : 90, bottom: 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('GHÉ THĂM NGỌT', style: NB.mono(12, NB.berry)),
        const SizedBox(height: 14),
        NgotCmsText("contact.title", 'Hẹn gặp bạn tại Ngọt', style: NB.display(mobile ? 34 : 52, color: NB.wine, height: 1.08)),
        const SizedBox(height: 12),
        NgotCmsText("contact.subtitle", 'Nơi những ý tưởng ngọt ngào trở thành hiện thực.', style: NB.sans(15)),
        const SizedBox(height: 30),
        if (mobile) ...[details, const SizedBox(height: 24), map]
        else IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: 2, child: details), const SizedBox(width: 24), Expanded(flex: 3, child: map),
        ])),
      ]),
    );
  }

  Widget _info(IconData icon, String title, String content) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: NB.pinkLine, size: 22), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(), style: NB.mono(10.5, NB.pinkLine)),
        const SizedBox(height: 4), NgotCmsText.original(content, style: NB.sans(15, color: NB.petal, height: 1.5)),
      ])),
    ]),
  );
}


// Video thương hiệu: tự phát, lặp lại, không âm thanh.
// NGOT_CMS_VIDEO_V1
class _BrandVideo extends StatelessWidget {
  const _BrandVideo();
  @override Widget build(BuildContext context) {
    NgotMedia.start();
    return ValueListenableBuilder<Map<String,String>>(valueListenable:NgotMedia.changes,builder:(context,__,___){
      final scope=NgotVisualScope.of(context);
      const slot='assets/images/about_brand.mp4';
      final source=scope==null?NgotMedia.resolve(slot):scope.media[slot]??slot;
      if(scope!=null)return scope.target(const ColoredBox(color:Color(0xFFE7D8CC),child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.play_circle_outline,size:48),Text('Video thương hiệu — bấm để thay')]))),()=>scope.editMedia(slot));
      return _BrandVideoPlayer(key:ValueKey(source),source:source);
    });
  }
}
class _BrandVideoPlayer extends StatefulWidget {
  final String source;
  const _BrandVideoPlayer({super.key,required this.source});

  @override
  State<_BrandVideoPlayer> createState() => _BrandVideoState();
}

class _BrandVideoState extends State<_BrandVideoPlayer> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.source.startsWith('http') ? VideoPlayerController.networkUrl(Uri.parse(widget.source)) : VideoPlayerController.asset(widget.source);
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      await _controller.setVolume(0);
      if (!mounted) return;
      await _controller.setLooping(true);
      if (!mounted) return;
      setState(() => _ready = true);
      try {
        await _controller.play();
      } catch (_) {
        // Autoplay có thể bị giới hạn bởi trình duyệt.
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _failed) {
      return Stack(fit: StackFit.expand, children: [
        NgotMedia.image('assets/images/about_store.png', fit: BoxFit.fill),
        if (!_failed) const Center(child: CircularProgressIndicator()),
      ]);
    }
    return ColoredBox(
      color: const Color(0xFFF4E8E2),
      child: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: _controller,
        builder: (context, value, child) {
          if (value.hasError) {
            return NgotMedia.image('assets/images/about_store.png', fit: BoxFit.fill);
          }
          // Phủ kín toàn bộ khung, không cắt nội dung video.
          return FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: value.size.width,
              height: value.size.height,
              child: child,
            ),
          );
        },
        child: VideoPlayer(_controller),
      ),
    );
  }
}



// NGOT_STATIC_MAP_V1 — bản đồ tĩnh tông kem (OpenStreetMap) cho bản chia sẻ, vì khung Google Maps
// nhúng bị chặn trong trang artifact. Ghim vàng ở giữa, thẻ địa chỉ, bấm để mở chỉ đường.
class _StaticStoreMap extends StatefulWidget {
  final VoidCallback onTap;
  const _StaticStoreMap({required this.onTap});
  @override
  State<_StaticStoreMap> createState() => _StaticStoreMapState();
}

class _StaticStoreMapState extends State<_StaticStoreMap> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFA8834F);
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(fit: StackFit.expand, children: [
          NgotMedia.image('assets/images/store_map.webp', fit: BoxFit.cover, filterQuality: FilterQuality.high),
          const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: .9, colors: [Color(0x00FFFFFF), Color(0x33F4E8E2)]))),
          Align(
            alignment: const Alignment(0, -0.08),
            child: SizedBox(
              width: 120, height: 120,
              child: Stack(alignment: Alignment.center, children: [
                AnimatedBuilder(
                  animation: pulse,
                  builder: (_, __) => Container(
                    width: 30 + 80 * pulse.value, height: 30 + 80 * pulse.value,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withValues(alpha: .28 * (1 - pulse.value))),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Container(
                    width: 44, height: 44,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: NB.wine, boxShadow: [BoxShadow(color: Color(0x553A2620), blurRadius: 14, offset: Offset(0, 6))]),
                    child: const Icon(Icons.cake_outlined, color: Color(0xFFF4E3C9), size: 22),
                  ),
                ),
                Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: NB.wine)),
              ]),
            ),
          ),
          Positioned(
            left: mobile ? 14 : 22, right: mobile ? 14 : null, bottom: mobile ? 14 : 22,
            child: Container(
              padding: EdgeInsets.fromLTRB(mobile ? 16 : 20, 14, mobile ? 12 : 16, 14),
              decoration: BoxDecoration(
                color: const Color(0xF2FFFDF9),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0x66B8935A), width: .8),
                boxShadow: const [BoxShadow(color: Color(0x223A2620), blurRadius: 24, offset: Offset(0, 10))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text('NGỌT · CUSTOM CAKE', style: NB.mono(10.5, gold)),
                    const SizedBox(height: 4),
                    Text('HG2-05 Vincom, phường An Xuyên, Cà Mau',
                        style: NB.serif(mobile ? 17 : 19, color: NB.wine, weight: FontWeight.w600, style: FontStyle.italic, height: 1.25)),
                  ]),
                ),
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: NB.wine, borderRadius: BorderRadius.circular(30)),
                  child: Text('Chỉ đường ↗', style: NB.sans(13, color: const Color(0xFFF8F1EA), weight: FontWeight.w600, height: 1.1)),
                ),
              ]),
            ),
          ),
          Positioned(
            right: 10, top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xB3FFFDF9), borderRadius: BorderRadius.circular(6)),
              child: Text('© OpenStreetMap', style: NB.sans(10, color: NB.muted, height: 1.2)),
            ),
          ),
        ]),
      ),
    );
  }
}
