// NGOT_PARTY_SECTION_V2 — Mâm cúng đầy tháng/thôi nôi & tiệc teabreak trên trang chủ.
// Phong cách editorial: tiêu đề chia đôi, ảnh lớn có khung lệch + zoom chậm, thẻ nổi,
// danh sách dịch vụ có hover, dải ảnh so le; các khối hiện dần khi cuộn tới.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/contact_service.dart';
import '../services/ngot_media.dart';
import 'ngot_burgundy.dart';
import 'ngot_navbar.dart';

const _services = [
  ('01', 'Mâm cúng đầy tháng · thôi nôi', 'Bánh kem tạo hình theo tên và concept của bé, cùng các món cúng được trình bày đồng bộ, chỉn chu.'),
  ('02', 'Tiệc teabreak', 'Bánh ngọt, donut, nước uống và hoa tươi bày trên bàn tiệc, gọn gàng và cùng một tông màu.'),
  ('03', 'Đồng bộ concept', 'Màu sắc, tên bé, họa tiết được thống nhất từ chiếc bánh chính đến từng món nhỏ.'),
];

const _shots = [
  ('assets/images/party_cake.webp', 'Bánh chính', 'Điêu khắc theo concept'),
  ('assets/images/party_table.webp', 'Bàn tiệc trọn gói', 'Mâm cúng & bánh ngọt'),
  ('assets/images/party_teabreak.webp', 'Teabreak cùng tông', 'Hoa tươi · nước uống'),
  ('assets/images/party_details.webp', 'Chi tiết thủ công', 'Từng món nhỏ đều chỉn chu'),
];

const _heroImg = 'assets/images/party_room.webp';

class NgotPartySection extends StatelessWidget {
  const NgotPartySection({super.key});

  static void zoom(BuildContext context, String img) => showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Đóng',
        barrierColor: const Color(0xE62A1C16),
        transitionDuration: const Duration(milliseconds: 320),
        transitionBuilder: (_, a, _, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
        ),
        pageBuilder: (c, _, _) => GestureDetector(
          onTap: () => Navigator.pop(c),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: NgotMedia.image(img, fit: BoxFit.contain)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;
    final mobile = w < 760;

    const title = NbSectionTitle(eyebrow: 'Mâm cúng & Teabreak', title: 'Tiệc đầy tháng, thôi\u00A0nôi', accent: 'trọn gói');
    final intro = Text(
      'Ngọt nhận trọn gói bánh kem, mâm cúng và bàn teabreak cho tiệc đầy tháng, thôi nôi, sinh nhật — đồng bộ một concept để ngày vui của bé thật trọn vẹn.',
      style: NB.sans(mobile ? 15 : 16, color: NB.body, height: 1.8, weight: FontWeight.w300),
    );

    final services = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      for (int i = 0; i < _services.length; i++)
        _Reveal(delay: 120 * i + 150, child: _ServiceRow(s: _services[i], last: i == _services.length - 1)),
      if (w >= 600)
        _Reveal(
          delay: 520,
          child: Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Wrap(spacing: 12, runSpacing: 12, children: [
              NbButton('Nhận tư vấn tiệc →', height: 50, onTap: () => ContactService.openMessenger(context)),
              NbButton('Gọi hotline', kind: NbButtonKind.outline, height: 50, onTap: NgotNavbar.callHotline),
            ]),
          ),
        ),
    ]);

    final hero = _Reveal(dy: 40, child: _HeroPhoto(compact: !wide));

    final gallery = mobile
        ? SizedBox(
            height: 330,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: _shots.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, i) => SizedBox(width: 230, child: _ShotTile(s: _shots[i], alwaysCaption: true)),
            ),
          )
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (int i = 0; i < _shots.length; i++) ...[
              if (i > 0) const SizedBox(width: 20),
              Expanded(
                child: Padding(
                  // so le nhẹ: ảnh 2 và 4 thấp hơn một chút cho nhịp điệu.
                  padding: EdgeInsets.only(top: i.isOdd ? 56 : 0),
                  child: _Reveal(delay: 110 * i, child: _ShotTile(s: _shots[i])),
                ),
              ),
            ],
          ]);

    return Container(
      margin: EdgeInsets.only(top: mobile ? 60 : 100),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00F4E8E2), Color(0xFFF4E8E2), Color(0x00F4E8E2)]),
      ),
      child: NbContainer(
        padding: EdgeInsets.only(top: mobile ? 20 : 30, bottom: mobile ? 30 : 60),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Tiêu đề chia đôi kiểu tạp chí.
          if (wide)
            _Reveal(
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Expanded(flex: 7, child: title),
                const SizedBox(width: 56),
                Expanded(flex: 5, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: intro)),
              ]),
            )
          else ...[
            const _Reveal(child: title),
            const SizedBox(height: 18),
            _Reveal(delay: 100, child: intro),
          ],
          SizedBox(height: mobile ? 30 : 56),
          if (wide)
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 7, child: hero),
              const SizedBox(width: 64),
              Expanded(flex: 5, child: services),
            ])
          else ...[
            hero,
            SizedBox(height: mobile ? 34 : 44),
            services,
          ],
          SizedBox(height: mobile ? 44 : 72),
          _Reveal(
            child: Row(children: [
              Text('KHOẢNH KHẮC TIỆC', style: NB.mono(11, NB.berry)),
              const SizedBox(width: 16),
              Expanded(child: Container(height: 1, decoration: const BoxDecoration(gradient: LinearGradient(colors: [NB.rose, Color(0x00B79A7E)])))),
              if (!mobile) ...[const SizedBox(width: 16), Text('Bấm ảnh để xem lớn', style: NB.sans(13, color: NB.muted))],
            ]),
          ),
          const SizedBox(height: 24),
          gallery,
          if (!mobile) const SizedBox(height: 10),
        ]),
      ),
    );
  }
}

/// Ảnh lớn: khung viền lệch phía sau, ảnh zoom chậm liên tục, thẻ kính nổi bập bềnh.
class _HeroPhoto extends StatefulWidget {
  final bool compact;
  const _HeroPhoto({required this.compact});
  @override
  State<_HeroPhoto> createState() => _HeroPhotoState();
}

class _HeroPhotoState extends State<_HeroPhoto> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 14));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      c.stop();
    } else if (!c.isAnimating) {
      c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final off = widget.compact ? 12.0 : 22.0;
    final card = AnimatedBuilder(
      animation: c,
      builder: (_, child) => Transform.translate(offset: Offset(0, math.sin(c.value * math.pi * 2) * 5), child: child),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 20, 12),
        decoration: BoxDecoration(
          color: const Color(0xF2FFFDFA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x33B79A7E)),
          boxShadow: const [BoxShadow(color: Color(0x2E3A2620), blurRadius: 30, offset: Offset(0, 14))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 38, height: 38,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: NB.titleGradient),
            child: const Icon(Icons.celebration_outlined, size: 19, color: NB.cream),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('Trọn gói một concept', style: NB.sans(14, color: NB.ink, weight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('Bánh · Mâm cúng · Teabreak', style: NB.sans(12, color: NB.muted)),
          ]),
        ]),
      ),
    );

    return GestureDetector(
      onTap: () => NgotPartySection.zoom(context, _heroImg),
      child: MouseRegion(
        cursor: SystemMouseCursors.zoomIn,
        child: Padding(
          padding: EdgeInsets.only(right: off, bottom: off),
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: Stack(clipBehavior: Clip.none, children: [
              // khung viền mảnh lệch xuống-phải
              Positioned(
                left: off, top: off, right: -off, bottom: -off,
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0x80A8834F)))),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [BoxShadow(color: Color(0x338A6A3B), blurRadius: 40, offset: Offset(0, 18))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AnimatedBuilder(
                      animation: c,
                      builder: (_, child) => Transform.scale(scale: 1 + Curves.easeInOut.transform(c.value) * .07, child: child),
                      child: NgotMedia.image(_heroImg, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              // điện thoại: ảnh nhỏ nên bỏ thẻ nổi để không che ảnh.
              if (MediaQuery.sizeOf(context).width >= 600)
                Positioned(left: widget.compact ? 12 : -18, bottom: widget.compact ? 12 : 28, child: card),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Một dòng dịch vụ: hover sáng nền, số chuyển gradient, mũi tên trượt vào.
class _ServiceRow extends StatefulWidget {
  final (String, String, String) s;
  final bool last;
  const _ServiceRow({required this.s, required this.last});
  @override
  State<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends State<_ServiceRow> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    const d = Duration(milliseconds: 280);
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: AnimatedContainer(
        duration: d,
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 2),
        padding: EdgeInsets.fromLTRB(hover ? 18 : 4, 20, 16, 20),
        decoration: BoxDecoration(
          color: hover ? const Color(0xE6FFFFFF) : const Color(0x00FFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border(bottom: BorderSide(color: widget.last || hover ? const Color(0x00000000) : NB.line)),
          boxShadow: hover ? const [BoxShadow(color: Color(0x1AA8834F), blurRadius: 24, offset: Offset(0, 10))] : const [],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 50,
            child: NbGradientText(s.$1, style: NB.display(26, color: NB.rose).copyWith(fontStyle: FontStyle.italic, height: 1.05)),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.$2, style: NB.sans(17, color: NB.ink, weight: FontWeight.w600, height: 1.3)),
              const SizedBox(height: 6),
              Text(s.$3, style: NB.sans(14.5, color: NB.muted, height: 1.7, weight: FontWeight.w300)),
            ]),
          ),
          AnimatedOpacity(
            duration: d,
            opacity: hover ? 1 : 0,
            child: AnimatedSlide(
              duration: d,
              offset: hover ? Offset.zero : const Offset(-.6, 0),
              child: const Padding(padding: EdgeInsets.only(left: 8, top: 2), child: Icon(Icons.arrow_forward, size: 18, color: NB.berry)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Ô ảnh: hover phóng nhẹ, lớp tối và chú thích trượt lên.
class _ShotTile extends StatefulWidget {
  final (String, String, String) s;
  final bool alwaysCaption;
  const _ShotTile({required this.s, this.alwaysCaption = false});
  @override
  State<_ShotTile> createState() => _ShotTileState();
}

class _ShotTileState extends State<_ShotTile> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final show = hover || widget.alwaysCaption;
    const d = Duration(milliseconds: 420);
    return MouseRegion(
      cursor: SystemMouseCursors.zoomIn,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: () => NgotPartySection.zoom(context, s.$1),
        child: AnimatedContainer(
          duration: d,
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover ? -6 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Color(hover ? 0x388A6A3B : 0x1A8A6A3B), blurRadius: hover ? 34 : 20, offset: Offset(0, hover ? 18 : 10))],
          ),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(fit: StackFit.expand, children: [
                AnimatedScale(scale: hover ? 1.07 : 1, duration: const Duration(milliseconds: 900), curve: Curves.easeOut, child: NgotMedia.image(s.$1, fit: BoxFit.cover)),
                AnimatedOpacity(
                  duration: d,
                  opacity: show ? 1 : .55,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x002A1C16), Color(0xD92A1C16)], stops: [.5, 1]),
                    ),
                  ),
                ),
                Positioned(
                  left: 18, right: 18, bottom: 18,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(s.$2, style: NB.display(21, color: Colors.white).copyWith(height: 1.15)),
                    AnimatedSize(
                      duration: d,
                      curve: Curves.easeOut,
                      child: show
                          ? Padding(padding: const EdgeInsets.only(top: 6), child: Text(s.$3.toUpperCase(), style: NB.mono(10, const Color(0xFFE7D8CC))))
                          : const SizedBox(width: double.infinity),
                    ),
                  ]),
                ),
                Positioned(
                  right: 14, top: 14,
                  child: AnimatedOpacity(
                    duration: d,
                    opacity: hover ? 1 : 0,
                    child: Container(
                      width: 34, height: 34,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xE6FFFDFA)),
                      child: const Icon(Icons.open_in_full_rounded, size: 16, color: NB.berry),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hiện dần (mờ → rõ, trượt lên) khi khối được cuộn vào màn hình; chỉ chạy một lần.
class _Reveal extends StatefulWidget {
  final Widget child;
  final int delay;
  final double dy;
  const _Reveal({required this.child, this.delay = 0, this.dy = 28});
  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final Animation<double> a = CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
  ScrollPosition? pos;
  bool started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      c.value = 1;
      started = true;
      return;
    }
    pos?.removeListener(_check);
    pos = Scrollable.maybeOf(context)?.position;
    pos?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (started || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final h = MediaQuery.sizeOf(context).height;
    if (top < h * .92) {
      started = true;
      pos?.removeListener(_check);
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) c.forward();
      });
    }
  }

  @override
  void dispose() {
    pos?.removeListener(_check);
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: a,
        builder: (_, child) => Opacity(
          opacity: a.value,
          child: Transform.translate(offset: Offset(0, (1 - a.value) * widget.dy), child: child),
        ),
        child: widget.child,
      );
}
