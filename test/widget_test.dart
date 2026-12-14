
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ngot_bakery/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Kiểm tra giao diện trang chủ NGỌT',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(
        const Size(1440, 900),
      );

      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });

      // Khởi tạo ứng dụng NGỌT
      await tester.pumpWidget(const NgotApp());
      await tester.pump();

      // Kiểm tra ứng dụng
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Home), findsOneWidget);

      // Kiểm tra tên thương hiệu
      expect(find.text('Ngọt'), findsWidgets);

      // Kiểm tra thanh điều hướng
      expect(find.text('Trang chủ'), findsOneWidget);
      expect(find.text('Về NGỌT'), findsOneWidget);
      expect(find.text('Bộ sưu tập'), findsOneWidget);
      expect(find.text('Liên hệ'), findsOneWidget);

      // Kiểm tra nội dung trang chủ
      expect(
        find.text('Ngọt ngào trong\ntừng khoảnh khắc.'),
        findsOneWidget,
      );

      // Kiểm tra nút đặt bánh
      expect(
        find.text('Đặt bánh ngay'),
        findsOneWidget,
      );
    },
  );
}
