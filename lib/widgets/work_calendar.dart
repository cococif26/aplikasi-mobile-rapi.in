import 'package:flutter/material.dart';

import '../theme.dart';
import 'schedule_calender.dart' show kBulan;

enum CalDayStatus { none, jadwal, menunggu, libur }

class WorkCalendar extends StatefulWidget {
  final int year;
  final int initialMonth;
  final DateTime selected;
  final DateTime today;
  final CalDayStatus Function(DateTime date) statusFor;
  final ValueChanged<DateTime> onSelect;

  const WorkCalendar({
    super.key,
    required this.year,
    required this.initialMonth,
    required this.selected,
    required this.today,
    required this.statusFor,
    required this.onSelect,
  });

  @override
  State<WorkCalendar> createState() => _WorkCalendarState();
}

class _WorkCalendarState extends State<WorkCalendar> {
  late int _month = widget.initialMonth;

  void _goTo(int m) {
    if (m < 1 || m > 12) return;
    setState(() => _month = m);
  }

  bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _cell(int day) {
    final date = DateTime(widget.year, _month, day);
    final status = widget.statusFor(date);
    final selected = _sama(date, widget.selected);
    final isToday = _sama(date, widget.today);

    String label = '';
    Color labelColor = AppColors.textMuted;
    switch (status) {
      case CalDayStatus.jadwal:
        label = 'jadwal';
        labelColor = AppColors.green;
        break;
      case CalDayStatus.menunggu:
        label = 'menunggu';
        labelColor = const Color(0xFF9A6B00);
        break;
      case CalDayStatus.libur:
        label = 'libur';
        break;
      case CalDayStatus.none:
        break;
    }

    return Padding(
      padding: const EdgeInsets.all(3),
      child: GestureDetector(
        onTap: () => widget.onSelect(date),
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : const Color(0xFFEFF5F0),
            borderRadius: BorderRadius.circular(10),
            border: isToday && !selected
                ? Border.all(color: AppColors.green, width: 1.4)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: status == CalDayStatus.libur
                      ? AppColors.textMuted
                      : AppColors.green,
                ),
              ),
              SizedBox(
                height: 12,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    color: selected ? AppColors.green : labelColor,
                  ),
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

  Widget _legend(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.green),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
        ),
      ],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'JADWAL KERJA',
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
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Hari ini: ${widget.today.day} ${kBulan[widget.today.month - 1].substring(0, 3)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legend(Icons.calendar_today_outlined, 'Ada jadwal'),
              _legend(Icons.access_time, 'Menunggu'),
              _legend(Icons.check, 'Libur'),
            ],
          ),
        ],
      ),
    );
  }
}
