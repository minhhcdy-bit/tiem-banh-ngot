// NGOT_TEABREAK_SECTION_V3 — khối Teabreak trên trang chủ.
// Hai cột: chữ + danh mục kẻ mảnh + nút bên trái; bên phải lưới 3×3 đủ 9 ảnh,
// ô đều nhau, khe hẹp, không nhãn, không phủ tối. Bấm ảnh để xem lớn.
import 'package:flutter/material.dart';

import '../services/contact_service.dart';
import '../services/ngot_media.dart';
import 'ngot_burgundy.dart';

const _hair = Color(0x47B79A7E);
const _p = 'assets/images/teabreak_';

const _all = [
  ('${_p}05.webp', 'Trọn bàn teabreak'),
  ('${_p}08.webp', 'Ly tráng miệng kem tươi'),
  ('${_p}03.webp', 'Macaron hoa & croissant'),
  ('${_p}02.webp', 'Panna cotta dâu'),
  ('${_p}09.webp', 'Không gian tiệc'),
  ('${_p}04.webp', 'Cake pop lá xanh'),
  ('${_p}06.webp', 'Bánh bông lan chà bông'),
  ('${_p}07.webp', 'Trái cây & nước detox'),
  ('${_p}01.webp', 'Kệ gỗ nhiều tầng'),
];

const _menu = [
  ('Bánh mặn & bánh ngọt', 'Croissant, bông lan, donut'),
  ('Tráng miệng ly', 'Panna cotta, mousse, kem tươi'),
  ('Trái cây & nước detox', 'Cắt sẵn, bày cùng hoa lá'),
];

class NgotTeabreakSection extends StatelessWidget {
  const NgotTeabreakSection({super.key});

  static void openViewer(BuildContext context, int start) => showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Đóng',
        barrierColor: const Color(0xF21E1410),
        transitionDuration: const Duration(milliseconds: 280),
        transitionBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
        pageBuilder: (c, _, _) => _Viewer(start: start),
      );

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 1000;
    final mobile = w < 640;

    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text('TEABREAK', style: NB.mono(11.5, NB.berry)),
      const SizedBox(height: 14),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Một bàn ngọt\ncho ', style: NB.display(mobile ? 32 : 40, color: NB.wine, height: 1.18)),
        TextSpan(text: 'ngày vui', style: NB.display(mobile ? 32 : 40, color: const Color(0xFFA8834F), style: FontStyle.italic, weight: FontWeight.w600, height: 1.18)),
      ])),
      const SizedBox(height: 16),
      Text('Ngọt chuẩn bị trọn bàn teabreak cho tiệc cưới, thôi nôi và hội nghị — cùng một tông màu với buổi tiệc.',
          style: NB.sans(mobile ? 14 : 15, color: NB.body, height: 1.75, weight: FontWeight.w300)),
      const SizedBox(height: 22),
      Container(height: 1, color: _hair),
      for (final m in _menu)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _hair))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.$1, style: NB.display(mobile ? 16 : 17, color: NB.wine, weight: FontWeight.w500, height: 1.25)),
                const SizedBox(height: 3),
                Text(m.$2, style: NB.sans(12.5, color: NB.muted, height: 1.3)),
              ]),
            ),
            const Text('◆', style: TextStyle(fontSize: 7, color: Color(0x99A8834F))),
          ]),
        ),
      const SizedBox(height: 24),
      Wrap(spacing: 18, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        NbButton('Nhận báo giá →', height: 46, onTap: () => ContactService.openMessenger(context)),
        _TextLink(label: 'Xem ${_all.length} ảnh tiệc', onTap: () => openViewer(context, 0)),
      ]),
    ]);

    final gap = mobile ? 6.0 : 10.0;
    final photos = Container(
      padding: EdgeInsets.all(mobile ? 6 : 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(mobile ? 14 : 20), border: Border.all(color: _hair), color: const Color(0xFFFFFDFA)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var r = 0; r < 3; r++) ...[
          if (r > 0) SizedBox(height: gap),
          Row(children: [
            for (var k = 0; k < 3; k++) ...[
              if (k > 0) SizedBox(width: gap),
              Expanded(
                child: AspectRatio(
                  aspectRatio: wide ? 1.12 : 1,
                  child: _Photo(i: r * 3 + k, radius: mobile ? 8 : 12, onTap: () => openViewer(context, r * 3 + k)),
                ),
              ),
            ],
          ]),
        ],
      ]),
    );

    return NbContainer(
      padding: EdgeInsets.only(top: mobile ? 56 : 96, bottom: mobile ? 24 : 40),
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 4, child: text),
              const SizedBox(width: 56),
              Expanded(flex: 6, child: photos),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [text, SizedBox(height: mobile ? 30 : 40), photos]),
    );
  }
}

class _TextLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _TextLink({required this.label, required this.onTap});
  @override
  State<_TextLink> createState() => _TextLinkState();
}

class _TextLinkState extends State<_TextLink> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.label, style: NB.sans(14, color: NB.wine, weight: FontWeight.w500, height: 1.3)),
            const SizedBox(height: 3),
            AnimatedContainer(duration: const Duration(milliseconds: 250), height: 1, width: hover ? 120 : 40, color: NB.berry),
          ]),
        ),
      );
}

class _Photo extends StatefulWidget {
  final int i;
  final VoidCallback onTap;
  final double radius;
  const _Photo({required this.i, required this.onTap, required this.radius});
  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final s = _all[widget.i];
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: Stack(fit: StackFit.expand, children: [
            AnimatedScale(
              scale: hover ? 1.06 : 1,
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              child: NgotMedia.image(s.$1, fit: BoxFit.cover),
            ),
            AnimatedOpacity(
              opacity: hover ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                alignment: Alignment.bottomLeft,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x8C1E1410)], stops: [0.5, 1])),
                child: Text(s.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: NB.display(13.5, color: Colors.white, style: FontStyle.italic, weight: FontWeight.w500)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Trình chiếu ảnh: ảnh lớn, tên ảnh, số thứ tự, mũi tên chuyển.
class _Viewer extends StatefulWidget {
  final int start;
  const _Viewer({required this.start});
  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final PageController c = PageController(initialPage: widget.start);
  late int i = widget.start;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void go(int d) {
    final n = (i + d).clamp(0, _all.length - 1);
    c.animateToPage(n, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Widget arrow(IconData ic, int d) => Material(
        color: const Color(0x22FFFFFF),
        shape: const CircleBorder(side: BorderSide(color: Color(0x55FFFFFF))),
        child: InkWell(customBorder: const CircleBorder(), onTap: () => go(d), child: SizedBox(width: 44, height: 44, child: Icon(ic, color: Colors.white, size: 20))),
      );

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final mobile = w < 640;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 10, 0),
            child: Row(children: [
              Text('TEABREAK · NGỌT', style: NB.mono(11, const Color(0xCCE7D8CC))),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white), tooltip: 'Đóng'),
            ]),
          ),
          Expanded(
            child: Row(children: [
              if (!mobile) Padding(padding: const EdgeInsets.only(left: 20), child: arrow(Icons.arrow_back_rounded, -1)),
              Expanded(
                child: PageView.builder(
                  controller: c,
                  itemCount: _all.length,
                  onPageChanged: (v) => setState(() => i = v),
                  itemBuilder: (_, k) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: mobile ? 12 : 28, vertical: 12),
                    child: Center(child: ClipRRect(borderRadius: BorderRadius.circular(10), child: NgotMedia.image(_all[k].$1, fit: BoxFit.contain))),
                  ),
                ),
              ),
              if (!mobile) Padding(padding: const EdgeInsets.only(right: 20), child: arrow(Icons.arrow_forward_rounded, 1)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            child: Column(children: [
              Text(_all[i].$2, textAlign: TextAlign.center, style: NB.display(20, color: Colors.white, style: FontStyle.italic, weight: FontWeight.w500)),
              const SizedBox(height: 6),
              Text('${(i + 1).toString().padLeft(2, '0')} / ${_all.length.toString().padLeft(2, '0')}', style: NB.mono(11, const Color(0xB3E7D8CC))),
            ]),
          ),
        ]),
      ),
    );
  }
}
