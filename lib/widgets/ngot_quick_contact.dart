// NGOT_QUICK_CONTACT_V1 — thanh "Gọi / Nhắn Messenger" cố định ở đáy, chỉ hiện trên điện thoại.
import 'package:flutter/material.dart';

import '../services/contact_service.dart';
import 'ngot_burgundy.dart';
import 'ngot_navbar.dart';

class NbQuickContactBar extends StatelessWidget {
  const NbQuickContactBar({super.key});

  /// Trả về thanh khi màn hình là điện thoại (< 600px), ngược lại null.
  static Widget? forWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? const NbQuickContactBar() : null;

  @override
  Widget build(BuildContext context) {
    Widget button({required IconData icon, required String label, required bool filled, required VoidCallback onTap}) => Expanded(
          child: Material(
            color: filled ? NB.berry : const Color(0xB3FFFFFF),
            shape: StadiumBorder(side: filled ? BorderSide.none : const BorderSide(color: NB.berry)),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: SizedBox(
                height: 46,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(icon, size: 19, color: filled ? NB.cream : NB.berry),
                  const SizedBox(width: 8),
                  Text(label, style: NB.sans(14.5, color: filled ? NB.cream : NB.berry, weight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xF2F4E8E2),
        border: Border(top: BorderSide(color: NB.line)),
        boxShadow: [BoxShadow(color: Color(0x268A6A3B), blurRadius: 18, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(children: [
            button(icon: Icons.call_outlined, label: 'Gọi ngay', filled: false, onTap: NgotNavbar.callHotline),
            const SizedBox(width: 10),
            button(icon: Icons.chat_bubble_outline_rounded, label: 'Nhắn Messenger', filled: true, onTap: () => ContactService.openMessenger(context)),
          ]),
        ),
      ),
    );
  }
}
