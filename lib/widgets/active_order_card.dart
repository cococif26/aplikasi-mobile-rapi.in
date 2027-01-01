import 'package:flutter/material.dart';

import '../models/cleaning_order.dart';
import '../models/cleaning_package.dart';
import '../screens/order_detail_pages.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'chat_sheet.dart';

/// Membuka Detail pesanan. Kalau pesanan dibatalkan, kartu pesanan aktif hilang.
Future<void> openOrderDetail(BuildContext context, CleaningOrder order) async {
  final dibatalkan = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) =>
          OrderDetailPage(order: order, onChat: () => showChatSheet(context)),
    ),
  );
  if (dibatalkan == true) {
    AppState.instance.setActiveOrder(null);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Pesanan dibatalkan')));
    }
  }
}

class EmptyOrderCard extends StatelessWidget {
  const EmptyOrderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Belum ada pesanan aktif',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Pilih layanan di atas untuk mulai memesan.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class ActiveOrderCard extends StatelessWidget {
  final CleaningOrder order;
  final VoidCallback onTap;
  const ActiveOrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.greenSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'PESANAN AKTIF',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.textMuted,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.yellowSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Terjadwal',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF9A6B00),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.packageName} · ${order.size}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatHariTanggal(order.date)} · ${order.jam}',
              style: const TextStyle(fontSize: 13, color: AppColors.green),
            ),
            Text(
              order.kos,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'No. ${order.id}  ·  ${rupiah(order.total)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const Text(
                  'Lihat detail →',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
