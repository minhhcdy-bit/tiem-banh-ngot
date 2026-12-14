// NGOT_POLICY_PAGE_V1 — trang Chính sách khách hàng riêng (tách khỏi Trang chủ và Về NGỌT).
// Nội dung lấy từ policyBlocks (đồng bộ với trình sửa chính sách trong Admin).
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import 'services/contact_service.dart';
import 'services/ngot_cms.dart';
import 'services/ngot_policy_blocks.dart';
import 'services/ngot_visual_scope.dart';
import 'widgets/ngot_burgundy.dart';
import 'widgets/ngot_navbar.dart';
import 'widgets/ngot_quick_contact.dart';

/// Thứ tự hiển thị theo hành trình đặt bánh: thanh toán → giao hàng → bảo quản → nhận hàng → giờ mở cửa.
const _order = [4, 1, 5, 2, 0, 3];

class PolicyPage extends StatefulWidget {
  final int initial;
  const PolicyPage({super.key, this.initial = 4});
  @override
  State<PolicyPage> createState() => _PolicyPageState();
}

class _PolicyPageState extends State<PolicyPage> {
  final _scroll = ScrollController();
  final _panelKey = GlobalKey();
  late int sel = widget.initial;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _navigate(int index) {
    final preview = NgotVisualScope.of(context);
    if (preview != null) { preview.navigate(index); return; }
    if (index == 4) {
      if (_scroll.hasClients) _scroll.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
      return;
    }
    Navigator.pop(context, ['home', 'about', 'collection', 'contact', 'policy'][index]);
  }

  void _select(int i) {
    if (i == sel) return;
    setState(() => sel = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _panelKey.currentContext;
      if (c == null || !_scroll.hasClients) return;
      final box = c.findRenderObject() as RenderBox?;
      if (box == null) return;
      // Chỉ cuộn khi đầu khung nội dung đã trôi khỏi màn hình.
      if (box.localToGlobal(Offset.zero).dy < 0) {
        Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut, alignment: 0.02);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final wide = w >= 980;
    final mobile = w < 760;
    return Scaffold(
      backgroundColor: NB.bg,
      floatingActionButton: NbScrollTopButton(controller: _scroll),
      bottomNavigationBar: NbQuickContactBar.forWidth(context),
      body: SingleChildScrollView(
        controller: _scroll,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          NbHeroBackground(
            child: Column(children: [
              NgotNavbar(activeIndex: 4, transparent: true, onNavigate: _navigate),
              NbContainer(
                padding: EdgeInsets.only(top: mobile ? 18 : 40, bottom: mobile ? 36 : 64),
                child: _Header(mobile: mobile),
              ),
            ]),
          ),
          NbContainer(
            padding: EdgeInsets.only(top: mobile ? 24 : 56, bottom: mobile ? 40 : 80),
            child: ValueListenableBuilder<Map<String, String>>(
              valueListenable: NgotCms.changes,
              builder: (context, values, _) {
                final v = NgotVisualScope.of(context)?.content ?? values;
                final panel = KeyedSubtree(key: _panelKey, child: _PolicyPanel(index: sel, values: v, onSelect: _select));
                if (wide) {
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 300, child: _SideTabs(sel: sel, onSelect: _select)),
                    const SizedBox(width: 32),
                    Expanded(child: panel),
                  ]);
                }
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _ChipTabs(sel: sel, onSelect: _select),
                  const SizedBox(height: 18),
                  panel,
                ]);
              },
            ),
          ),
          NbFooter(onNavigate: _navigate),
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool mobile;
  const _Header({required this.mobile});
  @override
  Widget build(BuildContext context) {
    final title = NB.display(mobile ? 34 : 64, color: NB.petal, spacing: mobile ? -1 : -2, height: 1.05);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 44, height: 1, color: NB.pinkLine),
        const SizedBox(width: 14),
        Flexible(child: Text('CHÍNH SÁCH KHÁCH HÀNG', style: NB.mono(12, NB.pinkLine))),
      ]),
      const SizedBox(height: 20),
      Text(mobile ? 'Trân trọng\ntừng chiếc bánh,' : 'Trân trọng từng chiếc bánh,', style: title),
      NbGradientText('gửi trọn niềm tin.', style: title.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600), gradient: NB.lightGradient),
      const SizedBox(height: 18),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Text(
          'Mọi điều khách cần biết khi đặt bánh tại Ngọt: thanh toán, giao hàng, bảo quản bánh, nhận hàng và thời gian hoạt động.',
          style: NB.sans(mobile ? 14.5 : 16.5, color: NB.pinkText, height: 1.7),
        ),
      ),
      SizedBox(height: mobile ? 18 : 26),
      // Ba điều khách hỏi nhiều nhất, đọc lướt là thấy.
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (i, t) in const [(Icons.account_balance_wallet_outlined, 'Cọc tối thiểu 50% cho đơn đầu'), (Icons.local_shipping_outlined, 'Freeship ≤ 5 km từ 300.000đ'), (Icons.schedule_rounded, 'Nhận đặt bánh đến 17:00')])
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(color: const Color(0x8CFFFFFF), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0x408A6A3B))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(i, size: 16, color: NB.berry),
              const SizedBox(width: 8),
              Text(t, style: NB.sans(13, color: NB.ink, weight: FontWeight.w500, height: 1.2)),
            ]),
          ),
      ]),
    ]);
  }
}

/// Cột mục lục bên trái (máy tính).
class _SideTabs extends StatelessWidget {
  final int sel;
  final ValueChanged<int> onSelect;
  const _SideTabs({required this.sel, required this.onSelect});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 14), child: Text('MỤC LỤC', style: NB.mono(11, NB.label))),
        for (int k = 0; k < _order.length; k++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _Tab(no: k + 1, label: policyTabs[_order[k]], icon: _tabIcon(_order[k]), on: _order[k] == sel, onTap: () => onSelect(_order[k])),
          ),
        const SizedBox(height: 18),
        // Hỗ trợ: chính sách chưa giải đáp được thì nhắn tiệm.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cần hỗ trợ thêm?', style: NB.display(20, color: NB.ink, weight: FontWeight.w600, height: 1.2)),
            const SizedBox(height: 6),
            Text('Nhân viên tư vấn của Ngọt luôn sẵn sàng giải đáp từ 08:00 đến 19:00.', style: NB.sans(13.5, color: NB.muted, height: 1.6)),
            const SizedBox(height: 14),
            Builder(builder: (ctx) => NbButton('Nhắn Messenger →', kind: NbButtonKind.light, height: 46, hPad: 20, onTap: () => ContactService.openMessenger(ctx))),
          ]),
        ),
      ]);
}

/// Hàng mục vuốt ngang (điện thoại, máy tính bảng).
class _ChipTabs extends StatelessWidget {
  final int sel;
  final ValueChanged<int> onSelect;
  const _ChipTabs({required this.sel, required this.onSelect});
  @override
  Widget build(BuildContext context) => ShaderMask(
        shaderCallback: (r) => const LinearGradient(colors: [Colors.white, Colors.white, Color(0x00FFFFFF)], stops: [0, .86, 1]).createShader(r),
        blendMode: BlendMode.dstIn,
        child: SizedBox(
        height: 48,
        child: ListView.separated(
          padding: const EdgeInsets.only(right: 40),
          scrollDirection: Axis.horizontal,
          itemCount: _order.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, k) {
            final i = _order[k];
            final on = i == sel;
            return Material(
              color: on ? NB.berry : const Color(0xCCFFFFFF),
              shape: StadiumBorder(side: BorderSide(color: on ? NB.berry : const Color(0x40B79A7E))),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => onSelect(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_tabIcon(i), size: 17, color: on ? NB.cream : NB.berry),
                    const SizedBox(width: 8),
                    Text(policyTabs[i], style: NB.sans(14, color: on ? NB.cream : NB.body, weight: FontWeight.w500, height: 1.2)),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
      );
}

IconData _tabIcon(int i) => const [
      Icons.inventory_2_outlined, // nhận hàng
      Icons.local_shipping_outlined, // nội ô
      Icons.ac_unit_rounded, // bảo quản
      Icons.schedule_rounded, // giờ hoạt động
      Icons.account_balance_wallet_outlined, // thanh toán
      Icons.alt_route_rounded, // ngoại ô
    ][i];

class _Tab extends StatelessWidget {
  final int no;
  final String label;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;
  const _Tab({required this.no, required this.label, required this.icon, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: on ? NB.berry : const Color(0xB3FFFFFF),
              border: Border.all(color: on ? NB.berry : const Color(0x40B79A7E)),
              boxShadow: on ? const [BoxShadow(color: Color(0x338A6A3B), blurRadius: 24, offset: Offset(0, 10))] : null,
            ),
            child: Row(children: [
              Text(no.toString().padLeft(2, '0'), style: NB.mono(11, on ? NB.pinkLine : NB.berry)),
              const SizedBox(width: 12),
              Icon(icon, size: 19, color: on ? NB.cream : NB.berry),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: NB.sans(14.5, color: on ? NB.cream : NB.body, weight: FontWeight.w500, height: 1.35))),
            ]),
          ),
        ),
      );
}

/// Khung nội dung một chính sách.
class _PolicyPanel extends StatelessWidget {
  final int index;
  final Map<String, String> values;
  final ValueChanged<int> onSelect;
  const _PolicyPanel({required this.index, required this.values, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final mobile = w < 760;
    final blocks = policyBlocks(index, values);
    final intro = [for (final b in blocks) if (b['type'] == 'intro') ((b['texts'] as List?) ?? []).join(' ')].join(' ').trim();
    final pos = _order.indexOf(index);
    int n = 0;
    final children = <Widget>[];
    for (final b in blocks) {
      switch (b['type']) {
        case 'intro':
          break;
        case 'section':
          children.add(_SectionCard(block: b, number: ++n));
          break;
        case 'panel':
          children.add(_BigPanel(block: b));
          break;
        case 'text':
          children.add(_Closing(block: b));
          break;
        default:
          children.add(renderPolicyBlock(b));
      }
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(key: ValueKey(index), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${(pos + 1).toString().padLeft(2, '0')} / ${_order.length.toString().padLeft(2, '0')}', style: NB.mono(11, NB.berry)),
        const SizedBox(height: 10),
        Text(policyNames[index], style: NB.display(mobile ? 28 : 38, color: NB.ink, weight: FontWeight.w600, height: 1.15)),
        if (intro.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(intro, style: NB.sans(mobile ? 15 : 16, color: NB.muted, height: 1.7)),
          ),
        ],
        SizedBox(height: mobile ? 18 : 24),
        Container(height: 1, color: const Color(0x408A6A3B)),
        SizedBox(height: mobile ? 18 : 24),
        ...children,
        const SizedBox(height: 12),
        // Chuyển mục trước / tiếp theo.
        Row(children: [
          if (pos > 0)
            Expanded(child: _StepButton(label: policyTabs[_order[pos - 1]], back: true, onTap: () => onSelect(_order[pos - 1])))
          else
            const Spacer(),
          const SizedBox(width: 12),
          if (pos < _order.length - 1)
            Expanded(child: _StepButton(label: policyTabs[_order[pos + 1]], back: false, onTap: () => onSelect(_order[pos + 1])))
          else
            const Spacer(),
        ]),
      ]),
    );
  }
}

class _StepButton extends StatelessWidget {
  final String label;
  final bool back;
  final VoidCallback onTap;
  const _StepButton({required this.label, required this.back, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0x99FFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0x40B79A7E))),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(crossAxisAlignment: back ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
              Text(back ? '← MỤC TRƯỚC' : 'MỤC TIẾP THEO →', style: NB.mono(10, NB.berry)),
              const SizedBox(height: 4),
              Text(label, textAlign: back ? TextAlign.left : TextAlign.right, style: NB.sans(14.5, weight: FontWeight.w500, height: 1.35)),
            ]),
          ),
        ),
      );
}

List<String> _texts(Map<String, dynamic> b) => ((b['texts'] as List?) ?? []).map((e) => e.toString()).toList();

/// Một mục có số thứ tự: tiêu đề, nội dung, khung nổi bật (giá trị lớn) hoặc thẻ tài khoản.
class _SectionCard extends StatelessWidget {
  final Map<String, dynamic> block;
  final int number;
  const _SectionCard({required this.block, required this.number});

  @override
  Widget build(BuildContext context) {
    final t = _texts(block);
    String at(int i) => i < t.length ? t[i].trim() : '';
    final icon = policyIcons[block['icon']] ?? Icons.info_outline;
    final isBank = block['icon'] == 'bank' && at(2).isNotEmpty;
    final lines = at(1).split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final notes = lines.where((l) => l.startsWith('Lưu ý:')).toList();
    final body = lines.where((l) => !l.startsWith('Lưu ý:')).toList();

    return LayoutBuilder(builder: (context, c) {
      final narrow = c.maxWidth < 560;
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.fromLTRB(narrow ? 18 : 28, narrow ? 18 : 24, narrow ? 18 : 28, narrow ? 10 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x338A6A3B)),
          boxShadow: const [BoxShadow(color: Color(0x0F8A6A3B), blurRadius: 24, offset: Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              width: narrow ? 42 : 48, height: narrow ? 42 : 48, alignment: Alignment.center,
              decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, size: narrow ? 21 : 24, color: NB.berry),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('MỤC ${number.toString().padLeft(2, '0')}', style: NB.mono(10, NB.rose)),
                const SizedBox(height: 3),
                Text(at(0), style: NB.sans(narrow ? 16.5 : 18, color: NB.ink, weight: FontWeight.w700, height: 1.3)),
              ]),
            ),
          ]),
          SizedBox(height: narrow ? 14 : 18),
          for (final l in body) _Line(text: l),
          if (isBank)
            _BankCard(name: at(2), details: at(3), narrow: narrow)
          else ...[
            if (at(2).isNotEmpty) _Highlight(value: at(2), detail: at(3), narrow: narrow),
            if (at(4).isNotEmpty) _Highlight(value: at(4), detail: at(5), narrow: narrow),
          ],
          for (final l in notes) _Note(text: l),
        ]),
      );
    });
  }
}

/// Một dòng nội dung: gạch đầu dòng (in đậm phần trước dấu hai chấm), tiêu đề nhỏ, hoặc đoạn văn.
class _Line extends StatelessWidget {
  final String text;
  const _Line({required this.text});
  @override
  Widget build(BuildContext context) {
    final base = NB.sans(15, color: NB.body, height: 1.75);
    final bold = base.copyWith(color: NB.ink, fontWeight: FontWeight.w700);
    if (text.startsWith('•')) {
      final s = text.substring(1).trim();
      final c = s.indexOf(':');
      final span = c > 0 && c < 40
          ? TextSpan(children: [TextSpan(text: s.substring(0, c + 1), style: bold), TextSpan(text: s.substring(c + 1), style: base)])
          : TextSpan(text: s, style: base);
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 10, right: 10, left: 2), child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: NB.rose, shape: BoxShape.circle))),
          Expanded(child: Text.rich(span)),
        ]),
      );
    }
    final heading = text.endsWith(':') && text.length < 50;
    return Padding(
      padding: EdgeInsets.only(bottom: 8, top: heading ? 4 : 0),
      child: Text(text, style: heading ? bold : base),
    );
  }
}

/// Khung nổi bật: nhãn nhỏ + giá trị lớn + mô tả (vd. 120% · 2–8°C · FREESHIP 0đ).
class _Highlight extends StatelessWidget {
  final String value, detail;
  final bool narrow;
  const _Highlight({required this.value, required this.detail, required this.narrow});
  @override
  Widget build(BuildContext context) {
    // "Nhãn. Mô tả" → nhãn nhỏ đặt trên giá trị; "Tiêu đề\nMô tả" → tiêu đề đậm bên phải.
    String label = '', title = '', desc = detail.trim();
    if (desc.contains('\n')) {
      final i = desc.indexOf('\n');
      title = desc.substring(0, i).trim();
      desc = desc.substring(i + 1).trim();
    } else {
      final i = desc.indexOf('. ');
      if (i > 0 && i < 40) {
        label = desc.substring(0, i).trim();
        desc = desc.substring(i + 2).trim();
      }
    }
    final big = value.length <= 10;
    final left = Column(crossAxisAlignment: narrow || !big ? CrossAxisAlignment.start : CrossAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (label.isNotEmpty) ...[Text(label.toUpperCase(), style: NB.sans(11.5, color: NB.label, weight: FontWeight.w700, height: 1.3).copyWith(letterSpacing: .6)), const SizedBox(height: 4)],
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: NB.sans(big ? (narrow ? 36 : 44) : (narrow ? 20 : 24), color: NB.ink, weight: FontWeight.w800, height: 1.1))),
    ]);
    final right = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      if (title.isNotEmpty) Text(title, style: NB.sans(15, color: NB.ink, weight: FontWeight.w700, height: 1.35)),
      if (desc.isNotEmpty) Text(desc, style: NB.sans(13.5, color: NB.muted, height: 1.6).copyWith(fontStyle: title.isNotEmpty ? FontStyle.italic : null)),
    ]);
    final stacked = narrow || !big;
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(18)),
      child: stacked
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [left, if (title.isNotEmpty || desc.isNotEmpty) ...[const SizedBox(height: 8), right]])
          : IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ConstrainedBox(constraints: const BoxConstraints(minWidth: 150), child: Center(child: left)),
                Container(width: 1.5, margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 4), color: NB.rose),
                Expanded(child: Align(alignment: Alignment.centerLeft, child: right)),
              ]),
            ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  const _Note({required this.text});
  @override
  Widget build(BuildContext context) {
    final rest = text.substring('Lưu ý:'.length).trim();
    final s = NB.sans(13.5, color: NB.muted, height: 1.6).copyWith(fontStyle: FontStyle.italic);
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(14)),
      child: Text.rich(TextSpan(children: [TextSpan(text: 'Lưu ý: ', style: s.copyWith(fontWeight: FontWeight.w700, color: NB.ink)), TextSpan(text: rest, style: s)])),
    );
  }
}

/// Thẻ tài khoản ngân hàng chính thức + mã QR + nút sao chép số tài khoản.
class _BankCard extends StatelessWidget {
  final String name, details;
  final bool narrow;
  const _BankCard({required this.name, required this.details, required this.narrow});
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[('Ngân hàng', name)];
    String account = '';
    for (final l in details.split('\n')) {
      final i = l.indexOf(':');
      if (i <= 0) continue;
      final k = l.substring(0, i).trim(), v = l.substring(i + 1).trim();
      rows.add((k, v));
      if (k.toLowerCase().contains('số tài khoản')) account = v;
    }
    Uint8List? qr;
    try { qr = base64Decode(ngotPaymentQrBase64); } catch (_) {}
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      for (final r in rows) ...[
        Text(r.$1.toUpperCase(), style: NB.mono(10, NB.rose)),
        const SizedBox(height: 2),
        Text(r.$2, style: NB.sans(r.$1.toLowerCase().contains('số tài khoản') ? 24 : 16, color: NB.ink, weight: FontWeight.w700, height: 1.3)),
        const SizedBox(height: 10),
      ],
      if (account.isNotEmpty)
        Builder(builder: (ctx) => OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: NB.wine, side: const BorderSide(color: Color(0x998A6A3B)), shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: account));
            if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Đã sao chép số tài khoản')));
          },
          icon: const Icon(Icons.copy_rounded, size: 17),
          label: Text('Sao chép số tài khoản', style: NB.sans(13.5, color: NB.wine, weight: FontWeight.w600, height: 1.2)),
        )),
    ]);
    final code = qr == null
        ? const SizedBox.shrink()
        : Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 150, padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Image.memory(qr, fit: BoxFit.contain, filterQuality: FilterQuality.none, semanticLabel: 'Mã QR thanh toán'),
            ),
            const SizedBox(height: 8),
            SizedBox(width: 160, child: Text('Quét mã QR để chuyển khoản nhanh', textAlign: TextAlign.center, style: NB.sans(12, color: NB.muted, height: 1.4))),
          ]);
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(18)),
      child: narrow
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Center(child: code), const SizedBox(height: 16), info])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: info), const SizedBox(width: 16), code]),
    );
  }
}

/// Khung giờ hoạt động lớn.
class _BigPanel extends StatelessWidget {
  final Map<String, dynamic> block;
  const _BigPanel({required this.block});
  @override
  Widget build(BuildContext context) {
    final t = _texts(block);
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: mobile ? 22 : 30),
      decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(28)),
      child: Column(children: [
        if (t.length > 1 && t[1].trim().isNotEmpty) ...[Text(t[1].toUpperCase(), style: NB.mono(11, NB.label)), const SizedBox(height: 8)],
        FittedBox(fit: BoxFit.scaleDown, child: Text(t.isNotEmpty ? t[0] : '', style: NB.sans(mobile ? 46 : 72, color: NB.ink, weight: FontWeight.w800, height: 1.1))),
      ]),
    );
  }
}

/// Lời kết: câu ngắn in nghiêng lớn, câu dài trong khung nhẹ.
class _Closing extends StatelessWidget {
  final Map<String, dynamic> block;
  const _Closing({required this.block});
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final s in _texts(block).expand((e) => e.split('\n')).map((e) => e.trim()).where((e) => e.isNotEmpty))
          if (s.length > 80)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(color: const Color(0xFFF4E8E2), borderRadius: BorderRadius.circular(16)),
              child: Text(s, textAlign: TextAlign.center, style: NB.sans(13.5, color: NB.muted, height: 1.6)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(s, textAlign: TextAlign.center, style: NB.display(mobile ? 21 : 26, color: NB.wine, weight: FontWeight.w600, style: FontStyle.italic, height: 1.35)),
            ),
      ]),
    );
  }
}
