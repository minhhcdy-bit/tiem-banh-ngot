// NGOT_EXTERNAL_LINK_V1 — mở liên kết ngoài (Messenger, báo chí, Google Maps).
// Trong bản chia sẻ (artifact), trang chạy trong khung sandbox: window.open mang theo
// sandbox nên Facebook chặn. Khi đó dùng một thẻ <a target="_blank"> được bấm,
// cách mà trình xem cho phép mở ra ngoài trang.
import 'package:url_launcher/url_launcher.dart';
import 'package:web/web.dart' as web;

import 'ngot_media.dart' show ngotSnapshot;

Future<bool> ngotOpenExternal(Uri uri) async {
  if (ngotSnapshot && (uri.scheme == 'https' || uri.scheme == 'http')) {
    try {
      final a = web.document.createElement('a') as web.HTMLAnchorElement;
      a.href = uri.toString();
      a.target = '_blank';
      a.rel = 'noopener noreferrer';
      web.document.body?.append(a);
      a.click();
      a.remove();
      return true;
    } catch (_) {}
  }
  return launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
}
