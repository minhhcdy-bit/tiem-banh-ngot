// NGOT_CMS_IMAGE_V1
// NGOT_BURGUNDY_V1 — thanh điều hướng burgundy: logo trắng, menu dạng viên thuốc, nút hotline.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/contact_service.dart';
import '../services/ngot_cms.dart';
import 'ngot_burgundy.dart';

class NgotNavbar extends StatelessWidget {
  /// 0 trang chủ · 1 về NGỌT · 2 bộ sưu tập · 3 liên hệ · 4 chính sách
  final int activeIndex;
  final ValueChanged<int> onNavigate;

  /// true: đặt chồng lên nền hero burgundy (không tự vẽ nền).
  final bool transparent;

  const NgotNavbar({super.key, required this.activeIndex, required this.onNavigate, this.transparent = false});

  static const double mobileHeight = 76.0;
  static const double desktopHeight = 96.0;
  static const double breakpoint = 960.0;
  static double heightFor(double width) => width < breakpoint ? mobileHeight : desktopHeight;

  // Giữ để tương thích với mã cũ.
  static const brown = NB.ink;
  static const gold = NB.berry;
  static const ivory = NB.bg;
  static const blush = Color(0xFFE7D8CC);

  static const menuItems = ['Trang chủ', 'Về Ngọt', 'Bộ sưu tập', 'Chính sách', 'Liên hệ'];
  static const menuIndexes = [0, 1, 2, 4, 3];
  static const menuIcons = [Icons.home_outlined, Icons.favorite_border_rounded, Icons.cake_outlined, Icons.verified_user_outlined, Icons.chat_bubble_outline_rounded];

  void handleNavigation(BuildContext context, int index) {
    if (index == 3) {
      ContactService.openMessenger(context);
      return;
    }
    onNavigate(index);
  }

  static Future<void> callHotline() async {
    final phone = NgotCms.value('contact.phone', '0911 398 999').split(RegExp(r'[–\-\n]')).first.replaceAll(RegExp(r'[^0-9+]'), '');
    try { await launchUrl(Uri.parse('tel:$phone')); } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < breakpoint;
    final logo = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: () => handleNavigation(context, 0), child: NbLogo(height: mobile ? 66 : 90)), // NGOT_LOGO_HD_V1
    );
    final bar = SizedBox(
      height: heightFor(width),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: NB.maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: NB.pad(width)),
            child: mobile ? Row(children: [
              logo,
              const Spacer(),
                // NGOT_MOBILE_MENU_V2 — menu dạng thẻ bo tròn, có biểu tượng, mục đang xem được tô nổi.
                PopupMenuButton<int>(
                  color: NB.cream,
                  tooltip: 'Menu',
                  elevation: 10,
                  shadowColor: const Color(0x668A6A3B),
                  surfaceTintColor: Colors.transparent,
                  offset: const Offset(0, 54),
                  constraints: const BoxConstraints(minWidth: 230, maxWidth: 260),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: NB.line)),
                  onSelected: (i) => handleNavigation(context, i),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: const Color(0x8CFFFFFF), shape: BoxShape.circle, border: Border.all(color: NB.line)),
                    child: const Icon(Icons.menu_rounded, color: NB.petal, size: 24),
                  ),
                  itemBuilder: (_) => [
                    for (int k = 0; k < menuItems.length; k++)
                      PopupMenuItem<int>(
                        value: menuIndexes[k],
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: _MenuRow(label: menuItems[k], icon: menuIcons[k], active: menuIndexes[k] == activeIndex),
                      ),
                  ],
                ),
            ])
            // NGOT_NAV_CENTER_V1 — máy tính: logo bên trái, thanh menu nằm chính giữa.
            : Stack(alignment: Alignment.center, children: [
              Align(alignment: Alignment.centerLeft, child: logo),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: const Color(0x8CFFFFFF), border: Border.all(color: NB.line)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (int k = 0; k < menuItems.length; k++)
                    _NavPill(label: menuItems[k], active: menuIndexes[k] == activeIndex, onTap: () => handleNavigation(context, menuIndexes[k])),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    if (transparent) return Material(type: MaterialType.transparency, child: bar);
    return Material(
      color: NB.wineDeep,
      child: Container(
        decoration: const BoxDecoration(gradient: NB.heroGradient),
        child: bar,
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  const _MenuRow({required this.label, required this.icon, required this.active});
  @override
  Widget build(BuildContext context) => Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0x80E7D8CC) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: active ? NB.berry : const Color(0x33B79A7E), shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: active ? NB.cream : NB.wine),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: NB.sans(14.5, color: active ? NB.wine : NB.petal, weight: active ? FontWeight.w600 : FontWeight.w400, height: 1.2)),
          ),
          if (active) Container(width: 6, height: 6, decoration: const BoxDecoration(color: NB.berry, shape: BoxShape.circle)),
        ]),
      );
}

class _NavPill extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavPill({required this.label, required this.active, required this.onTap});
  @override
  State<_NavPill> createState() => _NavPillState();
}

class _NavPillState extends State<_NavPill> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: widget.active ? NB.berry : (hover ? const Color(0x99FFFFFF) : Colors.transparent),
            ),
            child: Text(widget.label,
                style: NB.sans(13.5, color: widget.active ? NB.cream : NB.petal, weight: widget.active ? FontWeight.w500 : FontWeight.w400, height: 1.2)),
          ),
        ),
      );
}
