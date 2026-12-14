// NGOT_LOOP_VIDEO_V1 — video nền tự phát, tắt tiếng, lặp lại; phủ kín khung (cắt mép thừa).
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/ngot_media.dart';

class NbLoopVideo extends StatefulWidget {
  final String asset;
  final String fallbackImage;
  final Alignment alignment;
  const NbLoopVideo({super.key, required this.asset, required this.fallbackImage, this.alignment = Alignment.center});
  @override
  State<NbLoopVideo> createState() => _NbLoopVideoState();
}

class _NbLoopVideoState extends State<NbLoopVideo> {
  late final VideoPlayerController _c;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final src = NgotMedia.resolve(widget.asset);
    _c = src.startsWith('http') ? VideoPlayerController.networkUrl(Uri.parse(src)) : VideoPlayerController.asset(src);
    _init();
  }

  Future<void> _init() async {
    try {
      await _c.initialize();
      await _c.setVolume(0);
      await _c.setLooping(true);
      if (!mounted) return;
      setState(() => _ready = true);
      try { await _c.play(); } catch (_) {}
    } catch (_) {}
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poster = NgotMedia.image(widget.fallbackImage, fit: BoxFit.cover, alignment: widget.alignment);
    final playing = _ready && !_c.value.hasError;
    // NGOT_LOOP_VIDEO_V2 — khi video đã chạy thì bỏ ảnh nền (tránh viền tối lộ ở mép
    // khung bo góc) và phóng video 3% để tràn qua mép cắt.
    return Stack(fit: StackFit.expand, children: [
      if (!playing) poster,
      if (playing)
        ClipRect(
          child: Transform.scale(
            scale: 1.03,
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: widget.alignment,
              child: SizedBox(width: _c.value.size.width, height: _c.value.size.height, child: VideoPlayer(_c)),
            ),
          ),
        ),
    ]);
  }
}
