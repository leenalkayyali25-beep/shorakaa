import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import '../../../../../core/constants/theme.dart';

class StartVisitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const StartVisitButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),


        onPressed: isLoading
            ? null
            : () {
          print(" StartVisitButton pressed");
          print(" isLoading: $isLoading");

          onPressed(); // استدعاء الدالة الأصلية
        },

        icon: isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.add, color: Colors.white),

        label: Text(
          'بدء الزيارة',
          style: AppTheme.body.copyWith(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
