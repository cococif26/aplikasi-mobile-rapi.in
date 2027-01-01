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
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _tile(kPaymentMethods[0])),
            const SizedBox(width: 10),
            Expanded(child: _tile(kPaymentMethods[1])),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _tile(kPaymentMethods[2])),
            const SizedBox(width: 10),
            Expanded(child: _tile(kPaymentMethods[3])),
          ],
        ),
      ],
    );
  }
}
