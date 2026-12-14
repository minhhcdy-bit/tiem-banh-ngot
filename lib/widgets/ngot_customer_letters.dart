// NGOT_CUSTOMER_LETTERS_V2 — "Những lời khách gửi lại cho Ngọt".
// Cùng ngôn ngữ với khối "Ngọt – những đôi tay cùng kể một câu chuyện":
// nhãn chữ in, tiêu đề Playfair có phần nghiêng vàng, lưới 6 ô kẻ mảnh,
// tên ô viết tay vàng, chân khối có lời ký. Tin nhắn của khách giữ nguyên văn.
import 'package:flutter/material.dart';

import 'ngot_burgundy.dart';

const _hair = Color(0x47B79A7E);

class _Letter {
  final String title;
  final String quote;
  final List<String> bubbles;
  final String tag;
  final String? photo;
  const _Letter(this.title, this.quote, this.bubbles, this.tag, {this.photo});
}

const _letters = [
  _Letter('Khách đặt lần đầu', 'Cốt bánh ngon lắm, ai cũng khen.', [
    'Cốt bánh ngon lắm á shoppp',
    'Ai cũng khen',
    'Lần đầu e đặt gấp bên shop nma rất ưngggggg',
  ], 'KHÁCH ĐẶT LẦN ĐẦU'),
  _Letter('Bánh sinh nhật cho bé', 'Sinh nhật năm nào, bé cũng chọn bánh này.', [
    'Năm nay bé nhà mình lại chọn kiểu bánh này',
    'Mình vừa nhận bánh nha shop',
    'SN năm nào, bé cũng chọn bánh này vì duy nhất 1 điều là ngon',
  ], 'BÁNH SINH NHẬT CHO BÉ'),
  _Letter('Lần nào cũng hài lòng', 'Lần nào đặt cũng hài lòng.', [
    'Shop oi bánh kem hqua quá ngon lun, lần nào đặt bánh bên shop e cũng hài lòng ♥',
  ], 'LẦN NÀO CŨNG HÀI LÒNG'),
  _Letter('Khách quen ba năm', 'Đặt bánh ở tiệm đã ba năm nay.', [
    'Bánh bên tiệm thì quá ngon rồi. Mình đặt bánh bên tiệm cũng tầm 3 năm nay rồi',
  ], 'KHÁCH QUEN · 3 NĂM'),
  _Letter('Ăn trễ vẫn ngon', 'Để hôm sau mới ăn, vẫn ngon bất ngờ.', [
    'bánh hổm e k ăn liền dc tới g e mới ăn',
    'nma nó ngonn quá',
    'e k nghĩ nó ngon tới z tr oi hâhhahaaha',
  ], 'ĂN TRỄ VẪN NGON'),
  _Letter('Nhận bánh nguyên vẹn', 'Nhận bánh nguyên vẹn, đẹp ưng cái bụng.', [
    'Mình nhận bánh rồi ạ. Nguyên vẹn',
    'Mà đẹp quá ưng cái bụng',
  ], 'NHẬN BÁNH NGUYÊN VẸN'),
];

class NgotCustomerLetters extends StatelessWidget {
  const NgotCustomerLetters({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final mobile = w < 900;
    final phone = w < 640;
    final wide = w >= 1000;
    final cols = wide ? 3 : 2;

    final header = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('KHÁCH CỦA NGỌT', style: NB.mono(11.5, NB.berry)),
      SizedBox(height: mobile ? 12 : 14),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Những lời khách ', style: NB.serif(mobile ? 38 : 56, color: NB.wine, weight: FontWeight.w600, height: 1.1)),
        TextSpan(
            text: 'gửi lại cho Ngọt',
            style: NB.serif(mobile ? 38 : 56, color: const Color(0xFFA8834F), weight: FontWeight.w500, style: FontStyle.italic, height: 1.1)),
      ])),
    ]);

    final lead = Row(children: [
      Flexible(
        child: Text('Mỗi tin nhắn sau ngày nhận bánh, Ngọt đều giữ lại.',
            style: NB.serif(mobile ? 22 : 28, color: NB.wine, weight: FontWeight.w500, style: FontStyle.italic, height: 1.3)),
      ),
      if (wide) ...[const SizedBox(width: 24), Expanded(child: Container(height: 1, color: _hair))],
    ]);

    Widget cell(int i, {bool first = false, bool lastCol = false, bool lastRow = false}) => Container(
          padding: EdgeInsets.fromLTRB(first ? 0 : (mobile ? 14 : 24), mobile ? 16 : 22, mobile ? 14 : 24, mobile ? 18 : 24),
          decoration: BoxDecoration(
            border: Border(
              right: lastCol ? BorderSide.none : const BorderSide(color: _hair),
              bottom: lastRow ? BorderSide.none : const BorderSide(color: _hair),
            ),
          ),
          child: _LetterCell(letter: _letters[i], mobile: mobile),
        );

    final grid = phone
        ? const _PhoneDeck()
        : Column(children: [
            for (int r = 0; r < (6 / cols).ceil(); r++)
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (int c = 0; c < cols; c++)
                    Expanded(
                      child: r * cols + c < 6
                          ? cell(r * cols + c, first: c == 0, lastCol: c == cols - 1, lastRow: r == (6 / cols).ceil() - 1)
                          : const SizedBox(),
                    ),
                ]),
              ),
          ]);

    final signature = Column(crossAxisAlignment: wide ? CrossAxisAlignment.end : CrossAxisAlignment.center, children: [
      Text('Cảm ơn khách đã thương Ngọt.',
          textAlign: wide ? TextAlign.right : TextAlign.center, style: NB.serif(mobile ? 28 : 36, color: const Color(0xFFA8834F), weight: FontWeight.w500, style: FontStyle.italic, height: 1.2)),
      const SizedBox(height: 8),
      Text('— KHÁCH CỦA NGỌT', style: NB.mono(10.5, NB.rose)),
    ]);
    final note = Text(
      'Tin nhắn giữ nguyên văn. Ngọt đã ẩn tên, ảnh đại diện của khách và tên bé trên bánh.',
      style: NB.sans(mobile ? 13.5 : 14.5, color: NB.body, height: 1.75),
    );
    final closing = Container(
      padding: EdgeInsets.only(top: mobile ? 22 : 30),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _hair))),
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: 8, child: Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: note))),
              const SizedBox(width: 36),
              Expanded(flex: 4, child: signature),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [note, SizedBox(height: mobile ? 20 : 26), signature]),
    );

    return NbContainer(
      padding: EdgeInsets.only(top: mobile ? 48 : 80, bottom: mobile ? 28 : 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        header,
        SizedBox(height: mobile ? 28 : 40),
        lead,
        SizedBox(height: mobile ? 8 : 10),
        grid,
        SizedBox(height: mobile ? 26 : 34),
        closing,
      ]),
    );
  }
}

class _LetterCell extends StatelessWidget {
  final _Letter letter;
  final bool mobile;
  const _LetterCell({required this.letter, required this.mobile});

  @override
  Widget build(BuildContext context) {
    final l = letter;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.title, style: NB.serif(mobile ? 28 : 32, color: const Color(0xFFA8834F), weight: FontWeight.w500, style: FontStyle.italic, height: 1.2)),
      const SizedBox(height: 6),
      Text('“${l.quote}”',
          style: NB.serif(mobile ? 19 : 21, color: NB.wine, weight: FontWeight.w500, style: FontStyle.italic, height: 1.45)),
      const SizedBox(height: 14),
      if (l.photo != null) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: mobile ? 120 : 140,
            width: double.infinity,
            child: Image.asset(l.photo!, fit: BoxFit.cover, alignment: const Alignment(0, -.15)),
          ),
        ),
        const SizedBox(height: 10),
      ],
      // NGOT_CHAT_BUBBLES_V3 — tin nhắn nguyên văn, vẽ lại kiểu Messenger cho sắc nét.
      Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEFE6DC)),
          boxShadow: const [BoxShadow(color: Color(0x0D3A2620), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (int i = 0; i < l.bubbles.length; i++) ...[
            if (i > 0) const SizedBox(height: 3),
            _ChatBubble(l.bubbles[i], first: i == 0, last: i == l.bubbles.length - 1, mobile: mobile),
          ],
        ]),
      ),
    ]);
  }
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool first, last, mobile;
  const _ChatBubble(this.text, {required this.first, required this.last, required this.mobile});

  @override
  Widget build(BuildContext context) {
    const big = Radius.circular(18), small = Radius.circular(5);
    final heart = text.endsWith('♥');
    final body = heart ? text.substring(0, text.length - 1).trimRight() : text;
    final style = NB.sans(mobile ? 14 : 14.5, color: const Color(0xFF050505), height: 1.35);
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F2),
        borderRadius: BorderRadius.only(
          topRight: big, bottomRight: big,
          topLeft: first ? big : small, bottomLeft: last ? big : small,
        ),
      ),
      child: Text.rich(TextSpan(style: style, children: [
        TextSpan(text: body),
        if (heart) ...[
          const TextSpan(text: ' '),
          const WidgetSpan(alignment: PlaceholderAlignment.middle, child: Icon(Icons.favorite, size: 17, color: Color(0xFFE8263F))),
        ],
      ])),
    );
  }
}

// Điện thoại: vuốt ngang từng ô, giữ đường kẻ mảnh trên dưới.
class _PhoneDeck extends StatefulWidget {
  const _PhoneDeck();
  @override
  State<_PhoneDeck> createState() => _PhoneDeckState();
}

class _PhoneDeckState extends State<_PhoneDeck> {
  final _ctrl = PageController(viewportFraction: .88);
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          height: 470,
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: _hair), bottom: BorderSide(color: _hair))),
          child: PageView.builder(
            controller: _ctrl,
            padEnds: false,
            itemCount: _letters.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Container(
              padding: const EdgeInsets.fromLTRB(0, 18, 16, 16),
              margin: const EdgeInsets.only(right: 14),
              decoration: const BoxDecoration(border: Border(right: BorderSide(color: _hair))),
              child: _LetterCell(letter: _letters[i], mobile: true),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int i = 0; i < _letters.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _page ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(color: i == _page ? NB.berry : const Color(0xFFE7D8CC), borderRadius: BorderRadius.circular(6)),
            ),
        ]),
      ]);
}
