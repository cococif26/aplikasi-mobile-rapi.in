import 'package:flutter/material.dart';

import '../models/kos_address.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/chat_sheet.dart';
import 'address_page.dart';
import 'edit_profile_page.dart';
import 'forgot_password_page.dart';
import 'login_page.dart';

class AkunTab extends StatelessWidget {
  final AppUser user;
  final VoidCallback onOpenHelp;

  const AkunTab({super.key, required this.user, required this.onOpenHelp});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _ubahProfil(BuildContext context) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfilePage(user: user)),
    );
    if (ok == true && context.mounted) {
      _snack(context, 'Profil berhasil diperbarui');
    }
  }

  Future<void> _ubahAlamat(BuildContext context) async {
    final hasil = await Navigator.of(context).push<KosAddress>(
      MaterialPageRoute(
        builder: (_) => AddressPage(
          initial: AppState.instance.address,
          name: AppState.instance.nameOr(user.name),
          contact: user.email,
          onChat: () => showChatSheet(context),
        ),
      ),
    );
    if (hasil != null) {
      AppState.instance.setAddress(hasil);
      if (context.mounted) _snack(context, 'Alamat berhasil diperbarui');
    }
  }

  Future<void> _ubahSandi(BuildContext context) async {
    final ok = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => ForgotPasswordPage()));
    if (ok == true && context.mounted) {
      _snack(context, 'Tautan pemulihan telah dikirim ke email kamu.');
    }
  }

  void _keluar(BuildContext context) {
    AppState.instance.reset();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _title(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w800,
      color: AppColors.green,
    ),
  );

  Widget _card(List<Widget> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: AppColors.border),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _dataRow(String label, String value, {bool muted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14.5, color: AppColors.textMuted),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: muted ? FontWeight.w400 : FontWeight.w700,
                color: muted ? AppColors.textMuted : AppColors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navRow(String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.textMuted,
              ),
            ),
            const Icon(Icons.arrow_forward, size: 18, color: AppColors.green),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final name = state.nameOr(user.name);
        final a = state.address;

        return Scaffold(
          body: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                color: AppColors.green,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      const Text(
                        'CUSTOMER / AKUN',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Profil saya',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => showChatSheet(context),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.greenSoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_rounded,
                                color: AppColors.green,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    // Kartu profil
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => _ubahProfil(context),
                                  child: const Text(
                                    'Ubah profil →',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          CircleAvatar(
                            radius: 33,
                            backgroundColor: AppColors.accent,
                            child: Text(
                              name.isEmpty ? '?' : name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Data pribadi
                    _title('Data pribadi'),
                    const SizedBox(height: 12),
                    _card([
                      _dataRow('Nama lengkap', name),
                      state.phone.isEmpty
                          ? _dataRow(
                              'Nomor telepon',
                              'Belum diisi',
                              muted: true,
                            )
                          : _dataRow('Nomor telepon', state.phone),
                    ]),
                    const SizedBox(height: 22),

                    // Alamat kos
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Alamat kos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _ubahAlamat(context),
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Text(
                              'Ubah',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.kos,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.alamat,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Pengaturan akun
                    _title('Pengaturan akun'),
                    const SizedBox(height: 12),
                    _card([
                      _navRow('Ubah kata sandi', () => _ubahSandi(context)),
                      _navRow('Pusat bantuan', onOpenHelp),
                    ]),
                    const SizedBox(height: 18),

                    OutlinedButton(
                      onPressed: () => _keluar(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB3361C),
                        backgroundColor: const Color(0xFFFFF0EC),
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                        side: const BorderSide(color: Color(0xFFF3C9BE)),
                      ),
                      child: const Text(
                        'Keluar dari akun',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
