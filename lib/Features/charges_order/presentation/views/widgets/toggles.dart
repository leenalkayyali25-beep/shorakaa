// Features/orders/presentation/views/widgets/orders_toggle.dart
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';

class OrdersToggle extends StatelessWidget {
  final bool isSent;
  final ValueChanged<bool> onChange;

  const OrdersToggle({
    super.key,
    required this.isSent,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [

            _item(
              title: 'مرسلة',
              active: isSent,
              onTap: () => onChange(true),
            ),
            const SizedBox(width: 6),
            _item(
              title: 'غير مرسلة',
              active: !isSent,
              onTap: () => onChange(false),
            ),

          ],
        ),
      ),
    );
  }

  Widget _item({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 45,
        decoration: BoxDecoration(
          color: active ? kPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTheme.bodyBold.copyWith(
                color: active ? Colors.white : Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
