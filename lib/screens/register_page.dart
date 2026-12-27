import 'package:flutter/material.dart';

import '../theme.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        title: const Text('Buat akun customer'),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Halaman registrasi dibuat setelah login selesai.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
