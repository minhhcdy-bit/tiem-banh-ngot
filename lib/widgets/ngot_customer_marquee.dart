// NGOT_CUSTOMER_GALLERY_V4 — "Khoảnh khắc ngọt ngào" trong trang Về NGỌT, phong cách tạp chí:
// một ảnh lớn tự chuyển chậm (mờ dần), chú thích và số thứ tự bên cạnh, dải ảnh nhỏ để chọn.
// Ít chi tiết, nhiều khoảng thở — thay cho dải ảnh chạy 2 hàng (bị rối mắt).
import 'dart:async';

import 'package:flutter/material.dart';

import '../services/ngot_media.dart';
import 'ngot_burgundy.dart';
import 'ngot_party_section.dart';

const customerShots = <(String, String, String)>[
  ('assets/images/customer_01.webp', 'Sinh nhật', 'Bánh ba tầng nơ xanh'),
  ('assets/images/customer_02.webp', 'Sinh nhật', 'Hoa hồng trắng nặn tay'),
  ('assets/images/customer_03.webp', 'Gia đình nhỏ', 'Mừng bé yêu'),
  ('assets/images/customer_04.webp', 'Sinh nhật', 'Tối giản, chữ viết tay'),
  ('assets/images/customer_05.webp', 'Bộ ảnh studio', 'Bánh nơ hồng'),
  ('assets/images/customer_06.webp', 'Tiệc cưới', 'Bánh cưới hai tầng'),
  ('assets/images/customer_07.webp', 'Sinh nhật bé', 'Tròn 5 tuổi'),
];

class NgotCustomerMarquee extends StatefulWidget {
  const NgotCustomerMarquee({super.key});
  @override
  State<NgotCustomerMarquee> createState() => _NgotCustomerMarqueeState();
}

class _NgotCustomerMarqueeState extends State<NgotCustomerMarquee> {
  int _i = 0;
  bool _paused = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.of(context).disableAnimations) {
      _timer = Timer.periodic(const Duration(milliseconds: 5200), (_) {
        if (!_paused && mounted) setState(() => _i = (_i + 1) % customerShots.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _go(int i) => setState(() => _i = (i + customerShots.length) % customerShots.length);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 900;
    final pad = w < 760 ? 22.0 : w < 1100 ? 48.0 : 80.0;
    final (img, tag, title) = customerShots[_i];

    final intro = Text(
      'Từ tiệc sinh nhật, ngày đón bé đến lễ cưới — mỗi chiếc bánh là một câu chuyện riêng, '
      'được khách hàng gửi lại cho Ngọt.',
      style: NB.sans(15.5, color: NB.body, height: 1.8),
    );

    final caption = _Caption(index: _i, tag: tag, title: title, onPrev: () => _go(_i - 1), onNext: () => _go(_i + 1), big: wide);

    final stage = MouseRegion(
      onEnter: (_) => _paused = true,
      onExit: (_) => _paused = false,
      child: _Stage(img: img, onTap: () => NgotPartySection.zoom(context, img)),
    );

    final thumbs = _Thumbs(active: _i, onSelect: _go, size: wide ? 62 : 54);

    return Padding(
      padding: EdgeInsets.fromLTRB(pad, wide ? 120 : 70, pad, wide ? 120 : 70),
      child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const NbSectionTitle(eyebrow: 'Khách hàng của Ngọt', title: 'Khoảnh khắc', accent: 'ngọt ngào'),
                  const SizedBox(height: 22),
                  ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: intro),
                  const SizedBox(height: 56),
                  ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500), child: caption),
                  const SizedBox(height: 40),
                  thumbs,
                ])),
                const SizedBox(width: 90),
                SizedBox(width: w >= 1200 ? 380 : 340, child: stage), // khung ảnh vừa phải, cân với cột chữ
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const NbSectionTitle(eyebrow: 'Khách hàng của Ngọt', title: 'Khoảnh khắc', accent: 'ngọt ngào'),
                const SizedBox(height: 16),
                intro,
                const SizedBox(height: 34),
                Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 290), child: stage)),
                const SizedBox(height: 26),
                caption,
                const SizedBox(height: 22),
                thumbs,
              ]),
      )),
    );
  }
}

/// Ảnh lớn: khung 4:5, viền mảnh lệch phía sau, đổi ảnh bằng mờ dần + phóng rất nhẹ.
class _Stage extends StatelessWidget {
  final String img;
  final VoidCallback onTap;
  const _Stage({required this.img, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final o = MediaQuery.sizeOf(context).width < 700 ? 12.0 : 22.0; // viền lệch nhỏ hơn trên điện thoại
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          left: o, top: -o, right: -o, bottom: o,
          child: DecoratedBox(decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: NB.berry.withValues(alpha: .35)),
          )),
        ),
        Positioned.fill(child: GestureDetector(
          onTap: onTap,
          child: MouseRegion(
            cursor: SystemMouseCursors.zoomIn,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                boxShadow: [BoxShadow(color: NB.wine.withValues(alpha: .18), blurRadius: 50, offset: const Offset(0, 24))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 1100),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(a), child: child),
                  ),
                  layoutBuilder: (cur, prev) => Stack(fit: StackFit.expand, children: [...prev, ?cur]),
                  child: KeyedSubtree(key: ValueKey(img), child: NgotMedia.image(img, fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: NB.cream))),
                ),
              ),
            ),
          ),
        )),
      ]),
    );
  }
}

/// Số thứ tự, nhãn và tên khoảnh khắc + hai nút chuyển ảnh mảnh.
class _Caption extends StatelessWidget {
  final int index;
  final String tag, title;
  final VoidCallback onPrev, onNext;
  final bool big;
  const _Caption({required this.index, required this.tag, required this.title, required this.onPrev, required this.onNext, required this.big});

  @override
  Widget build(BuildContext context) {
    final n = customerShots.length;
    final text = AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      // Chữ cũ mờ hẳn rồi chữ mới mới hiện, không chồng lên nhau.
      switchInCurve: const Interval(.45, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(.45, 1, curve: Curves.easeIn),
      layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?cur]),
      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(
        position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(a), child: c)),
      child: Column(
        key: ValueKey(index),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tag.toUpperCase(), style: NB.mono(11, NB.berry, spacing: 2.6)),
          const SizedBox(height: 8),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: NB.serif(big ? 34 : 26, color: NB.ink, height: 1.1).copyWith(fontStyle: FontStyle.italic)),
        ],
      ),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text((index + 1).toString().padLeft(2, '0'), style: NB.serif(big ? 22 : 18, color: NB.wine)),
        const SizedBox(width: 14),
        Expanded(child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (index + 1) / n),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 1.5,
                backgroundColor: NB.berry.withValues(alpha: .15), color: NB.berry),
          ),
        )),
        const SizedBox(width: 14),
        Text(n.toString().padLeft(2, '0'), style: NB.serif(big ? 22 : 18, color: NB.muted)),
      ]),
      const SizedBox(height: 22),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: text),
        const SizedBox(width: 16),
        _RoundBtn(icon: Icons.west_rounded, onTap: onPrev),
        const SizedBox(width: 10),
        _RoundBtn(icon: Icons.east_rounded, onTap: onNext),
      ]),
    ]);
  }
}

class _RoundBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.onTap});
  @override
  State<_RoundBtn> createState() => _RoundBtnState();
}

class _RoundBtnState extends State<_RoundBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 46, height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _h ? NB.wine : Colors.transparent,
              border: Border.all(color: _h ? NB.wine : NB.berry.withValues(alpha: .45)),
            ),
            child: Icon(widget.icon, size: 18, color: _h ? NB.cream : NB.wine),
          ),
        ),
      );
}

/// Dải ảnh nhỏ: ảnh đang xem rõ nét và có gạch chân, các ảnh khác mờ.
class _Thumbs extends StatelessWidget {
  final int active;
  final ValueChanged<int> onSelect;
  final double size;
  const _Thumbs({required this.active, required this.onSelect, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size * 1.25 + 10,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: customerShots.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final on = i == active;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Column(children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 400),
                  opacity: on ? 1 : .45,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(width: size, height: size * 1.25,
                        child: NgotMedia.image(customerShots[i].$1, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(color: NB.cream))),
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: on ? size : 0, height: 1.5, color: NB.berry,
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}
