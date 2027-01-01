import 'package:flutter/material.dart';

import '../theme.dart';

class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const AppBottomNav({super.key, required this.index, required this.onTap});

  static const _icons = [
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.chat_bubble_outline,
    Icons.person_outline,
  ];
  static const _labels = ['Beranda', 'Pesanan', 'Bantuan', 'Akun'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _icons.length; i++)
                Expanded(
                  flex: i == index ? 5 : 3,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: i == index
                            ? AppColors.accent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: i == index
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _icons[i],
                                  size: 20,
                                  color: AppColors.green,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _labels[i],
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.green,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _icons[i],
                                  size: 20,
                                  color: Colors.white70,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _labels[i],
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
