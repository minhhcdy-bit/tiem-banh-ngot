// NGOT_CMS_IMAGE_V1
// NGOT_BURGUNDY_V1 — trang chủ theo thiết kế "V3 Burgundy blush".
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:google_fonts/google_fonts.dart';
import 'package:web/web.dart' as web;

import 'about_page.dart';
import 'collection_page.dart';
import 'designer_page.dart';
import 'policy_page.dart';
import 'services/ngot_cms.dart';
import 'services/ngot_media.dart';
import 'services/ngot_press.dart';
import 'services/ngot_link.dart';
import 'services/ngot_policy_blocks.dart';
import 'services/ngot_visual_scope.dart';
import 'widgets/ngot_burgundy.dart';
import 'widgets/ngot_navbar.dart';
import 'widgets/ngot_teabreak_section.dart';
import 'widgets/ngot_party_section.dart';
import 'widgets/ngot_quick_contact.dart';

// ======================================================
// 1. KHỞI TẠO ỨNG DỤNG
// ======================================================

void main() {
  NgotCms.start();
  runApp(const NgotApp());
  // NGOT_SPLASH_V1 — Flutter 3.50 không còn phát 'flutter-first-frame'; tự báo để index.html ẩn màn chờ.
  WidgetsBinding.instance.addPostFrameCallback((_) => web.window.dispatchEvent(web.Event('ngot-ready')));
}

// ======================================================
// 2. BẢNG MÀU THƯƠNG HIỆU (giữ tên cũ để tương thích)
// ======================================================

const ivory = NB.bg;
const pink = NB.shell;
const blush = Color(0xFFE7D8CC);
const gold = NB.rose;
const brown = NB.ink;
const cream = Color(0xFFF4E8E2);
const green = Color(0xFF285B4C);
const darkGold = NB.berry;

// ======================================================
// 3. CẤU HÌNH ỨNG DỤNG
// ======================================================

class NgotApp extends StatelessWidget {
  const NgotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tiệm bánh Ngọt - Thương hiệu bánh kem thiết kế theo yêu cầu tại Cà Mau',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: NB.berry, surface: NB.bg),
        scaffoldBackgroundColor: ivory,
        fontFamily: GoogleFonts.beVietnamPro().fontFamily,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 14, color: brown),
          bodyLarge: TextStyle(fontSize: 16, color: brown),
        ),
        // NGOT_POLISH_V1 — thành phần Material theo bộ Burgundy (nút bo tròn, chip, ô nhập).
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
          backgroundColor: NB.berry, foregroundColor: NB.petal, shape: const StadiumBorder(),
          minimumSize: const Size(0, 50), padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: GoogleFonts.beVietnamPro(fontSize: 14.5, fontWeight: FontWeight.w500),
        )),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
          foregroundColor: NB.wine, side: const BorderSide(color: NB.berry), shape: const StadiumBorder(),
          minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: GoogleFonts.beVietnamPro(fontSize: 14, fontWeight: FontWeight.w500),
        )),
        textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
          foregroundColor: NB.berry, shape: const StadiumBorder(),
          textStyle: GoogleFonts.beVietnamPro(fontSize: 14, fontWeight: FontWeight.w500),
        )),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white, selectedColor: NB.wine, checkmarkColor: NB.petal,
          side: const BorderSide(color: Color(0xFFE7D8CC)), shape: const StadiumBorder(),
          labelStyle: GoogleFonts.beVietnamPro(fontSize: 13.5, color: NB.ink),
          secondaryLabelStyle: GoogleFonts.beVietnamPro(fontSize: 13.5, color: NB.petal),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          labelStyle: GoogleFonts.beVietnamPro(color: NB.muted), hintStyle: GoogleFonts.beVietnamPro(color: NB.muted),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE7D8CC))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE7D8CC))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: NB.berry, width: 1.5)),
        ),
        iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: NB.wine)),
        dividerTheme: const DividerThemeData(color: Color(0xFFE7D8CC)),
        snackBarTheme: const SnackBarThemeData(backgroundColor: NB.wine, behavior: SnackBarBehavior.floating),
        dialogTheme: DialogThemeData(backgroundColor: const Color(0xFFFFFDFA), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
      ),
      home: const Scaffold(body: Home()),
    );
  }
}

// ======================================================
// 4. DỮ LIỆU TRANG CHỦ
// ======================================================

class _Shot {
  final String img, name, cat;
  const _Shot(this.img, this.name, [this.cat = '']);
}

const _heroShots = [
  // NGOT_HERO_SHOTS_V2 — 3 ảnh khách chọn (2026-12-08)
  _Shot('assets/images/hero_swan.webp', 'Bánh thiên nga hồng'),
  _Shot('assets/images/hero_wedding.webp', 'Bánh cưới hoa lan'),
  _Shot('assets/images/hero_rose.webp', 'Bánh hoa hồng tạo hình'),
];

const _galleryShots = [ // NGOT_GALLERY_SHOTS_V2
  _Shot('assets/images/moment_01.webp', 'Bánh tiệm bánh tí hon', 'Sinh nhật'),
  _Shot('assets/images/moment_02.webp', 'Bánh tiệm kẹo ngọt', 'Bánh bé gái'),
  _Shot('assets/images/moment_03.webp', 'Bánh tiệm kem dâu', 'Sinh nhật'),
  _Shot('assets/images/moment_04.webp', 'Bánh hoa kem bơ', 'Thiết kế'),
  _Shot('assets/images/moment_05.webp', 'Bánh vòng quanh thế giới', 'Thôi nôi'),
  _Shot('assets/images/moment_06.webp', 'Bánh vòng quay ngựa gỗ', 'Bánh bé gái'),
  _Shot('assets/images/moment_07.webp', 'Bánh xe đua sinh nhật', 'Bánh bé trai'),
  _Shot('assets/images/moment_08.webp', 'Bánh trứng tiên hoa', 'Bánh bé gái'),
];

const _ticker = ['Mỗi chiếc bánh, một câu chuyện', 'Bánh tươi làm trong ngày', 'Nguyên liệu chọn lọc', 'Nặn tay từng chi tiết', 'Thiết kế theo yêu cầu', 'Hotline 0911 398 999'];

const _steps = [
  ('01', 'Chọn mẫu hoặc gửi ý tưởng', 'Xem bộ sưu tập hoặc cùng Ngọt thiết kế riêng cho câu chuyện của bạn.', 'Nhận đặt đến 17:00'),
  ('02', 'Xác nhận & đặt cọc', 'Khách đặt lần đầu thanh toán trước tối thiểu 50% qua tài khoản Vietcombank chính thức.', 'Cọc ≥ 50%'),
  ('03', 'Nhận bánh tận tay', 'Freeship nội ô Cà Mau từ 300.000đ, tối đa 5 km. Bảo quản 2–8°C, ngon nhất trong 02 ngày.', 'Freeship ≤ 5 km'),
];



// ======================================================
// 5. TRANG CHỦ
// ======================================================

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ScrollController scroll = ScrollController();
  final GlobalKey about = GlobalKey();
  final GlobalKey collection = GlobalKey();
  final GlobalKey contact = GlobalKey();
  bool _navigating = false;
  bool _loaded = false;

  /// 0 trang chủ · 1 về NGỌT · 2 bộ sưu tập · 3 liên hệ · 4 chính sách · 5 thiết kế bánh
  Future<void> navigateMenu(int index) async {
    final preview = NgotVisualScope.of(context);
    if (preview != null) { preview.navigate(index == 4 ? 1 : index == 5 ? 2 : index); return; }
    if (_navigating) return;
    _navigating = true;
    try {
      var next = index;
      while (mounted) {
        if (next == 0) { go(null); return; }
        if (next < 1 || next > 5) return;
        final target = await Navigator.of(context).push<String>(MaterialPageRoute<String>(
          builder: (_) => switch (next) { 2 => const CollectionPage(), 4 => const PolicyPage(), 5 => const DesignerPage(), _ => AboutPage(initialContact: next == 3) }, // NGOT_POLICY_PAGE_V1
        ));
        if (!mounted || target == null) return;
        next = switch (target) { 'home' => 0, 'about' => 1, 'collection' => 2, 'contact' => 3, 'policy' => 4, _ => -1 };
      }
    } finally {
      _navigating = false;
    }
  }

  void go(GlobalKey? key) {
    if (!scroll.hasClients) return;
    if (key == null) {
      scroll.animateTo(0, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      return;
    }
    final c = key.currentContext;
    if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 700), curve: Curves.easeInOut, alignment: 0.02);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      for (final s in _heroShots) { precacheImage(AssetImage(s.img), context); }
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NB.bg,
      floatingActionButton: NbScrollTopButton(controller: scroll), // NGOT_SCROLL_TOP_V1
      bottomNavigationBar: NbQuickContactBar.forWidth(context), // NGOT_QUICK_CONTACT_V1
      body: SingleChildScrollView(
        controller: scroll,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _HeroSection(onNavigate: navigateMenu),
          const _Ticker(),
          Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              KeyedSubtree(key: about, child: _BentoSection(onPolicy: () => navigateMenu(4))),
              KeyedSubtree(key: collection, child: _GallerySection(onOpen: () => navigateMenu(2))),
              const NgotPartySection(), // NGOT_PARTY_SECTION_V1
              const NgotTeabreakSection(), // NGOT_TEABREAK_SECTION_V1
              const _StepsSection(),
              KeyedSubtree(key: contact, child: const _ContactSection()),
            ]),
          ]),
          NbFooter(onNavigate: (i) => i == 3 ? go(contact) : navigateMenu(i)),
        ]),
      ),
    );
  }
}

// ======================================================
// 6. HERO BURGUNDY + CỤM ẢNH VÒM
// ======================================================

class _HeroSection extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const _HeroSection({required this.onNavigate});
  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection> with TickerProviderStateMixin {
  static const slide = Duration(milliseconds: 4200);
  int show = 0, prev = 0;
  Timer? timer;
  late final AnimationController ring = AnimationController(vsync: this, duration: slide);
  late final AnimationController orbit = AnimationController(vsync: this, duration: const Duration(seconds: 32));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) return;
      ring.forward(from: 0);
      orbit.repeat();
      timer = Timer.periodic(slide, (_) => _go(show + 1, auto: true));
    });
  }

  void _go(int k, {bool auto = false}) {
    final n = _heroShots.length;
    final next = ((k % n) + n) % n;
    if (next == show) return;
    setState(() { prev = show; show = next; });
    if (!MediaQuery.of(context).disableAnimations) {
      ring.forward(from: 0);
      if (!auto) { timer?.cancel(); timer = Timer.periodic(slide, (_) => _go(show + 1, auto: true)); }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    ring.dispose();
    orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1100;
    final mobile = w < 760;
    final text = _HeroText(mobile: mobile, medium: !wide && !mobile, onNavigate: widget.onNavigate);
    final archSide = mobile ? w - 2 * NB.pad(w) : (wide ? 640.0 : math.min(w - 2 * NB.pad(w), 640.0));
    // NGOT_HERO_INFO_V1 — thẻ thông tin ngay dưới cụm ảnh vòm.
    final arch = Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        width: archSide,
        // NGOT_HERO_BALANCE_V1 — điện thoại: bỏ phần trống dưới vòm để ảnh cân giữa nút và thẻ thông tin.
        height: archSide * (mobile ? 618 : 680) / 700,
        child: FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          child: _HeroArch(show: show, prev: prev, ring: ring, orbit: orbit, onPick: _go),
        ),
      ),
      // NGOT_HERO_INFO_V2 — máy tính: thẻ thông tin nằm ở cột chữ (chỗ ô số liệu cũ); điện thoại: dưới ảnh, cách chữ bên dưới.
      if (mobile) ...[
        const SizedBox(height: 22),
        SizedBox(width: math.min(archSide, 560), child: const _HeroInfo(mobile: true)),
        const SizedBox(height: 26),
      ],
    ]);
    return NbHeroBackground(
      child: Column(children: [
        NgotNavbar(activeIndex: 0, transparent: true, onNavigate: widget.onNavigate),
        NbContainer(
          padding: EdgeInsets.only(top: mobile ? 12 : 8),
          child: wide
              ? ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 700),
                  child: Row(children: [Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 40), child: text)), const SizedBox(width: 30), arch]),
                )
              : mobile
                  // NGOT_POLISH_V1 — điện thoại: ảnh bánh ngay sau tiêu đề, trong màn hình đầu.
                  ? _HeroText(mobile: true, medium: false, onNavigate: widget.onNavigate, media: Center(child: arch))
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 40), Center(child: arch), const SizedBox(height: 20)]),
        ),
        NbContainer(
          padding: EdgeInsets.only(bottom: mobile ? 22 : 34),
          // NGOT_HERO_MOBILE_V2 — điện thoại: chỉ giữ chấm vị trí, bỏ thẻ DỊP có mũi tên.
          child: mobile ? _HeroDots(show: show, onPick: _go) : _HeroControls(show: show, onPick: _go),
        ),
      ]),
    );
  }
}

class _HeroText extends StatelessWidget {
  final bool mobile, medium;
  final ValueChanged<int> onNavigate;
  final Widget? media;
  const _HeroText({required this.mobile, required this.medium, required this.onNavigate, this.media});
  @override
  Widget build(BuildContext context) {
    final fs = mobile ? 40.0 : medium ? 72.0 : 88.0;
    final title = NB.display(fs, color: NB.petal, spacing: mobile ? -1 : -2);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 44, height: 1, color: NB.pinkLine),
        const SizedBox(width: 14),
        Flexible(child: NgotCmsText('hero.eyebrow', 'BÁNH KEM THIẾT KẾ · CÀ MAU · TỪ 2019', style: NB.mono(12, NB.pinkLine))),
      ]),
      const SizedBox(height: 24),
      // NGOT_HERO_COPY_V2 — mỗi dòng luôn nằm trọn một hàng, tự thu nhỏ khi hẹp.
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Mỗi chiếc bánh,', maxLines: 1, style: title)),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: NbGradientText('một câu chuyện ngọt ngào.', style: title.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, letterSpacing: -1), gradient: NB.lightGradient)),
      // NGOT_HERO_MOBILE_V2 — điện thoại: mô tả + nút đặt bánh nằm ngay dưới tiêu đề, ảnh xuống sau.
      SizedBox(height: media != null ? 14 : 28),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: NgotCmsText('hero.subtitle',
            'Ngọt lắng nghe câu chuyện của khách, rồi kể lại bằng kem, hoa và màu sắc. Mỗi chiếc bánh được nặn, vẽ và hoàn thiện thủ công.',
            style: NB.sans(mobile ? 15 : 17, color: NB.pinkText, weight: FontWeight.w400, height: mobile ? 1.6 : 1.75)),
      ),
      SizedBox(height: mobile ? 20 : 34),
      if (mobile)
        Row(children: [
          Expanded(flex: 3, child: NbButton('Đặt bánh ngay →', field: 'hero.cta', kind: NbButtonKind.light, height: 50, hPad: 12, onTap: () => onNavigate(5))),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: NbButton('Bộ sưu tập', kind: NbButtonKind.lightOutline, height: 50, hPad: 12, onTap: () => onNavigate(2))),
        ])
      else
        Wrap(spacing: 12, runSpacing: 12, children: [
          NbButton('Đặt bánh ngay →', field: 'hero.cta', kind: NbButtonKind.light, onTap: () => onNavigate(5)),
          NbButton('Khám phá bộ sưu tập', kind: NbButtonKind.lightOutline, onTap: () => onNavigate(2)),
        ]),
      if (media != null) ...[const SizedBox(height: 22), media!],
      if (!mobile) ...[
        const SizedBox(height: 40),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: const _HeroInfo(mobile: false)),
      ],
    ]);
  }
}

/// Thẻ thông tin dưới ảnh: địa chỉ, giờ mở, hotline và trạng thái mở cửa (giờ Việt Nam).
class _HeroInfo extends StatefulWidget {
  final bool mobile;
  const _HeroInfo({required this.mobile});
  @override
  State<_HeroInfo> createState() => _HeroInfoState();
}

class _HeroInfoState extends State<_HeroInfo> {
  Timer? tick;
  @override
  void initState() {
    super.initState();
    tick = Timer.periodic(const Duration(minutes: 1), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() { tick?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
    final m = vn.hour * 60 + vn.minute;
    final open = m >= 8 * 60 && m < 19 * 60;
    final status = !open
        ? 'Ngoài giờ làm việc · mở lại lúc 08:00'
        : 'Đang mở cửa · đón khách đến 19:00';
    final fs = widget.mobile ? 14.0 : 15.0;
    final strong = NB.sans(fs, color: NB.petal, weight: FontWeight.w700);
    final soft = NB.sans(fs, color: NB.pinkText);
    Widget pair(String a, String b) => Text.rich(TextSpan(children: [TextSpan(text: a, style: strong), TextSpan(text: ' $b', style: soft)]));
    return Container(
      padding: EdgeInsets.symmetric(horizontal: widget.mobile ? 18 : 26, vertical: widget.mobile ? 14 : 18),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: const Color(0x8CFFFFFF), border: Border.all(color: const Color(0x40B79A7E))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 28, runSpacing: 6, children: [pair('HG2-05', 'Vincom Cà Mau'), pair('08:00 – 19:00', 'mỗi ngày')]),
        const SizedBox(height: 10),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: open ? const Color(0xFF6F9A6A) : const Color(0xFFB08454))),
          const SizedBox(width: 10),
          Flexible(child: Text(status, style: soft)),
        ]),
      ]),
    );
  }
}

/// Cụm ảnh vòm 700×680 (được FittedBox co giãn theo màn hình).
class _HeroArch extends StatelessWidget {
  final int show, prev;
  final AnimationController ring, orbit;
  final ValueChanged<int> onPick;
  const _HeroArch({required this.show, required this.prev, required this.ring, required this.orbit, required this.onPick});

  static const _curve = Cubic(.45, 0, .15, 1);

  @override
  Widget build(BuildContext context) {
    final n = _heroShots.length;
    int pos(int k) => ((k - show + 1 + n) % n) - 1;
    final order = List.generate(n, (k) => k)..sort((a, b) => (pos(a).abs() == 0 ? 1 : 0).compareTo(pos(b).abs() == 0 ? 1 : 0));
    return SizedBox(
      width: 700,
      height: 680,
      child: Stack(clipBehavior: Clip.none, children: [
        // Quỹ đạo nét đứt xoay chậm.
        Positioned(
          left: 50, top: 20, width: 560, height: 560,
          child: IgnorePointer(child: RotationTransition(turns: orbit, child: const CustomPaint(painter: _OrbitPainter()))),
        ),
        // Các ảnh vòm hai bên.
        for (final k in order) _sideItem(k, pos(k)),
        // Khung kính mờ.
        Positioned(
          left: 147, top: -18, width: 424, height: 606,
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(212), bottom: Radius.circular(52)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(212), bottom: Radius.circular(52)),
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x38FFFFFF), Color(0x0DFFFFFF), Color(0x24FFFFFF)], stops: [0, .45, 1]),
                    border: Border.all(color: const Color(0x59FFFFFF)),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Ảnh chính với hiệu ứng mở từ dưới lên.
        Positioned(
          left: 165, top: 0, width: 388, height: 570,
          child: IgnorePointer(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(194), bottom: Radius.circular(34)),
                boxShadow: [BoxShadow(color: Color(0x558A6A3B), blurRadius: 80, offset: Offset(0, 34)), BoxShadow(color: Color(0x77E7D8CC), blurRadius: 90)],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(194), bottom: Radius.circular(34)),
                child: Stack(fit: StackFit.expand, children: [
                  const ColoredBox(color: NB.shell),
                  NgotMedia.image(_heroShots[prev].img, fit: BoxFit.cover, gaplessPlayback: true),
                  TweenAnimationBuilder<double>(
                    key: ValueKey('reveal$show'),
                    tween: Tween(begin: show == prev ? 1 : 0, end: 1),
                    duration: const Duration(milliseconds: 1200),
                    curve: const Cubic(.77, 0, .18, 1),
                    builder: (_, t, child) => ClipRect(clipper: _RevealClipper(t), child: child),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey('zoom$show'),
                      tween: Tween(begin: show == prev ? 1 : 1.18, end: 1),
                      duration: const Duration(milliseconds: 2400),
                      curve: const Cubic(.16, 1, .3, 1),
                      builder: (_, z, child) => Transform.scale(scale: z, child: child),
                      child: NgotMedia.image(_heroShots[show].img, fit: BoxFit.cover, gaplessPlayback: true),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x47FFFFFF), Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0x2EFFFFFF)], stops: [0, .32, .7, 1]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        // Viền tiến trình.
        Positioned(
          left: 153, top: -12, width: 412, height: 594,
          child: IgnorePointer(child: AnimatedBuilder(animation: ring, builder: (_, __) => CustomPaint(painter: _RingPainter(ring.value)))),
        ),
      ]),
    );
  }

  Widget _sideItem(int k, int d) {
    final a = d.abs();
    final (dx, dy, s) = switch (d) { 0 => (165.0, 0.0, 1.14), 1 => (485.0, 120.0, .62), -1 => (-20.0, 160.0, .58), _ => (190.0, 20.0, .4) };
    final center = a == 0;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 1200),
      curve: _curve,
      left: dx, top: dy, width: 340 * s, height: 500 * s,
      child: IgnorePointer(
        ignoring: a > 1,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 1000),
          opacity: a > 1 ? 0 : (center ? 1 : .85),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => onPick(k),
              child: Semantics(
                button: true,
                label: _heroShots[k].name,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: center ? 0 : 3.5),
                  duration: const Duration(milliseconds: 1200),
                  builder: (_, b, child) => ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: b, sigmaY: b, tileMode: TileMode.decal), child: child),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(170 * s), bottom: Radius.circular(30 * s)),
                      boxShadow: const [BoxShadow(color: Color(0x338A6A3B), blurRadius: 40, offset: Offset(0, 20))],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(170 * s), bottom: Radius.circular(30 * s)),
                      child: Stack(fit: StackFit.expand, children: [
                        const ColoredBox(color: NB.shell),
                        NgotMedia.image(_heroShots[k].img, fit: BoxFit.cover),
                        if (!center) const ColoredBox(color: Color(0x14FFFDFA)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RevealClipper extends CustomClipper<Rect> {
  final double t;
  _RevealClipper(this.t);
  @override
  Rect getClip(Size s) => Rect.fromLTRB(0, s.height * (1 - t), s.width, s.height);
  @override
  bool shouldReclip(_RevealClipper old) => old.t != t;
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final p = Paint()..color = const Color(0x59FFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1;
    const dashes = 140;
    for (int i = 0; i < dashes; i++) {
      final a0 = i * 2 * math.pi / dashes;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a0, math.pi / dashes, false, p);
    }
    final dot = Offset(c.dx, c.dy - r);
    canvas.drawCircle(dot, 9, Paint()..color = const Color(0x66FFCFC2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(dot, 5, Paint()..color = NB.glow);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(206, 582)
      ..lineTo(52, 582)
      ..arcToPoint(const Offset(12, 542), radius: const Radius.circular(40))
      ..lineTo(12, 206)
      ..arcToPoint(const Offset(400, 206), radius: const Radius.circular(194))
      ..lineTo(400, 542)
      ..arcToPoint(const Offset(360, 582), radius: const Radius.circular(40))
      ..close();
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x2EFFFFFF));
    if (progress <= 0) return;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round..color = NB.glow;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress.clamp(0.0, 1.0)), paint);
    }
  }
  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _HeroDots extends StatelessWidget {
  final int show;
  final ValueChanged<int> onPick;
  const _HeroDots({required this.show, required this.onPick});
  @override
  Widget build(BuildContext context) => Column(children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(_heroShots[show].name, key: ValueKey(show), style: NB.display(22, color: NB.petal, weight: FontWeight.w600, height: 1.2)),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int k = 0; k < _heroShots.length; k++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(k),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: k == show ? 26 : 7, height: 7,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: k == show ? NB.berry : const Color(0x558A6A3B)),
                ),
              ),
            ),
        ]),
      ]);
}

class _HeroControls extends StatelessWidget {
  final int show;
  final ValueChanged<int> onPick;
  const _HeroControls({required this.show, required this.onPick});
  @override
  Widget build(BuildContext context) {
    final n = _heroShots.length;
    Widget circle(String t, bool filled, VoidCallback onTap, String label) => Semantics(
          button: true,
          label: label,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                width: 52, height: 52, alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: filled ? NB.berry : const Color(0x8CFFFFFF), border: filled ? null : Border.all(color: const Color(0x668A6A3B))),
                child: Text(t, style: TextStyle(fontSize: 20, color: filled ? NB.cream : NB.petal)),
              ),
            ),
          ),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: const Color(0x66FFFFFF), border: Border.all(color: NB.line)),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20, runSpacing: 14,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 260),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('DỊP · N° ${(show + 1).toString().padLeft(2, '0')} / ${n.toString().padLeft(2, '0')}', style: NB.mono(11, NB.pinkLine)),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(_heroShots[show].name, key: ValueKey(show), style: NB.display(32, color: NB.petal, weight: FontWeight.w600, height: 1.1)),
                  ),
                ]),
              ),
              Row(mainAxisSize: MainAxisSize.min, children: [
                circle('←', false, () => onPick(show - 1), 'Dịp trước'),
                const SizedBox(width: 14),
                for (int k = 0; k < n; k++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.5),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => onPick(k),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: k == show ? 26 : 6, height: 6,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: k == show ? NB.berry : const Color(0x558A6A3B)),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(width: 14),
                circle('→', true, () => onPick(show + 1), 'Dịp tiếp theo'),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 28, height: 1, color: const Color(0x99A8834F)),
                const SizedBox(width: 14),
                Text('Lưu giữ khoảnh khắc bằng vị ngọt',
                    style: NB.serif(22, color: const Color(0xFF8A6D3B), weight: FontWeight.w500, style: FontStyle.italic, height: 1.2)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// 7. DẢI CHẠY CHỮ
// ======================================================

class _Ticker extends StatefulWidget {
  const _Ticker();
  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 45));
  final key = GlobalKey();
  double copyWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      setState(() => copyWidth = box?.size.width ?? 0);
      if (!MediaQuery.of(context).disableAnimations) c.repeat();
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget copy({Key? key}) => Row(key: key, mainAxisSize: MainAxisSize.min, children: [
        for (final t in [..._ticker, ..._ticker]) ...[
          Text(t.toUpperCase(), style: NB.mono(12, NB.pinkLine)),
          const SizedBox(width: 56),
          Text('◆', style: NB.mono(12, NB.pinkLine)),
          const SizedBox(width: 56),
        ],
      ]);

  @override
  Widget build(BuildContext context) => Container(
        color: NB.wineBar,
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: ClipRect(
          child: SizedBox(
            height: 18,
            child: AnimatedBuilder(
              animation: c,
              builder: (_, child) => OverflowBox(
                alignment: Alignment.centerLeft,
                maxWidth: double.infinity,
                child: Transform.translate(offset: Offset(-c.value * copyWidth, 0), child: child),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [copy(key: key), copy(), copy()]),
            ),
          ),
        ),
      );
}

// ======================================================
// 8. BENTO THÔNG SỐ — VỀ NGỌT
// ======================================================

// NGOT_ABOUT_LAYOUT_V3 — bố cục mới: video đóng khung bên phải, bên trái là bảng cam kết
// dạng "sổ tay" (số lớn + chú thích, ngăn bằng đường mảnh) thay cho 4 ô kính to.
class _BentoSection extends StatelessWidget {
  final VoidCallback? onPolicy;
  const _BentoSection({this.onPolicy});

  // NGOT_HOME_PRESS_LEDGER_V2 — mục báo chí: số thứ tự nghiêng, tên báo + năm, tiêu đề Cormorant nghiêng, mũi tên.
  static const _pressYear = {'Thanh Niên': '2021', 'VietnamNet': '2022', 'Dân Việt': '2021', 'Báo Cà Mau': '2021'};
  static const _pressTitle = {'Báo Cà Mau': 'Nghệ thuật “điêu khắc” bánh kem'};
  static const _gold = Color(0xFFA8834F);

  Widget _ledger(BuildContext context, bool mobile) {
    const hair = Color(0x40B79A7E);
    return ValueListenableBuilder<Map<String, String>>(
      valueListenable: NgotCms.changes,
      builder: (context, values, _) {
        final rows = ngotPressOrdered(ngotPressRows(values[ngotPressKey]))
            .where((r) => r['visible'] == true && ngotPressUrl(r['url'].toString()))
            .take(4)
            .toList();
        Widget row(int i) {
          final r = rows[i];
          final src = r['source'].toString();
          final year = _pressYear[src];
          return _PressLedgerRow(
            onTap: () => ngotOpenExternal(Uri.parse(r['url'].toString())),
            builder: (hover) => Container(
              padding: EdgeInsets.symmetric(vertical: mobile ? 20 : 26),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: hair))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: mobile ? 40 : 74,
                  child: Text((i + 1).toString().padLeft(2, '0'),
                      style: NB.serif(mobile ? 18 : 20, color: _gold, weight: FontWeight.w500, style: FontStyle.italic, height: 1.2)),
                ),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(src.toUpperCase(), style: NB.mono(mobile ? 11 : 12, const Color(0xFF8A6D3B)))),
                      if (year != null) Text(year, style: NB.sans(mobile ? 12.5 : 14, color: NB.body, height: 1.2)),
                    ]),
                    SizedBox(height: mobile ? 6 : 8),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: NB.serif(mobile ? 22 : 28, color: hover ? NB.berry : NB.ink, weight: FontWeight.w500, style: FontStyle.italic, height: 1.35),
                          child: Text(_pressTitle[src] ?? r['title'].toString()),
                        ),
                      ),
                      SizedBox(width: mobile ? 12 : 24),
                      AnimatedSlide(
                        offset: Offset(hover ? .35 : 0, 0),
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('→', style: NB.serif(mobile ? 20 : 24, color: hover ? NB.berry : _gold, height: 1)),
                        ),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
          );
        }

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (int i = 0; i < rows.length; i++) row(i),
          Container(height: 1, color: hair),
        ]);
      },
    );
  }

  Widget _intro(bool mobile) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Text('Từ một góc nhỏ ở Cà Mau, những chiếc bánh của Ngọt đã được báo chí ghé thăm và kể lại.',
            style: NB.sans(mobile ? 14.5 : 16, color: NB.body, height: 1.8, weight: FontWeight.w300)),
      );

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;
    final mobile = w < 600;
    const title = NbSectionTitle(eyebrow: '01 — Về Ngọt', title: 'Những câu chuyện', accent: 'được kể lại');
    return NbContainer(
      padding: EdgeInsets.only(top: w < 760 ? 70 : 110, bottom: w < 760 ? 30 : 50),
      child: wide
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                      title,
                      const SizedBox(height: 22),
                      Align(alignment: Alignment.centerLeft, child: _intro(false)),
                      const SizedBox(height: 44),
                      _ledger(context, false),
                    ]),
                  ),
                  SizedBox(width: w >= 1240 ? 90 : 56),
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: SizedBox(width: w >= 1240 ? 440 : 380, child: const _PressPolaroid(wide: true)),
                  ),
                ]),
              ),
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              title,
              const SizedBox(height: 18),
              _intro(mobile),
              SizedBox(height: mobile ? 34 : 44),
              Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: mobile ? 340 : 420), child: const _PressPolaroid(wide: false))),
              SizedBox(height: mobile ? 36 : 48),
              _ledger(context, mobile),
            ]),
    );
  }
}

// NGOT_PRESS_POLAROID_V1 — ảnh bánh kiểu polaroid nghiêng nhẹ, có băng dán, trích tựa bài Báo Cà Mau.
class _PressPolaroid extends StatelessWidget {
  final bool wide;
  const _PressPolaroid({required this.wide});
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return Transform.rotate(
      angle: -0.022,
      filterQuality: FilterQuality.high, // NGOT_PRESS_POLAROID_V2 — khử răng cưa mép ảnh khi nghiêng
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          padding: EdgeInsets.fromLTRB(mobile ? 14 : 22, mobile ? 14 : 22, mobile ? 14 : 22, mobile ? 20 : 28),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            border: Border.all(color: const Color(0x2EB79A7E)),
            borderRadius: BorderRadius.circular(3),
            boxShadow: const [BoxShadow(color: Color(0x248A6A3B), blurRadius: 34, offset: Offset(0, 18))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            AspectRatio(
              aspectRatio: 1.16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: NgotMedia.image('assets/images/press_feature_cake.webp', fit: BoxFit.cover, filterQuality: FilterQuality.high),
              ),
            ),
            SizedBox(height: mobile ? 16 : 22),
            Text('BÁO CÀ MAU', style: NB.mono(mobile ? 11 : 12, const Color(0xFF8A6D3B))),
            const SizedBox(height: 8),
            Text('Nghệ thuật “điêu khắc” bánh kem',
                style: NB.serif(mobile ? 24 : 30, color: NB.ink, weight: FontWeight.w500, style: FontStyle.italic, height: 1.25)),
            const SizedBox(height: 10),
            Text(wide ? 'Một chiếc bánh phù điêu hoa của Ngọt. Bấm vào từng dòng bên trái để đọc bài gốc.' : 'Một chiếc bánh phù điêu hoa của Ngọt. Bấm vào từng bài báo bên dưới để đọc bài gốc.',
                style: NB.sans(mobile ? 12.5 : 13.5, color: NB.body, height: 1.65)),
          ]),
        ),
        Positioned(
          top: mobile ? -10 : -13,
          left: 0, right: 0,
          child: Center(
            child: Transform.rotate(
              angle: 0.02,
              filterQuality: FilterQuality.high,
              child: Container(width: mobile ? 110 : 150, height: mobile ? 22 : 28, color: const Color(0xCCEBDCCB)),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PressLedgerRow extends StatefulWidget {
  final VoidCallback onTap;
  final Widget Function(bool hover) builder;
  const _PressLedgerRow({required this.onTap, required this.builder});
  @override
  State<_PressLedgerRow> createState() => _PressLedgerRowState();
}

class _PressLedgerRowState extends State<_PressLedgerRow> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: widget.onTap, child: widget.builder(hover)),
      );
}

class _ZoomTile extends StatefulWidget {
  final Widget image, overlay;
  final Gradient shade;
  static const double minHeight = 200;
  const _ZoomTile({required this.image, required this.overlay, required this.shade});
  @override
  State<_ZoomTile> createState() => _ZoomTileState();
}

class _ZoomTileState extends State<_ZoomTile> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: Container(
          constraints: BoxConstraints(minHeight: _ZoomTile.minHeight),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), border: Border.all(color: NB.line)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Stack(fit: StackFit.passthrough, children: [
              Positioned.fill(child: AnimatedScale(scale: hover ? 1.07 : 1, duration: const Duration(milliseconds: 900), curve: Curves.easeOut, child: widget.image)),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: widget.shade))),
              SizedBox(height: _ZoomTile.minHeight),
              widget.overlay,
            ]),
          ),
        ),
      );
}

// ======================================================
// 9. BỘ SƯU TẬP — DẢI ẢNH VÒM CHUYỂN ĐỘNG
// ======================================================

class _GallerySection extends StatefulWidget {
  final VoidCallback onOpen;
  const _GallerySection({required this.onOpen});
  @override
  State<_GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<_GallerySection> with SingleTickerProviderStateMixin {
  static const pitch = 272.0; // 250 + 22
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 36));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.of(context).disableAnimations) c.repeat();
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final mobile = w < 760;
    final scale = mobile ? .62 : 1.0;
    final titleSize = mobile ? 40.0 : w < 1100 ? 54.0 : 68.0;
    final loop = pitch * _galleryShots.length;
    return Container(
      margin: EdgeInsets.only(top: mobile ? 60 : 100),
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NbContainer(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16, runSpacing: 16,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('BỘ SƯU TẬP', style: NB.mono(12, NB.berry)),
                const SizedBox(height: 16),
                // NGOT_GALLERY_TITLE_FIT_V1 — điện thoại hẹp: chữ và logo nhỏ lại, tự co nếu vẫn thiếu chỗ.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
                    NgotCmsText('home.collection.title', 'Khoảnh khắc từ', style: NB.display((w < 480 ? 32 : titleSize) * .8, color: NB.wine)),
                    const SizedBox(width: 10),
                    NbLogo(height: (w < 480 ? 32 : titleSize) * 1.9, white: false),
                  ]),
                ),
              ]),
              NbButton('Xem tất cả mẫu →', onTap: widget.onOpen),
            ],
          ),
        ),
        SizedBox(
          height: (mobile ? 420 : 620),
          child: LayoutBuilder(builder: (context, box) {
            final width = box.maxWidth;
            final count = ((width / scale) / pitch).ceil() + _galleryShots.length + 2;
            return Stack(clipBehavior: Clip.hardEdge, children: [
              Center(child: IgnorePointer(child: Opacity(opacity: .12, child: NbLogo(height: mobile ? 300 : 560, white: false)))),
              AnimatedBuilder(
                animation: c,
                builder: (_, __) {
                  final off = c.value * loop;
                  final cards = <(double, Widget)>[];
                  for (int i = 0; i < count; i++) {
                    final shot = _galleryShots[i % _galleryShots.length];
                    final cx = (i * pitch + 125 - off) * scale;
                    final dx = cx - width / 2;
                    final dist = math.min(1.0, dx.abs() / (500 * scale));
                    final sc = 1.55 - dist * .85;
                    final push = dx.sign * 95 * scale * math.min(1.0, dx.abs() / (180 * scale)) * (1 - dist);
                    if (cx < -300 || cx > width + 300) continue;
                    cards.add((sc, Positioned(
                      left: cx - 125 * scale + push,
                      top: box.maxHeight / 2 - 170 * scale,
                      width: 250 * scale,
                      height: 340 * scale,
                      child: Transform.scale(
                        scale: sc,
                        child: Opacity(
                          opacity: (1 - dist * .5).clamp(0.0, 1.0),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: widget.onOpen,
                              child: Tooltip(
                                message: '${shot.name} · ${shot.cat}',
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(999), bottom: Radius.circular(28 * scale)),
                                    border: Border.all(color: const Color(0x33FFFFFF)),
                                    boxShadow: const [BoxShadow(color: Color(0x228A6A3B), blurRadius: 24, offset: Offset(0, 12))],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(125 * scale), bottom: Radius.circular(28 * scale)),
                                    child: NgotMedia.image(shot.img, fit: BoxFit.cover),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )));
                  }
                  cards.sort((a, b) => a.$1.compareTo(b.$1));
                  return Stack(clipBehavior: Clip.none, children: [for (final c in cards) c.$2]);
                },
              ),
            ]);
          }),
        ),
      ]),
    );
  }
}

// ======================================================
// 10. QUY TRÌNH ĐẶT BÁNH
// ======================================================

class _StepsSection extends StatelessWidget {
  const _StepsSection();
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 900 ? 3 : 1;
    Widget step((String, String, String, String) s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 60, height: 60, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: NB.bg, border: Border.all(color: NB.berry), boxShadow: const [BoxShadow(color: Color(0x40B79A7E), blurRadius: 30)]),
            child: Text(s.$1, style: NB.mono(14, NB.wine)),
          ),
          const SizedBox(height: 22),
          NbGlass(
            padding: const EdgeInsets.all(26),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.$2, style: NB.sans(20, weight: FontWeight.w500, height: 1.3)),
              const SizedBox(height: 10),
              Text(s.$3, style: NB.sans(14.5, color: NB.muted, weight: FontWeight.w300, height: 1.75)),
              const SizedBox(height: 16),
              Text(s.$4.toUpperCase(), style: NB.mono(10.5, NB.berry)),
            ]),
          ),
        ]);
    return NbContainer(
      padding: EdgeInsets.only(top: w < 760 ? 70 : 110, bottom: 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const NbSectionTitle(eyebrow: '03 — Quy trình đặt bánh', title: 'Ba bước', accent: 'trọn vẹn'),
        SizedBox(height: cols == 3 ? 60 : 32),
        Stack(children: [
          if (cols == 3)
            Positioned(
              left: 0, right: 0, top: 30,
              child: FractionallySizedBox(
                widthFactor: .9,
                child: Container(height: 1, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0x00B79A7E), NB.berry, Color(0x00B79A7E)]))),
              ),
            ),
          if (cols == 3)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (int i = 0; i < _steps.length; i++) ...[if (i > 0) const SizedBox(width: 20), Expanded(child: step(_steps[i]))],
              ]),
            )
          else
            // NGOT_STEPS_TIMELINE_V1 — điện thoại: dòng thời gian dọc, số nằm cạnh thẻ.
            Column(children: [
              for (int i = 0; i < _steps.length; i++)
                Stack(children: [
                  if (i < _steps.length - 1)
                    Positioned(left: 21.4, top: 50, bottom: 6, child: Container(width: 1.2, color: NB.berry.withValues(alpha: .45))),
                  Padding(
                    padding: EdgeInsets.only(bottom: i < _steps.length - 1 ? 16 : 0),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 44, height: 44, alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: NB.bg, border: Border.all(color: NB.berry), boxShadow: const [BoxShadow(color: Color(0x40B79A7E), blurRadius: 20)]),
                        child: Text(_steps[i].$1, style: NB.mono(13, NB.wine)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: NbGlass(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          radius: 20,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_steps[i].$2, style: NB.sans(17, weight: FontWeight.w500, height: 1.3)),
                            const SizedBox(height: 6),
                            Text(_steps[i].$3, style: NB.sans(13.5, color: NB.muted, weight: FontWeight.w300, height: 1.6)),
                            const SizedBox(height: 10),
                            Text(_steps[i].$4.toUpperCase(), style: NB.mono(10, NB.berry)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ]),
            ]),
        ]),
      ]),
    );
  }
}

// ======================================================
// 11. BÁO CHÍ (rút gọn)
// ======================================================

class _PressStrip extends StatelessWidget {
  final VoidCallback onOpen;
  const _PressStrip({required this.onOpen});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return NbContainer(
      padding: EdgeInsets.only(top: w < 760 ? 70 : 100, bottom: 40),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: w < 760 ? 26 : 48, vertical: 40),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(34), gradient: NB.heroGradient),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 48, runSpacing: 28,
          children: [
            Text('ĐƯỢC NHẮC ĐẾN TRÊN', style: NB.mono(12, NB.pinkLine)),
            Wrap(spacing: 44, runSpacing: 20, children: [
              for (final n in const ['Thanh Niên', 'VietnamNet', 'Dân Việt', 'Báo Cà Mau']) Text(n, style: NB.serif(30, color: NB.petal, weight: FontWeight.w600)),
            ]),
            NbButton('Đọc bài viết →', kind: NbButtonKind.light, height: 48, onTap: onOpen),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// 13. LIÊN HỆ + THANH TOÁN
// ======================================================

class _ContactSection extends StatelessWidget {
  const _ContactSection();
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final mobile = w < 760;
    final title = NB.display(mobile ? 34 : 52, color: NB.petal, height: 1.12);
    // NGOT_CONTACT_LEDGER_V1 — nhãn chữ in nhỏ giãn rộng + nội dung Cormorant, ngăn bằng đường kẻ mảnh.
    final valStyle = NB.serif(mobile ? 21 : 24, color: NB.petal, weight: FontWeight.w500, height: 1.3).copyWith(fontFeatures: const [FontFeature.liningFigures()]);
    Widget line(String k, Widget v, {bool last = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(border: Border(top: const BorderSide(color: Color(0x33A8834F), width: 1), bottom: last ? const BorderSide(color: Color(0x33A8834F), width: 1) : BorderSide.none)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: mobile ? 92 : 120, child: Padding(padding: const EdgeInsets.only(top: 8), child: Text(k.toUpperCase(), style: GoogleFonts.beVietnamPro(fontSize: 10.5, letterSpacing: 2.6, fontWeight: FontWeight.w600, color: const Color(0xFFA8834F))))),
            Expanded(child: DefaultTextStyle.merge(style: valStyle, child: v)),
          ]),
        );
    Uint8List? qr;
    try { qr = base64Decode(ngotPaymentQrBase64); } catch (_) {}
    final left = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('LIÊN HỆ', style: NB.mono(12, NB.pinkLine)),
      const SizedBox(height: 16),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Ngọt luôn ', style: title),
        WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: NbGradientText('đồng hành', style: title.copyWith(fontStyle: FontStyle.italic), gradient: NB.lightGradient)),
        TextSpan(text: ' cùng bạn', style: title),
      ])),
      const SizedBox(height: 28),
      line('Địa chỉ', NgotCmsText('contact.address', 'HG2-05 Vincom, phường An Xuyên, Cà Mau', style: valStyle)),
      line('Giờ mở', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(NgotCms.value('contact.hours', '08:00 – 19:00'), style: valStyle),
        const SizedBox(height: 4),
        Text('Mở cửa mỗi ngày · Nhận đặt bánh đến 17:00', style: NB.serif(mobile ? 16 : 17, color: const Color(0xFF8A6D3B), style: FontStyle.italic, height: 1.3)),
      ])),
      line('Hotline', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final ph in NgotCms.value('contact.phone', '0911 398 999 – 0915 160 170').split(RegExp(r'\s*[–-]\s*(?=0)'))) Text(ph.trim(), style: valStyle),
      ]), last: true),
    ]);
    // NGOT_PAY_STACK_V1 — điện thoại hẹp: QR ở trên, thông tin ngân hàng ở dưới, có nút sao chép số tài khoản.
    // NGOT_PAY_CARD_V3 — điện thoại dùng cùng thẻ thanh toán cao cấp, xếp dọc (QR trên, thông tin dưới).
    final pay = _PayCard(qr: qr, stacked: w < 480);
    return NbContainer(
      padding: EdgeInsets.symmetric(vertical: mobile ? 70 : 110),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x99FFFFFF), NB.rose, Color(0x99FFFFFF)])),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(38),
          child: Container(
            decoration: const BoxDecoration(gradient: NB.heroGradient),
            padding: EdgeInsets.symmetric(horizontal: mobile ? 24 : w * 0.05, vertical: mobile ? 40 : 60),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(right: -60, top: mobile ? -80 : -170, child: IgnorePointer(child: Text('Ngọt', style: NB.script(mobile ? 180 : 340, color: const Color(0x33FFFFFF))))),
              w >= 1000
                  ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: left), const SizedBox(width: 48), pay])
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [left, const SizedBox(height: 40), pay]),
            ]),
          ),
        ),
      ),
    );
  }
}


// NGOT_PAY_CARD_V2 — thẻ thanh toán kiểu thẻ ngân hàng cao cấp: viền vàng kép,
// QR trong khung có góc vàng, thông tin có nhãn, số tài khoản nổi bật + sao chép.
class _PayCard extends StatelessWidget {
  final Uint8List? qr;
  final bool stacked;
  const _PayCard({required this.qr, this.stacked = false});

  static const _goldLine = Color(0x99B8935A);

  Widget _row(String k, Widget v) => Padding(
        padding: const EdgeInsets.only(top: 9),
        child: Column(crossAxisAlignment: stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
          Text(k.toUpperCase(), style: NB.mono(9.5, NB.rose, spacing: 1)),
          const SizedBox(height: 2),
          v,
        ]),
      );

  Widget _qrFrame(Uint8List q) => SizedBox(
        width: stacked ? 188 : 142, height: stacked ? 188 : 142,
        child: Stack(children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(color: Color(0x143A2620), blurRadius: 12, offset: Offset(0, 4))]),
              child: Image.memory(q, fit: BoxFit.contain, filterQuality: FilterQuality.none, semanticLabel: 'Mã QR thanh toán'),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _CornerTicks())),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final info = Column(crossAxisAlignment: stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      FittedBox(fit: BoxFit.scaleDown, alignment: stacked ? Alignment.center : Alignment.centerLeft, child: Text('VIETCOMBANK', style: NB.serif(25, weight: FontWeight.w600).copyWith(letterSpacing: 1.5))),
      _row('Chủ tài khoản', Text('HKD TIEM BANH NGOT', style: NB.sans(13.5, color: NB.ink, weight: FontWeight.w500, height: 1.3))),
      _row('Số tài khoản', Row(mainAxisSize: MainAxisSize.min, children: [
        Text('1277 379 999', style: NB.display(21, color: NB.wine, weight: FontWeight.w600, height: 1.2).copyWith(letterSpacing: .8)),
        const SizedBox(width: 6),
        Builder(builder: (ctx) => Tooltip(
          message: 'Sao chép số tài khoản',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () async {
              await Clipboard.setData(const ClipboardData(text: '1277379999'));
              if (ctx.mounted) ScaffoldMessenger.maybeOf(ctx)?.showSnackBar(const SnackBar(content: Text('Đã sao chép số tài khoản 1277379999')));
            },
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _goldLine)),
              child: const Icon(Icons.copy_rounded, size: 14, color: NB.berry),
            ),
          ),
        )),
      ])),
      _row('Chi nhánh', Text('VCB Cà Mau – PGD Phường 2', style: NB.sans(13, color: NB.muted, height: 1.3))),
    ]);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 470),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFFDF9), Color(0xFFF7EEE4)]),
          border: Border.all(color: _goldLine, width: .8),
          boxShadow: const [BoxShadow(color: Color(0x1F3A2620), blurRadius: 34, offset: Offset(0, 16))],
        ),
        child: Container(
          padding: stacked ? const EdgeInsets.fromLTRB(18, 18, 18, 16) : const EdgeInsets.fromLTRB(22, 18, 22, 16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0x55B8935A), width: .7)),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text('THANH TOÁN CHÍNH THỨC', style: NB.mono(10.5, NB.berry, spacing: 1.2)),
              const SizedBox(width: 12),
              Expanded(child: Container(height: .7, color: const Color(0x66B8935A))),
              const SizedBox(width: 10),
              Text('◆', style: NB.sans(8, color: NB.berry, height: 1)),
            ]),
            const SizedBox(height: 14),
            if (stacked) ...[
              if (qr != null) ...[Center(child: _qrFrame(qr!)), const SizedBox(height: 16)],
              info,
            ] else
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                if (qr != null) ...[_qrFrame(qr!), const SizedBox(width: 20)],
                Expanded(child: info),
              ]),
            const SizedBox(height: 14),
            Container(height: .7, color: const Color(0x44B8935A)),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.verified_user_outlined, size: 15, color: NB.berry),
              const SizedBox(width: 8),
              Expanded(child: Text('Ngọt chỉ nhận chuyển khoản qua tài khoản duy nhất này.', style: NB.sans(11.5, color: NB.muted, height: 1.35))),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _CornerTicks extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xFFB8935A)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    const l = 14.0;
    for (final o in [Offset.zero, Offset(s.width, 0), Offset(0, s.height), Offset(s.width, s.height)]) {
      final dx = o.dx == 0 ? 1.0 : -1.0, dy = o.dy == 0 ? 1.0 : -1.0;
      c.drawLine(o, o.translate(dx * l, 0), p);
      c.drawLine(o, o.translate(0, dy * l), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
