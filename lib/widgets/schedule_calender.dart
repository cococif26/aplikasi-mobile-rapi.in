import 'package:flutter/material.dart';

import '../theme.dart';

const kBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatTanggal(DateTime d) => '${d.day} ${kBulan[d.month - 1]} ${d.year}';

class ScheduleCalendar extends StatefulWidget {
  /// Tahun yang ditampilkan (semua bulan 1-12 bisa dibuka).
  final int year;

  /// Bulan awal saat kalender dibuka (1-12).
  final int initialMonth;

  /// Mengembalikan jumlah petugas tersedia pada tanggal tertentu.
  final int Function(DateTime date) freeFor;

  final void Function(DateTime date, int free) onSelect;

  const ScheduleCalendar({
    super.key,
    required this.year,
    required this.freeFor,
    required this.onSelect,
    this.initialMonth = 1,
  });

  @override
  State<ScheduleCalendar> createState() => _ScheduleCalendarState();
}

class _ScheduleCalendarState extends State<ScheduleCalendar> {
  late int _month = widget.initialMonth;
  DateTime? _selected;

  void _goTo(int month) {
    if (month < 1 || month > 12) return;
    setState(() => _month = month);
  }

  bool _isSelected(DateTime d) =>
      _selected != null &&
      _selected!.year == d.year &&
      _selected!.month == d.month &&
      _selected!.day == d.day;

  Widget _cell(int day) {
    final date = DateTime(widget.year, _month, day);
    final free = widget.freeFor(date);
    final selected = _isSelected(date);
    final available = free > 0;

    return Padding(
      padding: const EdgeInsets.all(3),
      child: GestureDetector(
        onTap: available
            ? () {
                setState(() => _selected = date);
                widget.onSelect(date, free);
              }
            : null,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : const Color(0xFFEFF5F0),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: available ? AppColors.green : AppColors.textMuted,
                ),
              ),
              Text(
                available ? '$free free' : 'penuh',
                style: TextStyle(
                  fontSize: 9,
                  color: selected ? AppColors.green : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrow(IconData icon, bool enabled, VoidCallback onTap) {
    return IconButton(
      onPressed: enabled ? onTap : null,
      icon: Icon(icon),
      color: AppColors.green,
      disabledColor: AppColors.border,
      style: IconButton.styleFrom(backgroundColor: AppColors.greenSoft),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(widget.year, _month, 1);
    final daysInMonth = DateTime(widget.year, _month + 1, 0).day;
    final leading = first.weekday - 1; // Senin = 0
    const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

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
          const Text(
            'JADWAL PETUGAS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${kBulan[_month - 1]} ${widget.year}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ),
              _arrow(Icons.chevron_left, _month > 1, () => _goTo(_month - 1)),
              const SizedBox(width: 6),
              _arrow(Icons.chevron_right, _month < 12, () => _goTo(_month + 1)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) {
                final active = i + 1 == _month;
                return GestureDetector(
                  onTap: () => _goTo(i + 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? AppColors.green : AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Text(
                      kBulan[i].substring(0, 3),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : AppColors.green,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ketuk tanggal untuk melihat siapa yang bertugas.',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.85,
            children: [
              for (var i = 0; i < leading; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++) _cell(day),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Angka di bawah tanggal = jumlah petugas tersedia.',
            style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
