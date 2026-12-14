import 'ngot_visual_scope.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// NGOT_SNAPSHOT_V1 — bản chụp tĩnh để chia sẻ: dữ liệu đọc từ snap/*.json cạnh trang.
const ngotSnapshot = bool.fromEnvironment('NGOT_SNAPSHOT');
String get ngotApiBase {
  if (!ngotSnapshot) return const String.fromEnvironment('NGOT_API', defaultValue: 'http://localhost:3000');
  final u = Uri.base.removeFragment().resolve('.').toString();
  return u.endsWith('/') ? u.substring(0, u.length - 1) : u;
}
String ngotApiUrl(String path) => ngotSnapshot ? '$ngotApiBase/snap/${path.split('/').last}.json' : '$ngotApiBase$path';

// NGOT_CMS_V1 — public media only, never needs admin token.
class NgotMedia {
  static String get base => ngotApiBase;
  static final changes = ValueNotifier<Map<String, String>>({});
  static Timer? _timer;
  static bool _busy = false;
  static void start() {
    if (_timer != null) return;
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }
  static Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final r = await http.get(Uri.parse(ngotApiUrl('/api/public/media'))).timeout(const Duration(seconds: 5));
      if (r.statusCode != 200) return;
      final raw = jsonDecode(utf8.decode(r.bodyBytes))['replacements'] as Map;
      final next = raw.map((k,v) => MapEntry(k as String, v as String));
      final old = changes.value;
      if (old.length != next.length || next.entries.any((e) => old[e.key] != e.value)) {
        changes.value = next;
      }
    } catch (_) { /* Keep last successful state. */ }
    finally { _busy = false; }
  }
  static String resolve(String path) {
    final v = changes.value[path] ?? path;
    return v.startsWith('/media/') ? '$base$v' : v;
  }
  static Widget image(String path, {double? width, double? height, BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center, FilterQuality filterQuality = FilterQuality.medium,
    bool gaplessPlayback = false, ImageErrorWidgetBuilder? errorBuilder}) {
    Widget original() => Image.asset(path, width: width, height: height, fit: fit,
      alignment: alignment, filterQuality: filterQuality, gaplessPlayback: gaplessPlayback, errorBuilder: errorBuilder);
    Widget render(String v) {
      if(v.startsWith('/media/'))v='$base$v';
      if(v.startsWith('data:image/')) {
        try { return Image.memory(base64Decode(v.substring(v.indexOf(',')+1)),width:width,height:height,fit:fit,alignment:alignment,filterQuality:filterQuality,gaplessPlayback:gaplessPlayback,errorBuilder:(_,__,___)=>original()); } catch (_) { return original(); }
      }
      if (v == path) return original();
      if (v.startsWith('http://') || v.startsWith('https://')) {
        return Image.network(v, width: width, height: height, fit: fit, alignment: alignment,
          filterQuality: filterQuality, gaplessPlayback: gaplessPlayback, errorBuilder: (_, __, ___) => original());
      }
      return Image.asset(v, width: width, height: height, fit: fit, alignment: alignment,
        filterQuality: filterQuality, gaplessPlayback: gaplessPlayback, errorBuilder: (_, __, ___) => original());
    }
    return Builder(builder:(context){
      final scope=NgotVisualScope.of(context);
      if(scope!=null){final child=render(scope.media[path]??path);return path.startsWith('assets/')?scope.target(child,()=>scope.editMedia(path)):child;}
      start();
      return ValueListenableBuilder<Map<String,String>>(valueListenable:changes,builder:(_,__,___)=>render(resolve(path)));
    });
  }
}
