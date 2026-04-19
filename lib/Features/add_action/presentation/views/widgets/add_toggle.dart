//Features/add_action/presentation/views/widgets/add_toggle
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import '../../../../../core/constants/theme.dart';


class AddToggle extends StatelessWidget {
  final bool isVisit;
  final ValueChanged<bool> onChange;

  const AddToggle({
    super.key,
    required this.isVisit,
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
              title: 'إضافة زيارة',
              icon: Icons.shopping_cart_outlined,
              active: isVisit,
              onTap: () => onChange(true),
            ),
            const SizedBox(width: 6),
            _item(
              title: 'إضافة عميل',
              icon: Icons.person_add_alt_1,
              active: !isVisit,
              onTap: () => onChange(false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item({
    required String title,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        height:45,
        decoration: BoxDecoration(
          color: active ? kPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? Colors.white : Colors.black,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: AppTheme.bodyBold.copyWith(
                color: active ? Colors.white : Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
