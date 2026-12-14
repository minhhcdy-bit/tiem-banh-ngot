import 'package:flutter/material.dart';

// Preview only: no global CMS mutation and no token in the customer app.
class NgotVisualScope extends InheritedWidget {
  final Map<String,String> content, media;
  final void Function(String) editText, editMedia;
  final void Function(int) navigate;
  const NgotVisualScope({super.key, required this.content, required this.media,
    required this.editText, required this.editMedia, required this.navigate, required super.child});
  static NgotVisualScope? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<NgotVisualScope>();
  @override bool updateShouldNotify(NgotVisualScope oldWidget) => true;
  Widget target(Widget child, VoidCallback edit) => MouseRegion(cursor: SystemMouseCursors.click,
    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: edit, child: child));
}
