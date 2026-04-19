import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';

Future<bool> showReasonDialog({
  required BuildContext context,
  required List cartItems,
  bool closePage = true,
  VoidCallback? onMoveToTab,
}) async {
  TextEditingController reasonController = TextEditingController();
  ValueNotifier<bool> isFilled = ValueNotifier(false);


  final visitCubit = context.read<VisitCubit>();

  reasonController.addListener(() {
    isFilled.value = reasonController.text.trim().isNotEmpty;
  });

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8D3D0),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: const Center(
                    child: Text(
                      'الرجاء ذكر سبب عدم الشراء',
                      style: TextStyle(
                        color: Color(0xFF7F040B),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: reasonController,
                    decoration: InputDecoration(
                      hintText: 'اكتب السبب هنا...',
                      hintStyle: AppTheme.body.copyWith(color:Colors.grey.shade500,fontSize:13),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey,width:1.5),
                      ),
                    ),
                    cursorColor: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: isFilled,
                          builder: (innerContext, filled, _) {
                            return ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: filled
                                    ? const Color(0xFFCC0611)
                                    : const Color(0xFFBEBEBE),
                              ),
                              onPressed: filled
                                  ? () {
                                final noteText = reasonController.text.trim();

                                // 1. تنظيف السلة
                                cartItems.clear();

                                // 2. إرسال الزيارة عبر الكيوبيت المحفوظ
                                final sellerId = CacheHelper.getData('seller_id');
                                visitCubit.submitVisit(
                                  sellerId: int.tryParse(sellerId.toString()) ?? 0,
                                  note: "سبب عدم الشراء: $noteText",
                                  cartItems: [],
                                );

                                // إغلاق الدايولوج فقط وإرجاع true
                                Navigator.pop(dialogContext, true);
                                
                                if (onMoveToTab != null) {
                                  onMoveToTab();
                                }
                              }
                                  : null,
                              child: Text(
                                'موافق',
                                style: AppTheme.body.copyWith(
                                  color: filled ? Colors.white : Colors.black,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          child: Text(
                            'إلغاء',
                            style: AppTheme.body.copyWith(
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      );
    },
  );

  return result ?? false;
}
