
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';

class HomeTabs extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChanged;

  //  قائمة عدد الشركات لكل تبويب
  final List<int> tabCounts;

  const HomeTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
    required this.tabCounts,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> tabs = [
      "الكل",
      "مزار",
      "غير مزار",
      "مزار و لم يتم الشراء",
    ];


    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      textDirection: TextDirection.rtl,
      children: List.generate(tabs.length, (index) {


        int originalIndex = 3 - index;

        final isActive = selectedIndex == originalIndex;

        return GestureDetector(
          onTap: () {
            onTabChanged(originalIndex);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${tabs[index]} (${tabCounts[originalIndex]})',
                style: AppTheme.title.copyWith(
                  color: isActive ? kPrimaryColor : Colors.black,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                height: 2,
                width: 50,
                color: isActive ? kPrimaryColor : Colors.transparent,
              ),
            ],
          ),
        );
      }),
    );
  }
}