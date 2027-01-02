import 'package:flutter/material.dart';

import 'screens/login_page.dart';
import 'theme.dart';

void main() => runApp(const RapiInApp());

class RapiInApp extends StatelessWidget {
  final Widget home;
  const RapiInApp({super.key, this.home = const LoginPage()});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rapi.in',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: home,
    );
  }
}
