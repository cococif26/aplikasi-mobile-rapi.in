import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  // Terisi data contoh sesuai teks "Demo menggunakan data contoh"
  final _nameC = TextEditingController(text: 'Rani');
  final _emailC = TextEditingController(text: 'rani@email.com');
  final _phoneC = TextEditingController(text: '0812 3456 7890');
  final _passC = TextEditingController(text: 'rani1234');
  final _confirmC = TextEditingController(text: 'rani1234');
  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Nama wajib diisi';
    if (value.length < 3) return 'Minimal 3 karakter';
    return null;
  }

  String? _validateEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Format email tidak valid';
  }

  String? _validatePhone(String? v) {
    final value = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (value.isEmpty) return 'Nomor telepon wajib diisi';
    final ok = RegExp(r'^(\+62|62|0)8\d{8,11}$').hasMatch(value);
    return ok ? null : 'Nomor tidak valid (contoh 0812 3456 7890)';
  }

  String? _validatePass(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
    if (v != _passC.text) return 'Kata sandi tidak sama';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      await AuthService.register(
        name: _nameC.text,
        email: _emailC.text,
        phone: _phoneC.text,
        password: _passC.text,
      );
      if (!mounted) return;
      // Kembali ke halaman login, membawa tanda "berhasil"
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  OutlineInputBorder _border(Color c, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: width),
  );

  InputDecoration _decoration({Widget? suffixIcon}) => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    suffixIcon: suffixIcon,
    border: _border(AppColors.border),
    enabledBorder: _border(AppColors.border),
    focusedBorder: _border(AppColors.green, width: 1.6),
    errorBorder: _border(Colors.red.shade400),
    focusedErrorBorder: _border(Colors.red.shade400, width: 1.6),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 14),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.green,
      ),
    ),
  );

  Widget _toggleText(bool hidden, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 14),
    child: Center(
      widthFactor: 1,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          hidden ? 'Lihat' : 'Sembunyi',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Header(
            onBack: () => Navigator.of(context).pop(),
            onPesan: () => _snack('Daftar dulu untuk memesan layanan'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _IntroCard(),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Nama lengkap'),
                        TextFormField(
                          controller: _nameC,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: _validateName,
                          decoration: _decoration(),
                        ),
                        _label('Email'),
                        TextFormField(
                          controller: _emailC,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _validateEmail,
                          decoration: _decoration(),
                        ),
                        _label('Nomor telepon'),
                        TextFormField(
                          controller: _phoneC,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: _validatePhone,
                          decoration: _decoration(),
                        ),
                        _label('Kata sandi'),
                        TextFormField(
                          controller: _passC,
                          obscureText: _hidePass,
                          textInputAction: TextInputAction.next,
                          validator: _validatePass,
                          decoration: _decoration(
                            suffixIcon: _toggleText(
                              _hidePass,
                              () => setState(() => _hidePass = !_hidePass),
                            ),
                          ),
                        ),
                        _label('Konfirmasi kata sandi'),
                        TextFormField(
                          controller: _confirmC,
                          obscureText: _hideConfirm,
                          textInputAction: TextInputAction.done,
                          validator: _validateConfirm,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: _decoration(
                            suffixIcon: _toggleText(
                              _hideConfirm,
                              () =>
                                  setState(() => _hideConfirm = !_hideConfirm),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      minimumSize: const Size.fromHeight(52),
                      shape: const StadiumBorder(),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Daftar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const Padding(padding: EdgeInsets.only(top: 8, bottom: 8)),
                ],
              ),
            ),
          ),
          _BottomBar(onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onPesan;
  const _Header({required this.onBack, required this.onPesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.green,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FilledButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text(
                    'Masuk',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0x26FFFFFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: onPesan,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.greenSoft,
                    foregroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Pesan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Buat akun customer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mulai dari kamar yang bersih',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Isi data diri untuk membuat akunmu.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onTap;
  const _BottomBar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: InkWell(
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'Sudah punya akun? Masuk',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.green,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
