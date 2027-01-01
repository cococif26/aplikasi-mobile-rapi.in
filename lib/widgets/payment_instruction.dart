import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/cleaning_order.dart';
import '../models/cleaning_package.dart';
import '../models/paymen_method.dart';
import '../theme.dart';

class PaymentInstructions extends StatelessWidget {
  final CleaningOrder order;
  const PaymentInstructions({super.key, required this.order});

  void _snack(BuildContext c, String m) {
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _copy(BuildContext c, String text, String msg) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (c.mounted) _snack(c, msg);
  }

  Future<void> _bukaEwallet(BuildContext c, EWallet w) async {
    await Clipboard.setData(ClipboardData(text: '${order.total}'));
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(w.scheme),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!ok) {
      try {
        ok = await launchUrl(
          Uri.parse(w.web),
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {}
    }
    if (!c.mounted) return;
    _snack(
      c,
      ok
          ? 'Nominal ${rupiah(order.total)} disalin. Tempel di ${w.name}.'
          : 'Tidak bisa membuka ${w.name}',
    );
  }

  Widget _line(
    BuildContext c,
    String label,
    String value, {
    String? copy,
    String? copyMsg,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
          ),
          if (copy != null)
            TextButton(
              onPressed: () => _copy(c, copy, copyMsg ?? 'Disalin'),
              child: const Text(
                'Salin',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _note(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 12.5,
      height: 1.4,
      color: AppColors.textMuted,
    ),
  );

  Widget _body(BuildContext c) {
    final jumlah = _line(
      c,
      'Jumlah yang dibayar',
      rupiah(order.total),
      copy: '${order.total}',
      copyMsg: 'Nominal disalin',
    );

    switch (order.payment) {
      case kPayQris:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: QrImageView(
                  data: 'RAPIIN|${order.id}|${order.total}',
                  size: 190,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 14),
            jumlah,
            _note(
              'Scan kode QR dengan aplikasi e-wallet atau mobile banking yang mendukung QRIS.',
            ),
          ],
        );

      case kPayEwallet:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            jumlah,
            const Text(
              'Pilih dompet digital',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < kEWallets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _bukaEwallet(c, kEWallets[i]),
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F8F5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          kEWallets[i].name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            _note(
              'Ketuk salah satu untuk membuka aplikasinya. Nominal otomatis disalin, tinggal ditempel.',
            ),
          ],
        );

      case kPayBank:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(c, 'Bank', kBankRapiin),
            _line(
              c,
              'Nomor rekening',
              kRekeningRapiin,
              copy: kRekeningRapiin,
              copyMsg: 'Nomor rekening disalin',
            ),
            _line(c, 'Atas nama', kAtasNama),
            jumlah,
            _note(
              'Transfer sesuai nominal. Pembayaran dikonfirmasi setelah dana diterima.',
            ),
          ],
        );

      case kPayVa:
        final va = nomorVa(order.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(c, 'Bank', '$kVaBank Virtual Account'),
            _line(
              c,
              'Nomor virtual account',
              groupDigits(va),
              copy: va,
              copyMsg: 'Nomor VA disalin',
            ),
            jumlah,
            _note('Nomor VA ini hanya berlaku untuk pesanan ini.'),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            jumlah,
            _note(
              'Bayar tunai langsung ke petugas setelah pembersihan selesai.',
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pembayaran',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  order.payment.isEmpty ? kPayCash : order.payment,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _body(context),
        ],
      ),
    );
  }
}
