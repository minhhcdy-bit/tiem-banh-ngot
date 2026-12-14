
import 'ngot_cms.dart';
import 'ngot_visual_scope.dart';
import 'package:flutter/material.dart';
import 'ngot_link.dart';

class ContactService {
  static const String messengerUrl =
      'https://m.me/101412001332312';

  static Future<void> openMessenger(
    BuildContext context,
  ) async {
    final preview=NgotVisualScope.of(context);if(preview!=null){preview.editText('contact.messenger');return;}
    try {
      final uri = Uri.parse(NgotCms.value('contact.messenger', messengerUrl));

      final opened = await ngotOpenExternal(uri);

      if (opened) return;
    } catch (_) {
      // Xử lý lỗi mở Messenger.
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Không thể kết nối Messenger. '
          'Vui lòng thử lại.',
        ),
      ),
    );
  }
}
