import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/schedule_calender.dart';

class PetugasSlot {
  final String name;
  final bool available;
  const PetugasSlot(this.name, this.available);
}

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

class PetugasDayPanel extends StatelessWidget {
  final DateTime date;
  final List<PetugasSlot> petugas;
  final VoidCallback onClose;
  final void Function(PetugasSlot petugas) onChat;

  const PetugasDayPanel({
    super.key,
    required this.date,
    required this.petugas,
    required this.onClose,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context) {
    final tersedia = petugas.where((p) => p.available).length;
    final bekerja = petugas.length - tersedia;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'JADWAL PETUGAS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_hari[date.weekday - 1]}, ${date.day} ${kBulan[date.month - 1]}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.greenSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.close, color: AppColors.green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  count: bekerja,
                  label: 'Sedang bekerja',
                  color: AppColors.yellowSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatBox(
                  count: tersedia,
                  label: 'Tersedia',
                  color: AppColors.greenSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in petugas)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: p.available ? AppColors.background : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.available ? 'Tersedia' : 'Sedang bekerja',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: p.available
                                ? AppColors.textMuted
                                : const Color(0xFF9A6B00),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => onChat(p),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.greenSoft,
                      foregroundColor: AppColors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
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
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onClose,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Kembali ke kalender',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _StatBox({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.green),
          ),
        ],
      ),
    );
  }
}
