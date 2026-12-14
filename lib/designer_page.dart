// NGOT_DESIGNER_V1 — trang thiết kế bánh riêng (giao diện burgundy).
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/contact_service.dart';
import 'services/ngot_reference_picker_stub.dart'
    if (dart.library.html) 'services/ngot_reference_picker_web.dart';
import 'widgets/ngot_navbar.dart';
import 'widgets/ngot_burgundy.dart';

const _bg = Color(0xFFFBF7F2);
const _wine = Color(0xFF3A2620);
const _wineDeep = Color(0xFF2A1C16);
const _berry = Color(0xFFA8834F);
const _ink = Color(0xFF3A2620);
const _soft = Color(0xB33A2620);
const _blush = Color(0xFFE7D8CC);
const _pale = Color(0xFFFFF8F5);
const _line = Color(0xFFE7D8CC);
const _accentDeep = Color(0xFF8A6A3B); // NGOT_DESIGNER_TONE_V2

const Map<String, Color> _palette = {
  'Trắng kem': Color(0xFFF5EBDD),
  'Hồng pastel': Color(0xFFF4BAA9),
  'Xanh pastel': Color(0xFFA7C9D9),
  'Tím lavender': Color(0xFFC5B2DA),
  'Vàng kem': Color(0xFFF3DB96),
  'Xanh mint': Color(0xFFA9D5BF),
  'Chocolate': Color(0xFF805943),
};

const List<String> _stepNames = [
  'Màu kem',
  'Kích thước',
  'Tầng bánh',
  'Nhân bánh',
  'Trang trí',
  'Lời chúc',
];

const List<List<String>> _choices = [
  ['Trắng kem', 'Hồng pastel', 'Xanh pastel', 'Tím lavender', 'Vàng kem', 'Xanh mint', 'Chocolate', 'Khác'],
  ['12 cm', '14 cm', '16 cm', '18 cm', '20 cm', '24 cm', 'Tùy chỉnh'],
  ['1 tầng', '2 tầng', '3 tầng'], // NGOT_TIERS_V1
  ['Dâu', 'Nho', 'Khóm', 'Việt quất'],
  ['Dâu tây', 'Việt quất', 'Hoa kem', 'Nơ', 'Ngọc trai', 'Vàng trang trí', 'Nến', 'Nhân vật 3D', 'Khác'],
];

const List<String> _otherLabels = [
  'Nhập màu kem bạn muốn',
  'Nhập kích thước (đường kính)',
  '',
  '',
  'Nhập trang trí bạn muốn',
];

class DesignerPage extends StatefulWidget {
  const DesignerPage({super.key});

  @override
  State<DesignerPage> createState() => _DesignerPageState();
}

class _DesignerPageState extends State<DesignerPage> {
  int step = 0;
  String color = 'Trắng kem';
  String size = '16 cm';
  String tier = '1 tầng';
  String filling = 'Dâu';
  final Set<String> tops = {'Dâu tây', 'Việt quất'};
  final TextEditingController message = TextEditingController(text: 'Happy Birthday');
  final List<TextEditingController> others =
      List.generate(5, (_) => TextEditingController());
  final List<String> photos = [];
  DateTime? date;
  String? slot; // NGOT_PICKUP_SLOT_V2
  bool picking = false;
  bool sent = false;
  String error = '';
  final ScrollController _pageScroll = ScrollController(); // NGOT_SCROLL_TOP_V1

  @override
  void dispose() {
    _pageScroll.dispose();
    message.dispose();
    for (final c in others) {
      c.dispose();
    }
    super.dispose();
  }

  String _value(int i) {
    switch (i) {
      case 0:
        return color;
      case 1:
        return size;
      case 2:
        return tier;
      default:
        return filling;
    }
  }

  void _setValue(int i, String v) {
    setState(() {
      if (i == 0) color = v;
      if (i == 1) size = v;
      if (i == 2) tier = v;
      if (i == 3) filling = v;
    });
  }

  bool _isOther(int i, String v) => i == 1 ? v == 'Tùy chỉnh' : v == 'Khác';

  String _shown(int i) {
    final v = _value(i);
    if (_isOther(i, v)) {
      final t = others[i].text.trim();
      return t.isEmpty ? '$v (chưa nhập)' : t;
    }
    return v;
  }

  String get _topsText {
    if (tops.isEmpty) return 'Theo mẫu / cần tư vấn';
    return tops.map((t) {
      if (t != 'Khác') return t;
      final x = others[4].text.trim();
      return x.isEmpty ? 'Khác (chưa nhập)' : x;
    }).join(', ');
  }

  String get _timeText => slot ?? 'Chưa chọn';

  Widget _pickerTheme(BuildContext context, Widget? child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _berry,
            onPrimary: Colors.white,
            surface: Color(0xFFFFF8F5),
            onSurface: _ink,
            secondary: _accentDeep,
          ),
          textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: _accentDeep)),
          datePickerTheme: const DatePickerThemeData(
            backgroundColor: Color(0xFFFFF8F5),
            headerBackgroundColor: Color(0xFFF4E8E2),
            headerForegroundColor: _ink,
          ),
        ),
        child: child!,
      );

  Future<void> pickTime() async {
    // NGOT_PICKUP_TIME_V4: đồng hồ xoay 12 giờ, giờ và phút tách riêng, có AM/PM.
    TimeOfDay init = const TimeOfDay(hour: 10, minute: 0);
    final s = slot;
    if (s != null) {
      final h = int.parse(s.substring(0, 2)) % 12 + (s.endsWith('PM') ? 12 : 0);
      init = TimeOfDay(hour: h, minute: int.parse(s.substring(3, 5)));
    }
    final t = await showTimePicker(
      context: context,
      initialTime: init,
      initialEntryMode: TimePickerEntryMode.dialOnly,
      orientation: Orientation.landscape,
      helpText: 'GIỜ NHẬN BÁNH',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
      builder: (c, child) {
        final mq = MediaQuery.of(c);
        const need = 600.0;
        final sw = mq.size.width;
        final scale = sw < need ? sw / need : 1.0;
        Widget dlg = MediaQuery(
        data: mq.copyWith(
          alwaysUse24HourFormat: false,
          size: scale < 1 ? Size(need, mq.size.height / scale) : mq.size,
        ),
        child: Theme(
          data: Theme.of(c).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _berry,
              onPrimary: Colors.white,
              surface: Color(0xFFFFFDFA),
              onSurface: _ink,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: const Color(0xFFFFFDFA),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              helpTextStyle: const TextStyle(fontSize: 12, letterSpacing: 1.6, fontWeight: FontWeight.w600, color: _accentDeep),
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: _line),
              ),
              hourMinuteColor: WidgetStateColor.resolveWith(
                  (st) => st.contains(WidgetState.selected) ? _berry : _bg),
              hourMinuteTextColor: WidgetStateColor.resolveWith(
                  (st) => st.contains(WidgetState.selected) ? Colors.white : _ink),
              hourMinuteTextStyle: const TextStyle(fontSize: 46, fontWeight: FontWeight.w500),
              dayPeriodShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              dayPeriodBorderSide: const BorderSide(color: _line),
              dayPeriodColor: WidgetStateColor.resolveWith(
                  (st) => st.contains(WidgetState.selected) ? _accentDeep : Colors.white),
              dayPeriodTextColor: WidgetStateColor.resolveWith(
                  (st) => st.contains(WidgetState.selected) ? Colors.white : _soft),
              dayPeriodTextStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 1),
              dialBackgroundColor: _bg,
              dialHandColor: _berry,
              dialTextColor: WidgetStateColor.resolveWith(
                  (st) => st.contains(WidgetState.selected) ? Colors.white : _ink),
              dialTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              entryModeIconColor: _accentDeep,
              cancelButtonStyle: TextButton.styleFrom(foregroundColor: _accentDeep),
              confirmButtonStyle: FilledButton.styleFrom(
                backgroundColor: _accentDeep,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
          child: child!,
        ),
      );
        if (scale < 1) {
          dlg = SizedBox(
            width: sw,
            height: mq.size.height,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(width: need, height: mq.size.height / scale, child: dlg),
            ),
          );
        }
        return dlg;
      },
    );
    if (t == null || !mounted) return;
    final h12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    String two(int v) => v.toString().padLeft(2, '0');
    setState(() => slot = '${two(h12)}:${two(t.minute)} ${t.period == DayPeriod.pm ? 'PM' : 'AM'}');
  }

  String get _dateText => date == null
      ? 'Chưa chọn'
      : '${date!.day}/${date!.month}/${date!.year}';

  List<MapEntry<String, String>> get summary => [
        MapEntry('Màu kem', _shown(0)),
        MapEntry('Kích thước', _shown(1)),
        MapEntry('Tầng bánh', _shown(2)),
        MapEntry('Nhân bánh', _shown(3)),
        MapEntry('Trang trí', _topsText),
        MapEntry('Lời chúc', message.text.trim().isEmpty ? 'Chưa nhập' : message.text.trim()),
        MapEntry('Ngày nhận', _dateText),
        MapEntry('Giờ nhận', _timeText),
        MapEntry('Ảnh tham khảo', photos.isEmpty ? 'Chưa có' : '${photos.length} ảnh (gửi trong khung chat)'),
      ];

  String get requestText =>
      'YÊU CẦU THIẾT KẾ BÁNH – Ngọt CUSTOM CAKE\n' +
      summary.map((e) => '${e.key}: ${e.value}').join('\n');

  Future<void> copyRequest() async {
    try {
      await Clipboard.setData(ClipboardData(text: requestText));
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã sao chép yêu cầu thiết kế. Dán vào khung chat để gửi Ngọt.')),
    );
  }

  Future<void> sendRequest() async {
    try {
      await Clipboard.setData(ClipboardData(text: requestText));
    } catch (_) {}
    if (!mounted) return;
    setState(() => sent = true);
    await ContactService.openMessenger(context);
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 730)),
      helpText: 'NGÀY NHẬN BÁNH',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
      builder: _pickerTheme,
    );
    if (d != null && mounted) {
      setState(() => date = d);
    }
  }

  Future<void> pickPhotos() async {
    setState(() {
      picking = true;
      error = '';
    });
    try {
      final v = await pickReferencePhotos(6 - photos.length);
      if (mounted) setState(() => photos.addAll(v));
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  void nav(int i) {
    if (i == 3) {
      ContactService.openMessenger(context);
      return;
    }
    Navigator.pop(context, i == 2 ? null : ['home', 'about', 'collection', 'contact', 'policy'][i]);
  }

  // ---------------------------------------------------------------
  // Giao diện
  // ---------------------------------------------------------------

  // NGOT_BURGUNDY_V2 — hero theo BDesigner: navbar trong suốt + tiêu đề gradient.
  Widget hero(bool mobile) {
    final w = MediaQuery.sizeOf(context).width;
    final title = NB.display(mobile ? 44 : w < 1100 ? 68 : 88, color: NB.petal, spacing: -2, height: 1);
    return NbHeroBackground(
      child: Column(children: [
        NgotNavbar(activeIndex: 2, transparent: true, onNavigate: nav),
        NbContainer(
          padding: EdgeInsets.only(top: mobile ? 16 : 30, bottom: mobile ? 56 : 64),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 44, height: 1, color: NB.pinkLine),
              const SizedBox(width: 14),
              Text('THIẾT KẾ RIÊNG CHO BẠN', style: NB.mono(12, NB.pinkLine)),
            ]),
            const SizedBox(height: 20),
            Text.rich(TextSpan(children: [
              TextSpan(text: 'Tự tay thiết kế ', style: title),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: NbGradientText('chiếc bánh',
                    style: title.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                    gradient: const LinearGradient(colors: [_berry, _berry])),
              ),
            ])),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'Chọn màu kem, kích thước, nhân và trang trí. Ngọt sẽ liên hệ xác nhận thiết kế và báo giá.',
                style: NB.sans(16, color: _soft, weight: FontWeight.w300, height: 1.7),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget previewPanel(bool mobile) => Container(
        padding: EdgeInsets.all(mobile ? 18 : 36),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF8F5), Color(0xFFFBF7F2), Color(0xFFF3EADF)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('BẢN XEM TRƯỚC',
                  style: GoogleFonts.ibmPlexMono(fontSize: 11, letterSpacing: 2, color: NB.pinkLine)),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                  painter: _DesignCake(
                    base: _palette[color] ?? _palette['Trắng kem']!,
                    size: size,
                    tiers: int.tryParse(tier[0]) ?? 1,
                    tops: tops,
                    message: message.text.trim(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Hình minh họa màu và trang trí, không phải ảnh bánh thành phẩm.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: NB.pinkLine),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE7D8CC)),
              ),
              child: Column(
                children: [
                  for (final r in summary)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 104,
                            child: Text(r.key, style: const TextStyle(fontSize: 13, color: NB.pinkLine)),
                          ),
                          Expanded(
                            child: Text(r.value, style: const TextStyle(fontSize: 13.5, height: 1.4, color: _ink)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget stepTabs() => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (int i = 0; i < _stepNames.length; i++)
            ChoiceChip(
              showCheckmark: false,
              selected: step == i,
              onSelected: (_) => setState(() => step = i),
              selectedColor: _berry,
              backgroundColor: _bg,
              side: const BorderSide(color: _line),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              label: Text(
                '0${i + 1}  ${_stepNames[i]}',
                style: TextStyle(color: step == i ? Colors.white : _ink, fontSize: 13.5),
              ),
            ),
        ],
      );

  Widget choiceChip(String label, bool on, VoidCallback tap, {Color? swatch}) => InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: on ? _berry : _line, width: on ? 2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (swatch != null) ...[
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: swatch,
                    shape: BoxShape.circle,
                    border: Border.all(color: _berry),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Text(label, style: const TextStyle(fontSize: 14.5, color: _ink)),
            ],
          ),
        ),
      );

  Widget options() {
    if (step == 5) {
      return TextField(
        controller: message,
        onChanged: (_) => setState(() {}),
        maxLength: 40,
        style: const TextStyle(fontSize: 15, color: _ink),
        decoration: _fieldDecoration('Nội dung ghi trên bánh'),
      );
    }
    final list = _choices[step];
    final currentOther = step == 4 ? tops.contains('Khác') : _isOther(step, _value(step));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final l in list)
              choiceChip(
                l,
                step == 4 ? tops.contains(l) : _value(step) == l,
                () {
                  if (step == 4) {
                    setState(() {
                      if (!tops.add(l)) tops.remove(l);
                    });
                  } else {
                    _setValue(step, l);
                  }
                },
                swatch: step == 0 ? _palette[l] : null,
              ),
          ],
        ),
        if (currentOther) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _pale,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_otherLabels[step], style: const TextStyle(fontSize: 13.5, color: _soft)),
                const SizedBox(height: 8),
                TextField(
                  controller: others[step],
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 15, color: _ink),
                  decoration: _fieldDecoration('Điền yêu cầu của bạn tại đây...'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE7D8CC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE7D8CC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _berry, width: 1.5),
        ),
      );

  Widget pickButton(IconData icon, String label, VoidCallback onTap, bool on) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          backgroundColor: on ? _bg : Colors.white,
          side: BorderSide(color: on ? _berry : _line, width: on ? 1.5 : 1),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: on ? _berry : _accentDeep),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      );

  Widget photoBox() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _pale,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Ảnh mẫu tham khảo',
                        style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: _ink)),
                    const SizedBox(height: 4),
                    const Text('Tải lên tối đa 6 ảnh bánh bạn thích (PNG, JPG, WEBP, 2 MB/ảnh).',
                        style: TextStyle(fontSize: 12.5, color: _soft)),
                  ],
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentDeep,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: picking || photos.length >= 6 ? null : pickPhotos,
                  icon: const Icon(Icons.add),
                  label: Text(picking ? 'Đang chọn ảnh...' : 'Chọn ảnh'),
                ),
              ],
            ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (int i = 0; i < photos.length; i++)
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              base64Decode(photos[i].split(',').last),
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            right: 4,
                            top: 4,
                            child: InkWell(
                              onTap: () => setState(() => photos.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 13,
                                backgroundColor: _accentDeep,
                                child: Icon(Icons.close, size: 15, color: _pale),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (error.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(error, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ],
          ],
        ),
      );

  Widget formPanel(bool mobile) => Container(
        color: Colors.white,
        padding: EdgeInsets.all(mobile ? 18 : 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('THIẾT KẾ RIÊNG',
                style: GoogleFonts.ibmPlexMono(fontSize: 11, letterSpacing: 2, color: _accentDeep)),
            const SizedBox(height: 12),
            Text('Thiết kế chiếc bánh của riêng bạn',
                style: GoogleFonts.playfairDisplay(
                    fontSize: mobile ? 28 : 38, height: 1.1, fontWeight: FontWeight.w700, color: _wine)),
            const SizedBox(height: 10),
            const Text('Mỗi chiếc bánh, một câu chuyện riêng. Hãy lựa chọn thiết kế phù hợp với bạn.',
                style: TextStyle(fontSize: 14.5, height: 1.7, color: _soft)),
            const SizedBox(height: 24),
            stepTabs(),
            const SizedBox(height: 20),
            options(),
            const SizedBox(height: 22),
            const Divider(color: _line),
            const SizedBox(height: 12),
            const Text('Ngày & giờ nhận bánh', style: TextStyle(fontSize: 13.5, color: _soft)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(flex: 3, child: pickButton(Icons.calendar_today_outlined, date == null ? 'Chọn ngày nhận' : _dateText, pickDate, date != null)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: pickButton(Icons.schedule_outlined, slot ?? 'Chọn giờ', pickTime, slot != null)),
            ]),
            const SizedBox(height: 18),
            photoBox(),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(color: _line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Chi phí thiết kế',
                      style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w600, color: _ink)),
                  const Text('Liên hệ báo giá', style: TextStyle(color: _berry, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: mobile ? double.infinity : 230,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentDeep,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: sendRequest,
                    child: const Text('Gửi yêu cầu đặt bánh'),
                  ),
                ),
                SizedBox(
                  width: mobile ? double.infinity : 230,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accentDeep,
                      side: const BorderSide(color: _berry),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: copyRequest,
                    child: const Text('Sao chép yêu cầu thiết kế'),
                  ),
                ),
                SizedBox(
                  width: mobile ? double.infinity : 230,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _blush,
                      foregroundColor: _ink,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => ContactService.openMessenger(context),
                    child: const Text('Liên hệ qua Messenger'),
                  ),
                ),
              ],
            ),
            if (sent) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _pale,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _berry),
                ),
                child: const Text(
                  '✓ Yêu cầu thiết kế đã được sao chép và Messenger của Ngọt đã mở. Chỉ cần dán (Ctrl+V) và gửi, kèm các ảnh tham khảo của bạn.',
                  style: TextStyle(fontSize: 14, height: 1.6, color: _wine),
                ),
              ),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 900;
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(mobile ? 28 : 40),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _line),
        ),
        child: mobile
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [previewPanel(true), formPanel(true)])
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 10, child: previewPanel(false)),
                    Expanded(flex: 12, child: formPanel(false)),
                  ],
                ),
              ),
      ),
    );
    return Scaffold(
      backgroundColor: _bg,
      floatingActionButton: NbScrollTopButton(controller: _pageScroll), // NGOT_SCROLL_TOP_V1
      body: SingleChildScrollView(
        controller: _pageScroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hero(mobile),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(mobile ? 14 : width * .05, 0, mobile ? 14 : width * .05, 90),
                  child: Transform.translate(
                    offset: const Offset(0, -28),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(mobile ? 28 : 40),
                        boxShadow: const [BoxShadow(color: Color(0x268A6A3B), blurRadius: 90, offset: Offset(0, 40))],
                      ),
                      child: card,
                    ),
                  ),
                ),
              ),
            ),
            NbFooter(onNavigate: nav),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// Hình minh họa bánh
// -------------------------------------------------------------------
class _DesignCake extends CustomPainter {
  // NGOT_CAKE_ART_V1: bản xem trước vẽ có khối, ánh sáng, viền kem và đế sứ.
  final Color base;
  final String size;
  final int tiers;
  final Set<String> tops;
  final String message;
  _DesignCake({required this.base, required this.size, this.tiers = 1, required this.tops, required this.message});

  static const Map<String, double> _widths = {
    '12 cm': 150,
    '14 cm': 162,
    '16 cm': 176,
    '18 cm': 188,
    '20 cm': 200,
    '24 cm': 218,
  };

  static Color _lift(Color c, double t) {
    int f(double v) => (v * 255 + (255 - v * 255) * t).round().clamp(0, 255);
    return Color.fromARGB(255, f(c.r), f(c.g), f(c.b));
  }

  static Color _dark(Color c, double k) {
    int f(double v) => (v * 255 * k).round().clamp(0, 255);
    return Color.fromARGB(255, f(c.r), f(c.g), f(c.b));
  }

  Paint _lin(Rect r, List<Color> cs, {List<double>? stops, Alignment begin = Alignment.centerLeft, Alignment end = Alignment.centerRight}) =>
      Paint()..shader = LinearGradient(begin: begin, end: end, colors: cs, stops: stops).createShader(r);

  Paint _rad(Offset c, double r, List<Color> cs, {Alignment center = Alignment.center, List<double>? stops}) => Paint()
    ..shader = RadialGradient(center: center, colors: cs, stops: stops).createShader(Rect.fromCircle(center: c, radius: r));

  Offset _onEllipse(double cx, double cy, double w, double ry, double a) =>
      Offset(cx + w / 2 * math.cos(a), cy + ry * math.sin(a));

  // ---------- Khung nền ----------
  void _backdrop(Canvas c) {
    final arch = Path()
      ..moveTo(48, 312)
      ..lineTo(48, 132)
      ..arcToPoint(const Offset(272, 132), radius: const Radius.circular(112))
      ..lineTo(272, 312);
    c.drawPath(arch, _lin(const Rect.fromLTWH(48, 20, 224, 292), const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter));
    c.drawPath(
        arch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = const Color(0x55A8834F));
    c.drawCircle(const Offset(160, 190), 120, _rad(const Offset(160, 190), 120, const [Color(0x66FFFFFF), Color(0x00FFFFFF)]));
    for (final s in const [Offset(70, 92), Offset(252, 70), Offset(262, 196), Offset(60, 210), Offset(214, 40)]) {
      _sparkle(c, s, s.dx > 200 && s.dy < 80 ? 5.5 : 3.6);
    }
  }

  void _sparkle(Canvas c, Offset o, double r) {
    final p = Path()
      ..moveTo(o.dx, o.dy - r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
    c.drawPath(p, Paint()..color = const Color(0xAAC9A66B));
  }

  // ---------- Đế bánh sứ ----------
  void _stand(Canvas c, double pw, double ph) {
    c.drawOval(Rect.fromCenter(center: Offset(160, 270 + ph / 2), width: pw * .9, height: 16),
        Paint()
          ..color = const Color(0x303A2620)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    final plate = Rect.fromCenter(center: const Offset(160, 264), width: pw, height: ph);
    c.drawOval(plate.translate(0, 6), _lin(plate, const [Color(0xFFDCD1C5), Color(0xFFF4EEE7), Color(0xFFD5C9BC)]));
    c.drawOval(plate.translate(0, 6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = const Color(0xAAA8834F));
    c.drawOval(plate, _lin(plate, const [Color(0xFFF6F1EB), Color(0xFFFFFFFF), Color(0xFFEFE7DE)], begin: Alignment.topLeft, end: Alignment.bottomRight));
    c.drawOval(plate,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(0xCCB8935A));
  }

  // ---------- Một tầng bánh ----------
  void _tier(Canvas c, double cx, double by, double w, double h, {required bool top, required bool drip}) {
    final ry = w * .15;
    final ty = by - h;
    final l = cx - w / 2, r = cx + w / 2;
    final light = _lift(base, .45);
    final deep = _dark(base, .80);

    // bóng đổ xuống tầng/đĩa bên dưới
    c.drawOval(Rect.fromCenter(center: Offset(cx, by + 3), width: w * 1.06, height: ry * 2.2),
        Paint()
          ..color = const Color(0x263A2620)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));

    final body = Path()
      ..moveTo(l, ty)
      ..lineTo(l, by)
      ..arcTo(Rect.fromCenter(center: Offset(cx, by), width: w, height: ry * 2), math.pi, -math.pi, false)
      ..lineTo(r, ty)
      ..close();
    final br = Rect.fromLTRB(l, ty, r, by + ry);
    c.drawPath(body, _lin(br, [deep, base, light, base, _dark(base, .74)], stops: const [0, .22, .42, .72, 1]));
    // ánh viền sáng mép phải và bóng nhẹ phía dưới
    c.drawPath(body, _lin(br, [const Color(0x00000000), _dark(base, .6).withValues(alpha: .18)], begin: Alignment.center, end: Alignment.bottomCenter));

    // kem chảy
    if (drip) {
      const lens = [.42, .26, .55, .34, .62, .3, .48, .22, .58, .36, .44, .28];
      final darkBase = base.computeLuminance() < .25;
      final dc = darkBase ? _dark(base, .72) : _lift(base, .62);
      final dp = Paint()..color = dc;
      final ds = Paint()
        ..color = _dark(base, .72).withValues(alpha: darkBase ? .0 : .38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
      final hl = Paint()..color = Colors.white.withValues(alpha: .35);
      final k = (w / 16).floor();
      for (int i = 0; i <= k; i++) {
        final a = math.pi * (.04 + .92 * i / k);
        final p = _onEllipse(cx, ty, w, ry, a);
        final len = h * lens[i % lens.length] * (0.55 + .45 * math.sin(a));
        final dw = 7.0 + (i % 3);
        final rr = RRect.fromRectAndRadius(Rect.fromLTWH(p.dx - dw / 2, p.dy - 4, dw, len), Radius.circular(dw / 2));
        final bulb = Offset(p.dx, p.dy - 4 + len - dw / 2);
        c.drawRRect(rr.shift(const Offset(.8, 1.6)), ds);
        c.drawCircle(bulb.translate(.8, 1.6), dw / 2 + .9, ds);
        c.drawRRect(rr, dp);
        c.drawCircle(bulb, dw / 2 + .9, dp);
        if (a > .9 && a < 2.0) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(p.dx - dw / 2 + 1.6, p.dy + 2, 1.6, len * .55), const Radius.circular(1)), hl);
        }
      }
      // dải kem chảy dọc mép
      final band = Path()..addArc(Rect.fromCenter(center: Offset(cx, ty), width: w, height: ry * 2), 0, math.pi);
      c.drawPath(
          band,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..color = dc);
    }

    // mặt bánh
    final topR = Rect.fromCenter(center: Offset(cx, ty), width: w, height: ry * 2);
    c.drawOval(topR, _rad(Offset(cx - w * .12, ty - ry * .2), w * .6, [_lift(base, .62), _lift(base, .3), base]));
    if (drip) c.drawOval(topR, _rad(Offset(cx, ty), w * .55, [_dark(base, .92).withValues(alpha: .0), _dark(base, .9).withValues(alpha: .55)], stops: const [.72, 1]));

    // viền kem bắt bông ở mép mặt bánh
    final n = (w / 9.5).floor();
    for (int i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      final front = math.sin(a) > 0;
      if (front && top) continue; // phía trước vẽ sau đồ trang trí
      _shell(c, _onEllipse(cx, ty, w, ry, a), front ? 5.2 : 4.2, light);
    }

    // hạt kem chân bánh
    final m = (w / 9).floor();
    for (int i = 0; i <= m; i++) {
      final a = math.pi * i / m;
      _bead(c, _onEllipse(cx, by, w, ry, a), 4.6, light);
    }
  }

  void _frontShells(Canvas c, double cx, double ty, double w) {
    final ry = w * .15;
    final n = (w / 9.5).floor();
    final light = _lift(base, .45);
    for (int i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      if (math.sin(a) > 0) _shell(c, _onEllipse(cx, ty, w, ry, a), 5.2, light);
    }
  }

  void _shell(Canvas c, Offset o, double r, Color light) {
    c.drawCircle(o.translate(0, 1.2), r, Paint()..color = _dark(base, .82).withValues(alpha: .55));
    c.drawCircle(o, r, _rad(o, r, [_lift(base, .7), light, base], center: const Alignment(-.4, -.5)));
    c.drawArc(Rect.fromCircle(center: o, radius: r * .55), math.pi * 1.1, math.pi * .9, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9
          ..color = _dark(base, .78).withValues(alpha: .45));
  }

  void _bead(Canvas c, Offset o, double r, Color light) {
    c.drawCircle(o.translate(0, 1.4), r, Paint()..color = _dark(base, .7).withValues(alpha: .35));
    c.drawCircle(o, r, _rad(o, r, [_lift(base, .75), light, _dark(base, .92)], center: const Alignment(-.35, -.45)));
  }

  // ---------- Đồ trang trí ----------
  void _strawberry(Canvas c, Offset o, double s) {
    final p = Path()
      ..moveTo(o.dx, o.dy + s * 1.15)
      ..cubicTo(o.dx - s * 1.25, o.dy + s * .35, o.dx - s * .95, o.dy - s * .85, o.dx, o.dy - s * .7)
      ..cubicTo(o.dx + s * .95, o.dy - s * .85, o.dx + s * 1.25, o.dy + s * .35, o.dx, o.dy + s * 1.15)
      ..close();
    c.drawPath(p.shift(const Offset(1.5, 2)), Paint()
      ..color = const Color(0x333A2620)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    c.drawPath(p, _rad(o.translate(-s * .35, -s * .3), s * 1.6, const [Color(0xFFF2777A), Color(0xFFD23C46), Color(0xFF9E2232)]));
    final dimple = Paint()..color = const Color(0x55801828);
    final seed = Paint()..color = const Color(0xFFF7E3A0);
    for (final d in const [Offset(-.45, -.1), Offset(.1, -.25), Offset(.5, .05), Offset(-.2, .35), Offset(.3, .5), Offset(-.05, .8), Offset(-.55, .3), Offset(.15, .15), Offset(-.25, -.35), Offset(.45, -.3)]) {
      final q = o.translate(d.dx * s, d.dy * s);
      c.drawOval(Rect.fromCenter(center: q, width: 1.9, height: 2.4), dimple);
      c.drawOval(Rect.fromCenter(center: q.translate(0, -.3), width: 1.0, height: 1.5), seed);
    }
    c.drawPath(p, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = const Color(0x40FFFFFF));
    final leaf = Paint()..color = const Color(0xFF4F8B47);
    for (final a in const [-2.4, -1.9, -1.57, -1.25, -.75]) {
      final tip = o.translate(math.cos(a) * s * .95, -s * .62 + math.sin(a) * s * .45);
      final lp = Path()
        ..moveTo(o.dx - 2, o.dy - s * .62)
        ..quadraticBezierTo((o.dx + tip.dx) / 2 - 2, (o.dy - s * .62 + tip.dy) / 2 - 2, tip.dx, tip.dy)
        ..quadraticBezierTo((o.dx + tip.dx) / 2 + 2, (o.dy - s * .62 + tip.dy) / 2 + 2, o.dx + 2, o.dy - s * .62)
        ..close();
      c.drawPath(lp, leaf);
    }
    c.drawOval(Rect.fromCenter(center: o.translate(-s * .38, -s * .15), width: s * .35, height: s * .55), Paint()..color = const Color(0x55FFFFFF));
  }

  void _blueberry(Canvas c, Offset o, double r) {
    c.drawCircle(o.translate(1, 1.6), r, Paint()
      ..color = const Color(0x333A2620)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5));
    c.drawCircle(o, r, _rad(o, r, const [Color(0xFF7D8FB8), Color(0xFF3E4C70), Color(0xFF242C45)], center: const Alignment(-.4, -.45)));
    c.drawCircle(o, r, Paint()..color = const Color(0x18FFFFFF));
    final crown = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9
      ..color = const Color(0xFF1C2236);
    c.drawCircle(o.translate(r * .1, -r * .35), r * .28, crown);
    c.drawCircle(o.translate(-r * .38, -r * .42), r * .22, Paint()..color = const Color(0x88FFFFFF));
  }

  // Hoa kem bắt xoáy (piped rose): nền tròn có khối + đường xoáy cánh hoa.
  void _rosette(Canvas c, Offset o, double r, Color petal) {
    c.drawOval(Rect.fromCenter(center: o.translate(.8, r * .55), width: r * 2.1, height: r * .9), Paint()
      ..color = _dark(petal, .55).withValues(alpha: .32)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2));
    c.drawCircle(o, r, _rad(o, r * 1.1, [_lift(petal, .55), petal, _dark(petal, .86)], center: const Alignment(-.35, -.5)));
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _dark(petal, .72).withValues(alpha: .75);
    final shine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: .45);
    const turns = 2.6;
    final path = Path(), hi = Path();
    for (int i = 0; i <= 80; i++) {
      final u = i / 80;
      final ang = u * turns * 2 * math.pi - 1.2;
      final rr = r * (.12 + .8 * u);
      final pt = o.translate(math.cos(ang) * rr, math.sin(ang) * rr * .92);
      final ph = o.translate(math.cos(ang) * (rr - r * .1), math.sin(ang) * (rr - r * .1) * .92 - .4);
      if (i == 0) { path.moveTo(pt.dx, pt.dy); hi.moveTo(ph.dx, ph.dy); } else { path.lineTo(pt.dx, pt.dy); hi.lineTo(ph.dx, ph.dy); }
    }
    groove.strokeWidth = math.max(.8, r * .11);
    shine.strokeWidth = math.max(.5, r * .07);
    c.drawPath(path, groove);
    c.drawPath(hi, shine);
  }

  // Lá bạc hà nhỏ điểm xuyết.
  void _mint(Canvas c, Offset o, double s, double rot) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(rot);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(s * .55, -s * .45, s * 1.25, 0)
      ..quadraticBezierTo(s * .55, s * .45, 0, 0)
      ..close();
    c.drawPath(leaf, _lin(Rect.fromLTWH(0, -s * .5, s * 1.25, s), const [Color(0xFF9DBB86), Color(0xFF5E8A52), Color(0xFF41683C)],
        begin: Alignment.topLeft, end: Alignment.bottomRight));
    c.drawLine(Offset(s * .1, 0), Offset(s * 1.05, 0), Paint()
      ..color = const Color(0x88E8F2D8)
      ..strokeWidth = .6);
    c.restore();
  }

  // Ngọc trai / bi đường có ánh phản chiếu.
  void _pearl(Canvas c, Offset o, double r) {
    c.drawCircle(o.translate(.5, r * .7), r * .95, Paint()
      ..color = const Color(0x303A2620)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .9));
    c.drawCircle(o, r, _rad(o, r * 1.15, const [Color(0xFFFFFFFF), Color(0xFFF5EEE4), Color(0xFFCFC0AE)], center: const Alignment(-.4, -.5)));
    c.drawCircle(o.translate(-r * .38, -r * .4), r * .26, Paint()..color = const Color(0xEEFFFFFF));
    c.drawArc(Rect.fromCircle(center: o, radius: r * .78), .3, 1.6, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .18
      ..color = const Color(0x40E9CFA6));
  }

  // Vàng lá: mảnh lá vàng xếp nếp, mép răng cưa, có vệt sáng.
  void _goldLeaf(Canvas c, Offset o, double s, double rot) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(rot);
    final rnd = math.Random((s * 1000).round());
    final p = Path();
    const k = 11;
    for (int i = 0; i < k; i++) {
      final a = 2 * math.pi * i / k;
      final rr = s * (.62 + rnd.nextDouble() * .5);
      final pt = Offset(math.cos(a) * rr, math.sin(a) * rr * .8);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    c.drawPath(p, _lin(Rect.fromCircle(center: Offset.zero, radius: s), const [Color(0xFFFFF1C2), Color(0xFFE2B85A), Color(0xFFB88A33), Color(0xFFF4D68A)],
        stops: const [0, .4, .75, 1], begin: Alignment.topLeft, end: Alignment.bottomRight));
    final crease = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .55
      ..color = const Color(0x99FFF6D8);
    c.drawLine(Offset(-s * .5, -s * .2), Offset(s * .35, s * .25), crease);
    c.drawLine(Offset(-s * .1, -s * .45), Offset(s * .2, s * .05), crease);
    c.restore();
  }

  // Nến thon cao: thân ngà, sọc xoắn vàng mảnh, khoen vàng chân nến, lửa có lõi sáng.
  void _candle(Canvas c, Offset bottom, double h) {
    const w = 4.6;
    final rect = Rect.fromLTWH(bottom.dx - w / 2, bottom.dy - h, w, h);
    c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2.2)),
        _lin(rect, const [Color(0xFFE9DCC6), Color(0xFFFFFCF5), Color(0xFFF3E9DA), Color(0xFFD8C6A8)], stops: const [0, .35, .6, 1]));
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2.2)));
    final twist = Paint()
      ..color = const Color(0x99C9A15C)
      ..strokeWidth = .8;
    for (double y = bottom.dy - h - 6; y < bottom.dy + 6; y += 5.5) {
      c.drawLine(Offset(rect.left - 1, y + 4), Offset(rect.right + 1, y), twist);
    }
    c.restore();
    final ring = Rect.fromCenter(center: Offset(bottom.dx, bottom.dy - 1.2), width: w + 3.2, height: 3.2);
    c.drawRRect(RRect.fromRectAndRadius(ring, const Radius.circular(1.6)), _lin(ring, const [Color(0xFFB8893C), Color(0xFFF6DD9A), Color(0xFFB8893C)]));
    final f = Offset(bottom.dx, bottom.dy - h - 7);
    c.drawCircle(f, 15, _rad(f, 15, const [Color(0x55FFD98A), Color(0x00FFD98A)]));
    final flame = Path()
      ..moveTo(f.dx, f.dy - 8.5)
      ..cubicTo(f.dx + 4.6, f.dy - 2, f.dx + 3.4, f.dy + 5, f.dx, f.dy + 5.5)
      ..cubicTo(f.dx - 3.4, f.dy + 5, f.dx - 4.6, f.dy - 2, f.dx, f.dy - 8.5);
    c.drawPath(flame, _lin(Rect.fromLTWH(f.dx - 5, f.dy - 9, 10, 15), const [Color(0xFFFFF8D8), Color(0xFFFFC65C), Color(0xFFF28A3C)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter));
    c.drawOval(Rect.fromCenter(center: f.translate(0, 2.2), width: 2.6, height: 4.4), Paint()..color = const Color(0xCCFFFFFF));
    c.drawLine(Offset(f.dx, f.dy + 5.5), Offset(f.dx, f.dy + 7.5), Paint()
      ..color = const Color(0xFF3A2620)
      ..strokeWidth = .9);
  }

  void _bow(Canvas c, Offset o, double s) {
    const ribbon = Color(0xFFD98A86);
    final dark = _dark(ribbon, .78);
    for (final side in const [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(o.dx, o.dy)
        ..cubicTo(o.dx + side * s * 1.4, o.dy - s * 1.1, o.dx + side * s * 1.9, o.dy + s * .2, o.dx, o.dy + s * .1)
        ..close();
      c.drawPath(loop, _lin(Rect.fromCircle(center: o, radius: s * 2), [_lift(ribbon, .25), ribbon, dark],
          begin: side < 0 ? Alignment.centerRight : Alignment.centerLeft, end: side < 0 ? Alignment.centerLeft : Alignment.centerRight));
      final tail = Path()
        ..moveTo(o.dx, o.dy + 2)
        ..quadraticBezierTo(o.dx + side * s * .5, o.dy + s * .9, o.dx + side * s * .9, o.dy + s * 1.55)
        ..lineTo(o.dx + side * s * .45, o.dy + s * 1.45)
        ..quadraticBezierTo(o.dx + side * s * .25, o.dy + s * .8, o.dx, o.dy + 2);
      c.drawPath(tail, Paint()..color = dark);
    }
    for (final side in const [-1.0, 1.0]) {
      final sheen = Path()
        ..moveTo(o.dx + side * s * .25, o.dy - s * .12)
        ..quadraticBezierTo(o.dx + side * s * .9, o.dy - s * .62, o.dx + side * s * 1.25, o.dy - s * .25);
      c.drawPath(sheen, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s * .12
        ..color = Colors.white.withValues(alpha: .45));
    }
    final knot = Rect.fromCenter(center: o, width: s * .55, height: s * .6);
    c.drawRRect(RRect.fromRectAndRadius(knot, Radius.circular(s * .2)), _lin(knot, [dark, _lift(ribbon, .2), dark]));
  }

  void _bear(Canvas c, Offset o, double s) {
    const fur = Color(0xFFC89B6D);
    final shade = _dark(fur, .8);
    c.drawOval(Rect.fromCenter(center: o.translate(0, s * 1.05), width: s * 2.2, height: s * .5), Paint()
      ..color = const Color(0x333A2620)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    final bodyR = Rect.fromCenter(center: o.translate(0, s * .45), width: s * 1.7, height: s * 1.4);
    c.drawOval(bodyR, _rad(bodyR.center, s, [_lift(fur, .2), fur, shade], center: const Alignment(-.3, -.4)));
    for (final d in const [-1.0, 1.0]) {
      c.drawCircle(o.translate(d * s * .62, -s * .78), s * .3, Paint()..color = shade);
      c.drawCircle(o.translate(d * s * .62, -s * .78), s * .15, Paint()..color = const Color(0xFFF0C9B4));
    }
    final head = Rect.fromCenter(center: o.translate(0, -s * .35), width: s * 1.5, height: s * 1.3);
    c.drawOval(head, _rad(head.center, s, [_lift(fur, .25), fur, shade], center: const Alignment(-.3, -.45)));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -s * .12), width: s * .62, height: s * .45), Paint()..color = const Color(0xFFF2DEC2));
    final ink = Paint()..color = const Color(0xFF3A2620);
    c.drawCircle(o.translate(-s * .28, -s * .45), s * .08, ink);
    c.drawCircle(o.translate(s * .28, -s * .45), s * .08, ink);
    c.drawOval(Rect.fromCenter(center: o.translate(0, -s * .2), width: s * .18, height: s * .12), ink);
    c.drawCircle(o.translate(-s * .45, -s * .22), s * .1, Paint()..color = const Color(0x55F08080));
    c.drawCircle(o.translate(s * .45, -s * .22), s * .1, Paint()..color = const Color(0x55F08080));
  }

  @override
  void paint(Canvas canvas, Size s) {
    canvas.save();
    canvas.scale(s.width / 320, s.height / 320);
    _backdrop(canvas);

    final n = tiers.clamp(1, 3);
    final wb = _widths[size] ?? 176;
    final ws = [wb, wb * .74, wb * .52].sublist(0, n);
    final hs = (n == 1 ? [104.0] : n == 2 ? [84.0, 72.0] : [70.0, 62.0, 54.0]);
    final extra = (tops.contains('Nến') ? 56.0 : 30.0) + ws.last * .15;
    final totalH = hs.fold<double>(0, (a, b) => a + b) + extra;
    final sc = math.min(1.0, math.min(206 / totalH, 236 / wb));

    final cw = wb * sc;
    _stand(canvas, math.min(304, cw * 1.16 + 30), cw * .3 + 18);

    canvas.save();
    canvas.translate(160, 262);
    canvas.scale(sc);
    canvas.translate(-160, -262);

    const cx = 160.0;
    double by = 262;
    final bottoms = <double>[];
    for (int i = 0; i < n; i++) {
      bottoms.add(by);
      _tier(canvas, cx, by, ws[i], hs[i], top: i == n - 1, drip: i == n - 1);
      by -= hs[i];
    }
    final tw = ws.last, ty = by, tr = tw * .15;
    final topBy = bottoms.last;

    // Ngọc trai: chuỗi ngọc vắt ngang thân tầng trên cùng
    if (tops.contains('Ngọc trai')) {
      // một chuỗi ngọc vắt võng, hạt lớn dần về giữa
      const k = 21;
      for (int i = 0; i <= k; i++) {
        final u = i / k;
        final a = math.pi * (.06 + .88 * u);
        final p = _onEllipse(cx, topBy - hs.last * .3, tw * .995, tr, math.pi - a);
        _pearl(canvas, p.translate(0, math.sin(u * math.pi) * hs.last * .12), 1.9 + 1.2 * math.sin(u * math.pi));
      }
    }
    // Nơ + ruy băng quanh thân
    if (tops.contains('Nơ')) {
      final y1 = topBy - 16, y2 = topBy - 8;
      final band = Path()
        ..addArc(Rect.fromCenter(center: Offset(cx, y1), width: tw * 1.005, height: tr * 2), 0, math.pi)
        ..arcTo(Rect.fromCenter(center: Offset(cx, y2), width: tw * 1.005, height: tr * 2), math.pi, -math.pi, false)
        ..close();
      canvas.drawPath(band, _lin(Rect.fromLTWH(cx - tw / 2, y1, tw, tr * 2), const [Color(0xFFB9706D), Color(0xFFE6A29C), Color(0xFFB9706D)]));
      _bow(canvas, Offset(cx - tw * .26, topBy - 12 + tr * .95), 11);
    }
    // Vàng lá
    // vàng lá rắc thân chỉ khi tầng trên không mang lời chúc (bánh nhiều tầng)
    if (tops.contains('Vàng trang trí') && n > 1) {
      final rnd = math.Random(7);
      for (int i = 0; i < 9; i++) {
        final x = cx + tw * (.12 + rnd.nextDouble() * .3);
        final y = ty + tr + 6 + rnd.nextDouble() * hs.last * .55;
        _goldLeaf(canvas, Offset(x, y), 2.4 + rnd.nextDouble() * 3.2, rnd.nextDouble() * 3);
      }
      final dust = Paint()..color = const Color(0xCCD9AE4E);
      for (int i = 0; i < 14; i++) {
        canvas.drawCircle(Offset(cx + tw * (.05 + rnd.nextDouble() * .4), ty + tr + rnd.nextDouble() * hs.last * .7), .8 + rnd.nextDouble(), dust);
      }
    }

    // Đồ trên mặt bánh — NGOT_CAKE_TOPPER_V2: xếp thành vòng cung phía sau mặt bánh
    // (kiểu bánh tiệm cao cấp), chừa khoảng trống phía trước; vẽ từ xa đến gần.
    final items = <(double, void Function())>[];
    void at(double u, double v, void Function(Offset) f) {
      final o = Offset(cx + u * tw * .4, ty + v * tr * .72);
      items.add((o.dy, () => f(o)));
    }

    final hasFruit = tops.contains('Dâu tây') || tops.contains('Việt quất') || tops.contains('Hoa kem');
    if (hasFruit) {
      for (final m in const [(-.95, -.05, -2.6), (-.35, -1.0, -1.9), (.55, -.95, -.9), (.98, -.2, -.3)]) {
        at(m.$1, m.$2, (o) => _mint(canvas, o, 7.5, m.$3));
      }
    }
    if (tops.contains('Hoa kem')) {
      for (final p in const [(-.68, -.55, 9.0), (.12, -.95, 10.0), (.82, -.45, 8.0)]) {
        at(p.$1, p.$2, (o) => _rosette(canvas, o.translate(0, -4), p.$3, const Color(0xFFF2C4CB)));
      }
    }
    if (tops.contains('Dâu tây')) {
      for (final p in const [(-.86, -.12, 10.0), (-.28, -.88, 10.5), (.55, -.78, 9.5)]) {
        at(p.$1, p.$2, (o) => _strawberry(canvas, o.translate(0, -7), p.$3));
      }
    }
    if (tops.contains('Việt quất')) {
      for (final p in const [(-.52, -.32), (-.05, -.62), (.32, -.58), (.72, -.18), (-.72, .1), (.95, -.62), (-.1, -1.02)]) {
        at(p.$1, p.$2, (o) => _blueberry(canvas, o.translate(0, -3), 5.0));
      }
    }
    if (tops.contains('Ngọc trai')) {
      for (final p in const [(-.4, -.2, 2.6), (-.18, -.35, 2.0), (.05, -.3, 2.8), (.3, -.25, 2.1), (.5, -.08, 2.5), (-.6, .05, 2.0), (.2, -.12, 1.6)]) {
        at(p.$1, p.$2, (o) => _pearl(canvas, o.translate(0, -2), p.$3));
      }
    }
    if (tops.contains('Vàng trang trí')) {
      for (final p in const [(-.45, -.62, 4.2, .4), (.38, -.42, 3.4, 1.7), (.75, -.75, 3.0, 2.6), (-.85, -.4, 2.8, 1.1), (.0, -.45, 2.4, 2.2)]) {
        at(p.$1, p.$2, (o) => _goldLeaf(canvas, o.translate(0, -5), p.$3, p.$4));
      }
    }
    if (tops.contains('Nến')) {
      at(-.18, .1, (o) => _candle(canvas, o, 40));
      at(.1, .32, (o) => _candle(canvas, o, 32));
    }
    if (tops.contains('Nhân vật 3D')) {
      at(.5, .3, (o) => _bear(canvas, o.translate(0, -16), 13));
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final it in items) {
      it.$2();
    }
    _frontShells(canvas, cx, ty, tw);

    // Lời chúc: căn giữa thân tầng dưới cùng, tự thu nhỏ cho vừa.
    if (message.isNotEmpty) {
      final text = message.length > 26 ? message.substring(0, 26) : message;
      final w0 = ws[0];
      final h0 = hs[0];
      final y0 = bottoms[0] - h0 * (n == 1 ? .46 : .5) + w0 * .15 * .55;
      final color = base.computeLuminance() < .25 ? const Color(0xFFF4E8E2) : const Color(0xFF7A5A2E);
      double fs = 30;
      late TextPainter tp;
      while (true) {
        tp = TextPainter(
          text: TextSpan(text: text, style: GoogleFonts.pinyonScript(fontSize: fs, color: color, height: 1)),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          maxLines: 1,
        )..layout();
        if (tp.width <= w0 * .78 || fs <= 12) break;
        fs -= 1;
      }
      // chữ kem: bóng mềm phía dưới rồi tới nét chữ, không gạch chân
      final shadowTp = TextPainter(
        text: TextSpan(text: text, style: GoogleFonts.pinyonScript(fontSize: fs, height: 1,
            foreground: Paint()..color = (base.computeLuminance() < .25 ? Colors.black : _dark(base, .62)).withValues(alpha: .35)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1))),
        textDirection: TextDirection.ltr, maxLines: 1)..layout();
      shadowTp.paint(canvas, Offset(cx - tp.width / 2 + .5, y0 - tp.height / 2 + 1.1));
      tp.paint(canvas, Offset(cx - tp.width / 2, y0 - tp.height / 2));
    }

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DesignCake old) => true;
}
