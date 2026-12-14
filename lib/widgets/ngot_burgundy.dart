import 'dart:async';
// NGOT_BURGUNDY_V1 (NGOT_SALMON_V1: tông hồng ruốc) — bộ thành phần giao diện dùng chung cho website.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/ngot_cms.dart';
import '../services/ngot_link.dart';
import '../services/ngot_media.dart';

// ======================================================
// BẢNG MÀU
// ======================================================
class NB {
  // NGOT_PALETTE_IVORY_GOLD — ngà #FBF7F2 · hồng phấn nhạt #F4E8E2 · trắng kem #FFFDFA
  // nâu mực #3A2620 · vàng kim #A8834F · be hồng #E7D8CC · vàng kim đậm #8A6A3B · nâu nhạt #6E5A52
  static const wineDeep = Color(0xFFD9C3B4);
  static const wine = Color(0xFF3A2620);
  static const wineMid = Color(0xFFE7D8CC);
  static const wineBar = Color(0xFFE7D8CC);
  static const berry = Color(0xFFA8834F);
  static const rose = Color(0xFF9C8064);
  static const bg = Color(0xFFFBF7F2);
  static const petal = Color(0xFF3A2620);
  static const cream = Color(0xFFFFFDFA);
  static const shell = Color(0xFFF4E8E2);
  static const ink = Color(0xFF3A2620);
  static const muted = Color(0xFF6E5A52);
  static const label = Color(0xFF8A6A3B);
  static const body = Color(0xFF6E5A52);
  static const pinkLine = Color(0xFF8A6A3B);
  static const pinkText = Color(0xFF6E5A52);
  static const glow = Color(0xFFA8834F);
  static const line = Color(0xFFE7D8CC);

  static const maxWidth = 1360.0;

  static const heroGradient = LinearGradient(
    begin: Alignment(-0.6, -1), end: Alignment(0.6, 1),
    colors: [Color(0xFFF1E4DC), Color(0xFFF4E8E2), Color(0xFFFBF7F2)], stops: [0, .52, 1],
  );
  static const wineGradient = LinearGradient(colors: [Color(0xFF4A3428), Color(0xFF3A2620)]);
  static const titleGradient = LinearGradient(colors: [Color(0xFF8A6A3B), Color(0xFFA8834F), Color(0xFFB0905C)]);
  static const lightGradient = LinearGradient(colors: [Color(0xFF8A6A3B), Color(0xFFA8834F), Color(0xFFB0905C)]);

  // ---------- Kiểu chữ ----------
  // Nhãn nhỏ: Be Vietnam Pro đậm vừa, tối thiểu 12.5px (thay kiểu chữ máy chữ).
  static TextStyle mono(double size, Color color, {double spacing = 1.5}) =>
      GoogleFonts.beVietnamPro(fontSize: size < 12.5 ? 12.5 : size, color: color, letterSpacing: spacing > 1.2 ? 1.2 : spacing, fontWeight: FontWeight.w600, height: 1.4);
  static TextStyle serif(double size, {Color color = ink, FontWeight weight = FontWeight.w500, FontStyle? style, double height = 1.05}) =>
      GoogleFonts.cormorantGaramond(fontSize: size, color: color, fontWeight: weight, fontStyle: style, height: height);
  static TextStyle display(double size, {Color color = ink, FontWeight weight = FontWeight.w700, FontStyle? style, double height = 1.06, double spacing = 0}) =>
      GoogleFonts.playfairDisplay(fontSize: size, color: color, fontWeight: weight, fontStyle: style, height: height, letterSpacing: spacing);
  static TextStyle sans(double size, {Color color = ink, FontWeight weight = FontWeight.w400, double height = 1.6}) =>
      GoogleFonts.beVietnamPro(fontSize: size, color: color, fontWeight: weight, height: height);
  static TextStyle script(double size, {Color color = glow}) => GoogleFonts.pinyonScript(fontSize: size, color: color, height: 1);

  static double pad(double w) => w < 760 ? 20 : w * 0.05;
}

/// Chữ in hoa kiểu "mono" (nhãn nhỏ).
class NbMono extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final String? field;
  const NbMono(this.text, {super.key, this.size = 12, this.color = NB.berry, this.field});
  @override
  Widget build(BuildContext context) => field == null
      ? Text(text.toUpperCase(), style: NB.mono(size, color))
      : NgotCmsText(field!, text.toUpperCase(), style: NB.mono(size, color));
}

/// Chữ phủ gradient (giống background-clip:text).
class NbGradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;
  const NbGradientText(this.text, {super.key, required this.style, this.gradient = NB.titleGradient});
  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => gradient.createShader(Rect.fromLTWH(0, 0, r.width, r.height)),
        // Nét dấu/đuôi chữ tràn ra ngoài khung shader giữ màu giữa của gradient thay vì trắng.
        child: Text(text, style: style.copyWith(color: gradient is LinearGradient ? (gradient as LinearGradient).colors[(gradient as LinearGradient).colors.length ~/ 2] : NB.wine)),
      );
}

/// Tiêu đề mục: nhãn "01 — ..." + tiêu đề serif có phần nghiêng gradient.
class NbSectionTitle extends StatelessWidget {
  final String eyebrow, title, accent;
  final bool dark;
  final double? size;
  const NbSectionTitle({super.key, required this.eyebrow, required this.title, this.accent = '', this.dark = false, this.size});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final fs = size ?? (w < 760 ? 40.0 : w < 1100 ? 54.0 : 68.0);
    // NGOT_TITLE_PLAYFAIR_V1 — mọi tiêu đề mục dùng Playfair như tiêu đề trang chủ; Playfair to hơn Cormorant nên thu 0.8.
    final base = NB.display(fs * .8, color: dark ? NB.petal : NB.ink, height: 1.12);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      NbMono(eyebrow.replaceFirst(RegExp(r'^\d+\s*—\s*'), ''), color: dark ? NB.pinkLine : NB.berry),
      const SizedBox(height: 16),
      Text.rich(TextSpan(children: [
        TextSpan(text: accent.isEmpty ? title : '$title ', style: base),
        if (accent.isNotEmpty)
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: NbGradientText(accent,
                style: base.copyWith(fontStyle: FontStyle.italic),
                gradient: dark ? NB.lightGradient : NB.titleGradient),
          ),
      ])),
    ]);
  }
}

/// Thẻ kính mờ.
class NbGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double? minHeight;
  const NbGlass({super.key, required this.child, this.padding = const EdgeInsets.all(28), this.radius = 24, this.minHeight});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        // Thẻ trắng phẳng, viền mảnh (bỏ hiệu ứng kính mờ cho gọn, sang hơn).
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight ?? 0),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: const Color(0xF2FFFFFF),
            border: Border.all(color: const Color(0x24B79A7E)),
            boxShadow: const [BoxShadow(color: Color(0x14A8834F), blurRadius: 30, offset: Offset(0, 12))],
          ),
          child: child,
        ),
      );
}

enum NbButtonKind { wine, outline, light, lightOutline }

/// Nút bo tròn theo 4 kiểu trong thiết kế (btng, btno, btn2, btn3).
class NbButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final NbButtonKind kind;
  final double height;
  final String? field;
  final double hPad;
  const NbButton(this.label, {super.key, this.onTap, this.kind = NbButtonKind.wine, this.height = 54, this.field, this.hPad = 30});
  @override
  State<NbButton> createState() => _NbButtonState();
}

class _NbButtonState extends State<NbButton> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final k = widget.kind;
    final fg = switch (k) { NbButtonKind.wine => const Color(0xFFFFFDFA), NbButtonKind.outline => NB.ink, NbButtonKind.light => NB.cream, NbButtonKind.lightOutline => NB.petal };
    final lift = hover && (k == NbButtonKind.wine || k == NbButtonKind.light);
    final style = NB.sans(14.5, color: fg, weight: FontWeight.w500, height: 1.2);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          transform: Matrix4.translationValues(0, lift ? -3 : 0, 0),
          height: widget.height,
          padding: EdgeInsets.symmetric(horizontal: widget.hPad),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: k == NbButtonKind.wine ? NB.wineGradient : null,
            color: switch (k) {
              NbButtonKind.light => NB.ink,
              NbButtonKind.outline => hover ? const Color(0xAAFFFFFF) : Colors.transparent,
              NbButtonKind.lightOutline => hover ? const Color(0x55FFFFFF) : Colors.transparent,
              _ => null,
            },
            border: switch (k) {
              NbButtonKind.outline => Border.all(color: NB.berry),
              NbButtonKind.lightOutline => Border.all(color: NB.berry),
              _ => null,
            },
            boxShadow: switch (k) {
              NbButtonKind.wine => [BoxShadow(color: Color(hover ? 0x778A6A3B : 0x558A6A3B), blurRadius: hover ? 40 : 30, offset: Offset(0, hover ? 16 : 10))],
              NbButtonKind.light => const [BoxShadow(color: Color(0x448A6A3B), blurRadius: 30, offset: Offset(0, 10))],
              _ => null,
            },
          ),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [widget.field == null ? Text(widget.label, style: style) : NgotCmsText(widget.field!, widget.label, style: style)]),
        ),
      ),
    );
  }
}

/// Khung giới hạn chiều rộng 1360px, lề 5%.
class NbContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const NbContainer({super.key, required this.child, this.padding = EdgeInsets.zero});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: NB.maxWidth),
        child: SizedBox(width: double.infinity, child: Padding(padding: EdgeInsets.symmetric(horizontal: NB.pad(w)).add(padding), child: child)),
      ),
    );
  }
}

/// Lưới mờ 80px.
class NbGrid extends StatelessWidget {
  final Color color;
  const NbGrid({super.key, this.color = const Color(0x0AFFFFFF)});
  @override
  Widget build(BuildContext context) => IgnorePointer(child: CustomPaint(painter: _GridPainter(color), size: Size.infinite));
}

class _GridPainter extends CustomPainter {
  final Color color;
  _GridPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 80) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), p); }
    for (double y = 0; y < size.height; y += 80) { canvas.drawLine(Offset(0, y), Offset(size.width, y), p); }
  }
  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

/// Đốm sáng tròn mờ.
class NbGlowBlob extends StatelessWidget {
  final double size;
  final Color color;
  const NbGlowBlob({super.key, required this.size, required this.color});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)], stops: const [0, .65]))),
      );
}

/// Nền hero burgundy (gradient + đốm sáng + lưới) bọc nội dung.
class NbHeroBackground extends StatelessWidget {
  final Widget child;
  const NbHeroBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: NB.heroGradient),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          const Positioned(right: -140, top: -160, child: NbGlowBlob(size: 640, color: Color(0x66E7D8CC))),
          const Positioned(left: -200, bottom: -120, child: NbGlowBlob(size: 560, color: Color(0x66F4E8E2))),
          child,
        ]),
      );
}

/// Logo NGỌT — luôn giữ nguyên màu gốc (NGOT_LOGO_ORIGINAL_V1).
class NbLogo extends StatelessWidget {
  final double height;
  final bool white;
  const NbLogo({super.key, this.height = 68, this.white = true});
  @override
  Widget build(BuildContext context) {
    final img = NgotMedia.image('assets/logo.png', height: height, fit: BoxFit.contain, filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => Text('Ngọt', style: NB.script(height * .7, color: white ? NB.petal : NB.berry)));
    return img;
  }
}

/// Chân trang burgundy.
// NGOT_SCROLL_TOP_V1 — nút tròn "lên đầu trang", hiện khi đã cuộn xuống, dùng chung cho mọi trang.
// NGOT_SCROLL_TOP_V3 — điện thoại: chỉ hiện khi khách cuộn ngược lên, tự ẩn sau 2,5 giây, để không đè lên ảnh/thẻ thanh toán.
class NbScrollTopButton extends StatefulWidget {
  final ScrollController controller;
  final double showAfter;
  const NbScrollTopButton({super.key, required this.controller, this.showAfter = 400});
  @override
  State<NbScrollTopButton> createState() => _NbScrollTopButtonState();
}

class _NbScrollTopButtonState extends State<NbScrollTopButton> {
  bool _show = false;
  double _last = 0;
  Timer? _idle;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    _idle?.cancel();
    super.dispose();
  }

  void _onScroll() {
    final c = widget.controller;
    if (!c.hasClients || c.positions.length != 1) return;
    final y = c.offset, up = y < _last;
    _last = y;
    final phone = MediaQuery.sizeOf(context).width < 600;
    final show = y > widget.showAfter && (!phone || up);
    _idle?.cancel();
    if (phone && show) _idle = Timer(const Duration(milliseconds: 2500), () => mounted ? setState(() => _show = false) : null);
    if (show != _show && (show || !phone || !up)) setState(() => _show = show);
  }

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 600;
    final size = phone ? 44.0 : 52.0;
    return IgnorePointer(
      ignoring: !_show,
      child: AnimatedOpacity(
        opacity: _show ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: AnimatedScale(
          scale: _show ? 1 : .6,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: Tooltip(
            message: 'Lên đầu trang',
            child: Material(
              color: NB.berry,
              shape: const CircleBorder(side: BorderSide(color: Color(0x99FFFDFA), width: 2)),
              elevation: 6,
              shadowColor: const Color(0x888A6A3B),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => widget.controller.animateTo(0, duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic),
                child: SizedBox(width: size, height: size, child: Icon(Icons.keyboard_arrow_up_rounded, color: NB.cream, size: phone ? 26 : 30)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NbFooter extends StatelessWidget {
  final ValueChanged<int>? onNavigate;
  const NbFooter({super.key, this.onNavigate});
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Container(
      width: double.infinity,
      color: NB.wineDeep,
      padding: EdgeInsets.fromLTRB(24, mobile ? 36 : 56, 24, mobile ? 88 : 40), // chừa chỗ cho nút lên đầu trang
      child: Column(children: [
        NbLogo(height: mobile ? 84 : 120), // NGOT_FOOTER_LOGO_V1
        const SizedBox(height: 8),
        NgotCmsText('footer.subbrand', 'CUSTOM CAKE', style: NB.mono(11, NB.pinkLine, spacing: 6)),
        // NGOT_FOOTER_INFO_V1 — địa chỉ, hotline, Facebook ở chân trang.
        const SizedBox(height: 26),
        Container(width: 48, height: 1, color: const Color(0x55C9A97A)),
        const SizedBox(height: 20),
        NgotCmsText('contact.address', 'HG2-05 Vincom, phường An Xuyên, Cà Mau', textAlign: TextAlign.center, style: NB.sans(13.5, color: NB.pinkLine)),
        const SizedBox(height: 10),
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 18, runSpacing: 8, children: [
          for (final ph in NgotCms.value('contact.phone', '0911 398 999 – 0915 160 170').split(RegExp(r'\s*[–-]\s*(?=0)')))
            _FooterLink(ph.trim(), Uri.parse('tel:${ph.replaceAll(RegExp(r'\D'), '')}')),
        ]),
        const SizedBox(height: 6),
        Wrap(alignment: WrapAlignment.center, spacing: 18, children: [
          _FooterLink('Facebook', Uri.parse('https://www.facebook.com/101412001332312')),
          _FooterLink('TikTok', Uri.parse('https://www.tiktok.com/@tiembanhngotcamau')),
        ]),
        const SizedBox(height: 28),
        NgotCmsText('footer.copyright', '© 2026 NGỌT – CUSTOM CAKE', textAlign: TextAlign.center, style: NB.mono(10.5, const Color(0xFF8A6A3B))),
      ]),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final Uri uri;
  const _FooterLink(this.label, this.uri);
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => ngotOpenExternal(uri),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(label, style: NB.sans(14, color: NB.petal, weight: FontWeight.w600).copyWith(decoration: TextDecoration.underline, decorationColor: const Color(0x88C9A97A)))),
      );
}
