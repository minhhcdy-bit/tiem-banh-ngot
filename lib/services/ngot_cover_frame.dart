import 'package:flutter/material.dart';

double ngotCoverPosition(Object? value) => value is num && value.isFinite
    ? value.toDouble().clamp(-1.0, 1.0).toDouble() : 0.0;
double ngotCoverZoom(Object? value) => value is num && value.isFinite
    ? value.toDouble().clamp(1.0, 3.0).toDouble() : 1.0;

/// The same crop calculation is used in the editor and the public catalogue.
/// Zoom is relative to the minimum scale required to fill the frame.
class NgotCoverFrame extends StatelessWidget {
  const NgotCoverFrame({super.key, required this.x, required this.y,
    required this.zoom, required this.image});
  final double x, y, zoom;
  final Widget Function(Alignment alignment) image;

  @override
  Widget build(BuildContext context) {
    final focus = Alignment(ngotCoverPosition(x), ngotCoverPosition(y));
    final scale = ngotCoverZoom(zoom);
    return ClipRect(child: LayoutBuilder(builder: (context, bounds) {
      final w = bounds.maxWidth;
      final h = bounds.maxHeight;
      if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) {
        return const SizedBox.shrink();
      }
      // A larger cover box stays anchored at the selected edge/focal region.
      // Aligning the overflow box to the same focus selects the same normalized
      // region even when the image and frame aspect ratios differ.
      return OverflowBox(
        alignment: focus,
        minWidth: w * scale, maxWidth: w * scale,
        minHeight: h * scale, maxHeight: h * scale,
        child: image(focus),
      );
    }));
  }
}
