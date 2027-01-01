import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

// GANTI dengan alamat email pusat bantuan Rapi.in yang sebenarnya.
const kEmailBantuan = 'bantuan@rapiin.id';

class BantuanTab extends StatelessWidget {
  final AppUser user;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenProfile;

  const BantuanTab({
    super.key,
    required this.user,
    required this.onOpenOrders,
    required this.onOpenProfile,
  });

  static const _faq = [
    (
      'Bagaimana cara memesan?',
      'Buka tab Pesanan, pilih layanan, atur jadwal dan alamat, lalu pilih metode pembayaran dan ketuk Konfirmasi pesanan.',
    ),
    (
      'Metode pembayaran apa saja yang tersedia?',
      'Tunai, dompet digital (OVO, DANA, GoPay), QRIS, transfer bank, dan virtual account.',
    ),
    (
      'Bagaimana membatalkan pesanan?',
      'Ketuk kartu Pesanan aktif untuk membuka Detail pesanan, lalu pilih Batalkan pesanan.',
    ),
  ];

  Future<void> _kirimEmail(BuildContext context) async {
    final order = AppState.instance.activeOrder;
    final nama = AppState.instance.nameOr(user.name);

    final subject = 'Bantuan Rapi.in - $nama';
    final body =
        'Halo admin Rapi.in,\n\n'
        '(Tulis pertanyaan atau kendalamu di sini)\n\n'
        '---\n'
        'Nama: $nama\n'
        'Email akun: ${user.email}\n'
        '${order != null ? 'Pesanan aktif: ${order.id}\n' : ''}';

    final uri = Uri.parse(
      'mailto:$kEmailBantuan'
      '?subject=${Uri.encodeComponent(subject)}'
      '&body=${Uri.encodeComponent(body)}',
    );

    var ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {}

    if (!ok) {
      await Clipboard.setData(const ClipboardData(text: kEmailBantuan));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Aplikasi email tidak ditemukan. Alamat $kEmailBantuan sudah disalin.',
              ),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: AppColors.green,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: const SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Text(
                    'CUSTOMER / BANTUAN',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 0.8,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Pusat bantuan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                // Kartu sapaan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ada yang bisa dibantu?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Kelola pesanan dan akun dari satu tempat.',
                        style: TextStyle(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Pertanyaan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _faq.length; i++) ...[
                        if (i > 0) const SizedBox(height: 18),
                        Text(
                          _faq[i].$1,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _faq[i].$2,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Email pusat bantuan
                Container(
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
                        'Belum terjawab?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Kirim email ke pusat bantuan Rapi.in. Pesanmu akan dibaca oleh admin.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        kEmailBantuan,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: () => _kirimEmail(context),
                  icon: const Icon(Icons.mail_outline, size: 20),
                  label: const Text(
                    'Kirim email ke pusat bantuan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: const StadiumBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onOpenOrders,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    backgroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text(
                    'Buka pesanan saya',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onOpenProfile,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    backgroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text(
                    'Buka profil',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
