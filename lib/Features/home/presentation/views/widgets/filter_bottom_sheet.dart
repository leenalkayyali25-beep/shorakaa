import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';

class FilterBottomSheet extends StatefulWidget {
  final String initialSelectedDay;
  final String initialSelectedArea;

  const FilterBottomSheet({
    super.key,
    required this.initialSelectedDay,
    this.initialSelectedArea = 'الكل',
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  List<String> days = [
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  List<String> areas = ['الكل'];

  late String selectedDay;
  late String selectedArea;

  @override
  void initState() {
    super.initState();
    selectedDay = widget.initialSelectedDay;
    selectedArea = widget.initialSelectedArea;
    _loadAreasFromHive();
  }

  void _loadAreasFromHive() {
    try {
      final Box<String> areasBox = Hive.box<String>('areasBox');
      if (areasBox.isNotEmpty) {
        setState(() {
          // جلب القيم الفريدة وترتيبها (اختياري)
          final List<String> cachedAreas = areasBox.values.toSet().toList();
          areas = ['الكل', ...cachedAreas];
        });
      }
    } catch (e) {
      debugPrint('Error loading areas from Hive: $e');
    }
  }

  // دالة توحيد نصوص موحدة وقوية جداً
  String _normalizeArabic(String text) {
    if (text.isEmpty) return '';
    return text
        .replaceAll(RegExp(r'[\u064B-\u0652]'), '') // إزالة التشكيل
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ال', '') // إزالة "ال" التعريف أينما وجدت
        .replaceAll(RegExp(r'\s+'), '') // إزالة كافة المسافات للمقارنة الخام
        .toLowerCase()
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        initialChildSize: 0.80,
        maxChildSize: 0.80,
        minChildSize: 0.5,
        builder: (context, controller) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text('أيام الأسبوع', style: AppTheme.bodyBold.copyWith(fontSize: 16)),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  children: days.map((day) {
                    bool isSelected = selectedDay == day;
                    return FilterChip(
                      showCheckmark: false,
                      label: Text(
                        day,
                        style: AppTheme.body.copyWith(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.black87,
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? Colors.black38 : Colors.grey.shade300,
                          width: 1.2,
                        ),
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedDay = day;
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 15),

                Text('المناطق', style: AppTheme.bodyBold.copyWith(fontSize: 16)),
                const SizedBox(height: 5),
                if (areas.length <= 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('لا توجد مناطق مخزنة حالياً. يرجى تسجيل الدخول مجدداً لتحديث القائمة.')),
                  )
                else
                  Wrap(
                    spacing: 8,
                    children: areas.map((area) {
                      bool isSelected = _normalizeArabic(selectedArea) == _normalizeArabic(area);
                      
                      return FilterChip(
                        showCheckmark: false,
                        label: Text(
                          area,
                          style: AppTheme.body.copyWith(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.black87,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? Colors.black38 : Colors.grey.shade300,
                            width: 1.2,
                          ),
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedArea = area;
                          });
                        },
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(
                        context,
                        [
                          selectedDay,
                          selectedArea,
                        ],
                      );
                    },
                    child: Text(
                      'تطبيق الفلتر',
                      style: AppTheme.body.copyWith(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
