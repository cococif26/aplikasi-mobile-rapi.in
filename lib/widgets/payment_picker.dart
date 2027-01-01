import 'package:flutter/material.dart';

import '../models/paymen_method.dart';
import '../theme.dart';

class PaymentPicker extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;

  const PaymentPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  Widget _tile(String m) {
    final active = selected == m;
    return GestureDetector(
      onTap: () => onChanged(m),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.green : const Color(0xFFF4F8F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.green : AppColors.border,
          ),
        ),
        child: Text(
          m,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.green,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < kPaymentMethods.length; i += 2) {
      final second = i + 1 < kPaymentMethods.length
          ? kPaymentMethods[i + 1]
          : null;
      if (i > 0) rows.add(const SizedBox(height: 10));
      rows.add(
        Row(
          children: [
            Expanded(child: _tile(kPaymentMethods[i])),
            const SizedBox(width: 10),
            Expanded(
              child: second == null ? const SizedBox.shrink() : _tile(second),
            ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}
