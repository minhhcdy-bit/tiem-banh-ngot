import 'package:flutter/material.dart';
import 'admin/ngot_login.dart';

void main() => runApp(const NgotAdminApp());

class NgotAdminApp extends StatelessWidget {
  const NgotAdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NGỌT',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF967443)),
          scaffoldBackgroundColor: const Color(0xFFFAF7F3),
        ),
        home: const NgotLogin(),
      );
}
