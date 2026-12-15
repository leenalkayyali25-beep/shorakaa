// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:pdf/pdf.dart';
// import 'package:printing/printing.dart';
// import 'package:sales_rep2/Features/add_action/presentation/manager/visit_customer_cubit.dart';
// import 'package:sales_rep2/core/utils/cache_helper.dart';
// import '../../../../../core/constants/colors.dart';
// import '../../../../../core/constants/theme.dart';
// import 'package:flutter/services.dart';
//
// import '../../manager/order_manager/order_cubit.dart';
// import '../../manager/order_manager/order_state.dart';
//
// class CartPage extends StatefulWidget {
//   final List<Map<String, dynamic>> cartItems;
//
//   const CartPage({super.key, required this.cartItems});
//
//   @override
//   State<CartPage> createState() => _CartPageState();
// }
//
// class _CartPageState extends State<CartPage> {
//   TextEditingController noteController = TextEditingController();
//
//   Map<String, double> getTotalsByCurrency(bool isConsumer) {
//     Map<String, double> totals = {};
//     for (var item in widget.cartItems) {
//       String type = item["price_type"] ?? 'ل.س';
//       double price = isConsumer ? (item["priceF"] ?? 0).toDouble() : (item["price"] ?? 0).toDouble();
//       int qty = item["quantity"] ?? 1;
//       totals[type] = (totals[type] ?? 0) + (price * qty);
//     }
//     return totals;
//   }
//
//   void _sendOrder() {
//     final sellerId = CacheHelper.getData('seller_id');
//
//     if (kDebugMode) {
//       print("===== بيانات الطلبية المرسلة =====");
//       print("Seller ID: $sellerId");
//       print("Note: ${noteController.text}");
//       print("Cart Items Count: ${widget.cartItems.length}");
//       for (var i = 0; i < widget.cartItems.length; i++) {
//         print("Item $i: ${jsonEncode(widget.cartItems[i])}");
//       }
//       print("================================");
//     }
//
//     context.read<VisitCubit>().submitVisit(
//       sellerId: int.tryParse(sellerId.toString()) ?? 0,
//       note: noteController.text,
//       cartItems: widget.cartItems,
//     );
//   }
//
//   Future<void> _printInvoice() async {
//     final pdf = pw.Document();
//     final fontData = await rootBundle.load("assets/fonts/Almarai-Regular.ttf");
//     final ttf = pw.Font.ttf(fontData);
//
//     final visitCustomerCubit = context.read<VisitCustomerCubit>();
//     final customerName = visitCustomerCubit.selectedCustomerName ?? "عميل غير محدد";
//     final customerAddress = visitCustomerCubit.selectedCustomerAddress ?? "عنوان غير محدد";
//     final customerPhone = visitCustomerCubit.selectedCustomerPhone ?? "";
//     final taxNo = visitCustomerCubit.selectedTaxNo ?? "";
//     final commercialNo = visitCustomerCubit.selectedCommercialNo ?? "";
//
//     final wholesaleTotals = getTotalsByCurrency(false);
//
//     double calculatedHeight = (widget.cartItems.length * 10.0) + 180.0;
//     if (calculatedHeight < 220) calculatedHeight = 220;
//
//     final receiptFormat = PdfPageFormat(
//       80 * PdfPageFormat.mm,
//       calculatedHeight * PdfPageFormat.mm,
//       marginLeft: 4 * PdfPageFormat.mm,
//       marginRight: 4 * PdfPageFormat.mm,
//       marginTop: 2 * PdfPageFormat.mm,
//       marginBottom: 2 * PdfPageFormat.mm,
//     );
//
//     pdf.addPage(
//       pw.Page(
//         pageFormat: receiptFormat,
//         build: (context) => pw.Directionality(
//           textDirection: pw.TextDirection.rtl,
//           child: pw.Column(
//             crossAxisAlignment: pw.CrossAxisAlignment.center,
//             children: [
//               pw.Text(customerName,
//                   style: pw.TextStyle(font: ttf, fontSize: 11, fontWeight: pw.FontWeight.bold)),
//               pw.SizedBox(height: 2),
//               pw.Text('التاريخ: ${DateTime.now().toString().split(' ')[0]}',
//                   style: pw.TextStyle(font: ttf, fontSize: 7, color: PdfColors.grey700)),
//
//               pw.Divider(thickness: 0.5, color: PdfColors.grey400),
//
//               pw.Align(
//                 alignment: pw.Alignment.centerRight,
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   children: [
//                     _infoRow('العنوان', customerAddress, ttf),
//                     if (customerPhone.isNotEmpty) _infoRow('الهاتف', customerPhone, ttf),
//                     if (taxNo.isNotEmpty) _infoRow('الرقم الضريبي', taxNo, ttf),
//                     if (commercialNo.isNotEmpty) _infoRow(' رقم السجل التجارى', commercialNo, ttf),
//                   ],
//                 ),
//               ),
//
//               pw.SizedBox(height: 5),
//
//               if (noteController.text.isNotEmpty) ...[
//                 pw.Align(
//                   alignment: pw.Alignment.centerRight,
//                   child: pw.Text('ملاحظات: ${noteController.text}',
//                     style: pw.TextStyle(font: ttf, fontSize: 6.5, color: PdfColors.grey700)),
//                 ),
//                 pw.SizedBox(height: 5),
//               ],
//
//               pw.Table(
//                 border: pw.TableBorder.all(width: 0.1, color: PdfColors.grey500),
//                 columnWidths: {
//                   0: const pw.FlexColumnWidth(1.1),
//                   1: const pw.FlexColumnWidth(1.1),
//                   2: const pw.FlexColumnWidth(1.0),
//                   3: const pw.FlexColumnWidth(0.6),
//                   4: const pw.FlexColumnWidth(2.6),
//                 },
//                 children: [
//                   pw.TableRow(
//                     decoration: const pw.BoxDecoration(color: PdfColors.grey200),
//                     children: [
//                       _cell('سعر المفرق', ttf, isHeader: true),
//                       _cell('سعر المستهلك', ttf, isHeader: true),
//                       _cell('الوحدة', ttf, isHeader: true),
//                       _cell('العدد', ttf, isHeader: true),
//                       _cell('المادة', ttf, isHeader: true),
//                     ],
//                   ),
//                   ...widget.cartItems.map((item) {
//                     return pw.TableRow(
//                       children: [
//                         _cell(item["priceF"].toString(), ttf),
//                         _cell(item["price"].toString(), ttf),
//                         _cell(item["unitName"]?.toString() ?? "-", ttf),
//                         _cell(item["quantity"].toString(), ttf),
//                         _cell(item["name"].toString(), ttf),
//                       ],
//                     );
//                   }),
//                 ],
//               ),
//
//               pw.SizedBox(height: 6),
//               pw.Divider(thickness: 0.5, color: PdfColors.grey400),
//
//               pw.Container(
//                 alignment: pw.Alignment.centerLeft,
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.end,
//                   children: wholesaleTotals.entries.map((e) => pw.Text('إجمالي المفرق: ${e.value} ${e.key}',
//                       style: pw.TextStyle(font: ttf, fontSize: 9, fontWeight: pw.FontWeight.bold))).toList(),
//                 ),
//               ),
//
//               pw.SizedBox(height: 12),
//               pw.Text('شكراً لتعاملكم معنا',
//                   style: pw.TextStyle(font: ttf, fontSize: 7, color: PdfColors.grey600)),
//             ],
//           ),
//         ),
//       ),
//     );
//
//     await Printing.layoutPdf(
//       onLayout: (PdfPageFormat format) async => pdf.save(),
//       name: 'invoice_${DateTime.now().millisecondsSinceEpoch}',
//       format: PdfPageFormat.roll80,
//       dynamicLayout: false,
//     );
//   }
//
//   pw.Widget _infoRow(String label, String value, pw.Font font) {
//     return pw.Padding(
//       padding: const pw.EdgeInsets.only(bottom: 2),
//       child: pw.Row(
//         mainAxisSize: pw.MainAxisSize.min,
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           pw.Text('$label: ', style: pw.TextStyle(font: font, fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
//           pw.Expanded(
//             child: pw.Text(value, style: pw.TextStyle(font: font, fontSize: 7.5)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   pw.Widget _cell(String text, pw.Font font, {bool isHeader = false}) {
//     return pw.Padding(
//       padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 0.5),
//       child: pw.Center(
//         child: pw.Text(
//           text,
//           textAlign: pw.TextAlign.center,
//           style: pw.TextStyle(
//             font: font,
//             fontSize: isHeader ? 6.0 : 5.0,
//             fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: true,
//       child: GestureDetector(
//         onTap: () {
//           FocusScope.of(context).unfocus();
//         },
//         child: Directionality(
//           textDirection: TextDirection.rtl,
//           child: BlocConsumer<VisitCubit, VisitState>(
//             listener: (context, state) {
//               if (state is VisitSuccess) {
//                 setState(() {
//                   widget.cartItems.clear();
//                 });
//                 bool isOffline = state.message.contains("أوفلاين") || state.message.contains("المحلية");
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text(state.message),
//                     backgroundColor: isOffline ? Colors.orange : Colors.green,
//                     duration: const Duration(seconds: 3),
//                   ),
//                 );
//                 // 🔹 الخروج من الصفحة فور إتمام الإرسال بنجاح
//                 Navigator.of(context).pop(true);
//               } else if (state is VisitError) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                       content: Text(state.errorMessage), backgroundColor: Colors.red),
//                 );
//               }
//             },
//             builder: (context, state) {
//               final hasItems = widget.cartItems.isNotEmpty;
//               final wholesaleTotals = getTotalsByCurrency(false);
//               final consumerTotals = getTotalsByCurrency(true);
//
//               return Scaffold(
//                 backgroundColor: Colors.white,
//                 appBar: AppBar(
//                   title: const Text('السلة'),
//                   centerTitle: true,
//                   leading: IconButton(
//                     icon: const Icon(
//                       Icons.arrow_back_ios_new,
//                       size: 22,
//                       color: Colors.black,
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ),
//                 body: Column(
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: TextField(
//                         controller: noteController,
//                         decoration: InputDecoration(
//                           hintText: 'ملاحظة ...',
//                           border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(20)),
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       child: hasItems
//                           ? SingleChildScrollView(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Column(
//                           children: [
//                             Table(
//                               defaultVerticalAlignment: TableCellVerticalAlignment.middle,
//                               border: TableBorder(
//                                 horizontalInside:
//                                 BorderSide(color: Colors.grey.shade200, width: 0.3),
//                                 verticalInside:
//                                 BorderSide(color: Colors.grey.shade100, width: 0.3),
//                               ),
//                               columnWidths: const {
//                                 0: FlexColumnWidth(1.3),
//                                 1: FlexColumnWidth(1.4),
//                                 2: FlexColumnWidth(1.1),
//                                 3: FlexColumnWidth(1.6),
//                                 4: FlexColumnWidth(0.8),
//                               },
//                               children: [
//                                 TableRow(
//                                   decoration: BoxDecoration(color: Colors.grey.shade200),
//                                   children: [
//                                     for (var header
//                                     in ['المادة', 'المفرق', 'المستهلك', 'الكمية', 'حذف'])
//                                       Padding(
//                                         padding: const EdgeInsets.all(8),
//                                         child: Text(
//                                           header,
//                                           textAlign: TextAlign.center,
//                                           style: AppTheme.title.copyWith(
//                                               color: Colors.black, fontSize: 13),
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                                 ...widget.cartItems.map((item) {
//                                   final index = widget.cartItems.indexOf(item);
//                                   final qty = item['quantity'] ?? 1;
//                                   final isEven = index % 2 == 0;
//
//                                   return TableRow(
//                                     decoration: BoxDecoration(
//                                         color: isEven ? Colors.grey.shade50 : Colors.white),
//                                     children: [
//                                       Padding(
//                                         padding: const EdgeInsets.all(6.0),
//                                         child: Text(item['name'].toString(),
//                                             textAlign: TextAlign.center,
//                                             style: AppTheme.body.copyWith(
//                                                 color: Colors.black, fontSize: 14)),
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.all(6.0),
//                                         child: Text("${item['priceF'] ?? 0}\n${item['price_type'] ?? 'ل.س'}",
//                                             textAlign: TextAlign.center,
//                                             style: AppTheme.title.copyWith(
//                                                 color: Colors.black, fontSize: 13)),
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.all(6.0),
//                                         child: Text("${item['price'] ?? 0}\n${item['price_type'] ?? 'ل.س'}",
//                                             textAlign: TextAlign.center,
//                                             style: AppTheme.title.copyWith(
//                                                 color: Colors.black, fontSize: 13)),
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
//                                         child: Container(
//                                           height: 36,
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey.shade100,
//                                             borderRadius: BorderRadius.circular(12),
//                                           ),
//                                           child: Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               InkWell(
//                                                 borderRadius: BorderRadius.circular(10),
//                                                 onTap: qty > 1
//                                                     ? () {
//                                                         HapticFeedback.lightImpact();
//                                                         setState(() {
//                                                           item['quantity'] = qty - 1;
//                                                         });
//                                                       }
//                                                     : null,
//                                                 child: Container(
//                                                   width: 36,
//                                                   height: 36,
//                                                   alignment: Alignment.center,
//                                                   child: Icon(
//                                                     Icons.remove,
//                                                     size: 18,
//                                                     color: qty > 1
//                                                         ? Colors.black
//                                                         : Colors.grey.shade400,
//                                                   ),
//                                                 ),
//                                               ),
//                                               AnimatedSwitcher(
//                                                 duration: const Duration(milliseconds: 200),
//                                                 transitionBuilder: (child, animation) =>
//                                                     ScaleTransition(
//                                                   scale: animation,
//                                                   child: child,
//                                                 ),
//                                                 child: Text(
//                                                   qty.toString(),
//                                                   key: ValueKey(qty),
//                                                   style: AppTheme.bodyBold.copyWith(
//                                                     fontSize: 14,
//                                                     color: Colors.black,
//                                                   ),
//                                                 ),
//                                               ),
//                                               InkWell(
//                                                 borderRadius: BorderRadius.circular(10),
//                                                 onTap: () {
//                                                   HapticFeedback.lightImpact();
//                                                   setState(() {
//                                                     item['quantity'] = qty + 1;
//                                                   });
//                                                 },
//                                                 child: Container(
//                                                   width: 36,
//                                                   height: 36,
//                                                   alignment: Alignment.center,
//                                                   decoration: BoxDecoration(
//                                                     color: kPrimaryColor.withOpacity(0.1),
//                                                     borderRadius: BorderRadius.circular(10),
//                                                   ),
//                                                   child: Icon(
//                                                     Icons.add,
//                                                     size: 18,
//                                                     color: kPrimaryColor,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                       IconButton(
//                                         icon: Icon(Icons.delete_outline_rounded,
//                                             color: Colors.grey[800], size: 24),
//                                         onPressed: () {
//                                           setState(() {
//                                             widget.cartItems.removeAt(index);
//                                           });
//                                         },
//                                       ),
//                                     ],
//                                   );
//                                 }).toList(),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             Card(
//                               margin: const EdgeInsets.symmetric(horizontal: 0),
//                               color: Colors.grey.shade100,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   children: [
//                                     ...wholesaleTotals.entries.map((entry) => Padding(
//                                       padding: const EdgeInsets.symmetric(vertical: 2),
//                                       child: Text(
//                                         'مجموع المستهلك (${entry.key}): ${entry.value}',
//                                         textAlign: TextAlign.center,
//                                         style: AppTheme.title.copyWith(fontSize: 15),
//                                       ),
//                                     )),
//                                     if (wholesaleTotals.isNotEmpty && consumerTotals.isNotEmpty)
//                                       Divider(color: Colors.grey.shade400),
//                                     ...consumerTotals.entries.map((entry) => Padding(
//                                       padding: const EdgeInsets.symmetric(vertical: 2),
//                                       child: Text(
//                                         'مجموع المفرق (${entry.key}): ${entry.value}',
//                                         textAlign: TextAlign.center,
//                                         style: AppTheme.title.copyWith(fontSize: 15),
//                                       ),
//                                     )),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                           : Center(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Image.asset(
//                               'assets/icons/img.png',
//                               width: 200,
//                               height: 200,
//                             ),
//                             const SizedBox(height: 20),
//                             Text(
//                               'لا توجد منتجات مضافة للسلة',
//                               style: AppTheme.body.copyWith(
//                                 fontSize: 16,
//                                 color: Colors.grey.shade600,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 bottomNavigationBar: hasItems
//                     ? SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton(
//                             onPressed: _printInvoice,
//                             style: ElevatedButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(18),
//                               ),
//                               backgroundColor: kPrimaryColor,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                             ),
//                             child: Text(
//                               'طباعة',
//                               style: AppTheme.bodyBold
//                                   .copyWith(fontSize: 14, color: Colors.white),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: ElevatedButton(
//                             onPressed: state is VisitLoading ? null : _sendOrder,
//                             style: ElevatedButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(18),
//                                 side: BorderSide(
//                                   color: Colors.grey.shade200,
//                                   width: 1,
//                                 ),
//                               ),
//                               backgroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                             ),
//                             child: state is VisitLoading
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                               'إرسال',
//                               style: AppTheme.bodyBold
//                                   .copyWith(fontSize: 14, color: Colors.black),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//                     : null,
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:sales_rep2/Features/add_action/presentation/manager/visit_customer_cubit.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/theme.dart';
import 'package:flutter/services.dart';

import '../../manager/order_manager/order_cubit.dart';
import '../../manager/order_manager/order_state.dart';

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartPage({super.key, required this.cartItems});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  TextEditingController noteController = TextEditingController();

  // ✅ retail = true  -> يجمع priceF (سعر المفرق)
  // ✅ retail = false -> يجمع price  (سعر المستهلك)
  Map<String, double> getTotalsByCurrency({required bool retail}) {
    final totals = <String, double>{};
    for (var item in widget.cartItems) {
      final type = (item["price_type"] ?? 'ل.س').toString();
      final price = ((retail ? item["priceF"] : item["price"]) ?? 0).toDouble();
      final qty = (item["quantity"] ?? 1) as int;
      totals[type] = (totals[type] ?? 0) + (price * qty);
    }
    return totals;
  }

  void _sendOrder() {
    final sellerId = CacheHelper.getData('seller_id');

    if (kDebugMode) {
      print("===== بيانات الطلبية المرسلة =====");
      print("Seller ID: $sellerId");
      print("Note: ${noteController.text}");
      print("Cart Items Count: ${widget.cartItems.length}");
      for (var i = 0; i < widget.cartItems.length; i++) {
        print("Item $i: ${jsonEncode(widget.cartItems[i])}");
      }
      print("================================");
    }

    context.read<VisitCubit>().submitVisit(
      sellerId: int.tryParse(sellerId.toString()) ?? 0,
      note: noteController.text,
      cartItems: widget.cartItems,
    );
  }

  Future<void> _printInvoice() async {
    final pdf = pw.Document();
    final fontData = await rootBundle.load("assets/fonts/Almarai-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);

    final visitCustomerCubit = context.read<VisitCustomerCubit>();
    final customerName = visitCustomerCubit.selectedCustomerName ?? "عميل غير محدد";
    final customerAddress = visitCustomerCubit.selectedCustomerAddress ?? "عنوان غير محدد";
    final customerPhone = visitCustomerCubit.selectedCustomerPhone ?? "";
    final taxNo = visitCustomerCubit.selectedTaxNo ?? "";
    final commercialNo = visitCustomerCubit.selectedCommercialNo ?? "";

    // ✅ إجمالي المفرق (priceF)
    final retailTotals = getTotalsByCurrency(retail: true);

    double calculatedHeight = (widget.cartItems.length * 10.0) + 180.0;
    if (calculatedHeight < 220) calculatedHeight = 220;

    final receiptFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      calculatedHeight * PdfPageFormat.mm,
      marginLeft: 4 * PdfPageFormat.mm,
      marginRight: 4 * PdfPageFormat.mm,
      marginTop: 2 * PdfPageFormat.mm,
      marginBottom: 2 * PdfPageFormat.mm,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: receiptFormat,
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(customerName,
                  style: pw.TextStyle(font: ttf, fontSize: 11, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text('التاريخ: ${DateTime.now().toString().split(' ')[0]}',
                  style: pw.TextStyle(font: ttf, fontSize: 7, color: PdfColors.grey700)),

              pw.Divider(thickness: 0.5, color: PdfColors.grey400),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _infoRow('العنوان', customerAddress, ttf),
                    if (customerPhone.isNotEmpty) _infoRow('الهاتف', customerPhone, ttf),
                    if (taxNo.isNotEmpty) _infoRow('الرقم الضريبي', taxNo, ttf),
                    if (commercialNo.isNotEmpty) _infoRow(' رقم السجل التجارى', commercialNo, ttf),
                  ],
                ),
              ),

              pw.SizedBox(height: 5),

              if (noteController.text.isNotEmpty) ...[
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text('ملاحظات: ${noteController.text}',
                      style: pw.TextStyle(font: ttf, fontSize: 6.5, color: PdfColors.grey700)),
                ),
                pw.SizedBox(height: 5),
              ],

              pw.Table(
                border: pw.TableBorder.all(width: 0.1, color: PdfColors.grey500),
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.1),
                  1: const pw.FlexColumnWidth(1.1),
                  2: const pw.FlexColumnWidth(1.0),
                  3: const pw.FlexColumnWidth(0.6),
                  4: const pw.FlexColumnWidth(2.6),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _cell('سعر المفرق', ttf, isHeader: true),
                      _cell('سعر المستهلك', ttf, isHeader: true),
                      _cell('الوحدة', ttf, isHeader: true),
                      _cell('العدد', ttf, isHeader: true),
                      _cell('المادة', ttf, isHeader: true),
                    ],
                  ),
                  ...widget.cartItems.map((item) {
                    return pw.TableRow(
                      children: [
                        _cell(item["priceF"].toString(), ttf),
                        _cell(item["price"].toString(), ttf),
                        _cell(item["unitName"]?.toString() ?? "-", ttf),
                        _cell(item["quantity"].toString(), ttf),
                        _cell(item["name"].toString(), ttf),
                      ],
                    );
                  }),
                ],
              ),

              pw.SizedBox(height: 6),
              pw.Divider(thickness: 0.5, color: PdfColors.grey400),

              pw.Container(
                alignment: pw.Alignment.centerLeft,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    ...retailTotals.entries
                        .map((e) => pw.Text(
                      'إجمالي المفرق: ${e.value} ${e.key}',
                      style: pw.TextStyle(
                          font: ttf, fontSize: 9, fontWeight: pw.FontWeight.bold),
                    )),
                  ],
                ),
              ),

              pw.SizedBox(height: 12),
              pw.Text('شكراً لتعاملكم معنا',
                  style: pw.TextStyle(font: ttf, fontSize: 7, color: PdfColors.grey600)),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'invoice_${DateTime.now().millisecondsSinceEpoch}',
      format: PdfPageFormat.roll80,
      dynamicLayout: false,
    );
  }

  pw.Widget _infoRow(String label, String value, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('$label: ', style: pw.TextStyle(font: font, fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
          pw.Expanded(
            child: pw.Text(value, style: pw.TextStyle(font: font, fontSize: 7.5)),
          ),
        ],
      ),
    );
  }

  pw.Widget _cell(String text, pw.Font font, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 0.5),
      child: pw.Center(
        child: pw.Text(
          text,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            font: font,
            fontSize: isHeader ? 6.0 : 5.0,
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocConsumer<VisitCubit, VisitState>(
            listener: (context, state) {
              if (state is VisitSuccess) {
                setState(() {
                  widget.cartItems.clear();
                });
                bool isOffline = state.message.contains("أوفلاين") || state.message.contains("المحلية");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: isOffline ? Colors.orange : Colors.green,
                    duration: const Duration(seconds: 3),
                  ),
                );
                // 🔹 الخروج من الصفحة فور إتمام الإرسال بنجاح
                Navigator.of(context).pop(true);
              } else if (state is VisitError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(state.errorMessage), backgroundColor: Colors.red),
                );
              }
            },
            builder: (context, state) {
              final hasItems = widget.cartItems.isNotEmpty;
              final consumerTotals = getTotalsByCurrency(retail: false);
              final retailTotals = getTotalsByCurrency(retail: true);

              return Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  title: const Text('السلة'),
                  centerTitle: true,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 22,
                      color: Colors.black,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                body: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: noteController,
                        decoration: InputDecoration(
                          hintText: 'ملاحظة ...',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: hasItems
                          ? SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          children: [
                            Table(
                              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                              border: TableBorder(
                                horizontalInside:
                                BorderSide(color: Colors.grey.shade200, width: 0.3),
                                verticalInside:
                                BorderSide(color: Colors.grey.shade100, width: 0.3),
                              ),
                              columnWidths: const {
                                0: FlexColumnWidth(1.3),
                                1: FlexColumnWidth(1.4),
                                2: FlexColumnWidth(1.1),
                                3: FlexColumnWidth(1.6),
                                4: FlexColumnWidth(0.8),
                              },
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(color: Colors.grey.shade200),
                                  children: [
                                    for (var header
                                    in ['المادة', 'المفرق', 'المستهلك', 'الكمية', 'حذف'])
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          header,
                                          textAlign: TextAlign.center,
                                          style: AppTheme.title.copyWith(
                                              color: Colors.black, fontSize: 13),
                                        ),
                                      ),
                                  ],
                                ),
                                ...widget.cartItems.map((item) {
                                  final index = widget.cartItems.indexOf(item);
                                  final qty = item['quantity'] ?? 1;
                                  final isEven = index % 2 == 0;

                                  return TableRow(
                                    decoration: BoxDecoration(
                                        color: isEven ? Colors.grey.shade50 : Colors.white),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Text(item['name'].toString(),
                                            textAlign: TextAlign.center,
                                            style: AppTheme.body.copyWith(
                                                color: Colors.black, fontSize: 14)),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Text("${item['priceF'] ?? 0}\n${item['price_type'] ?? 'ل.س'}",
                                            textAlign: TextAlign.center,
                                            style: AppTheme.title.copyWith(
                                                color: Colors.black, fontSize: 13)),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(6.0),
                                        child: Text("${item['price'] ?? 0}\n${item['price_type'] ?? 'ل.س'}",
                                            textAlign: TextAlign.center,
                                            style: AppTheme.title.copyWith(
                                                color: Colors.black, fontSize: 13)),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                                        child: Container(
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              InkWell(
                                                borderRadius: BorderRadius.circular(10),
                                                onTap: qty > 1
                                                    ? () {
                                                  HapticFeedback.lightImpact();
                                                  setState(() {
                                                    item['quantity'] = qty - 1;
                                                  });
                                                }
                                                    : null,
                                                child: Container(
                                                  width: 36,
                                                  height: 36,
                                                  alignment: Alignment.center,
                                                  child: Icon(
                                                    Icons.remove,
                                                    size: 18,
                                                    color: qty > 1
                                                        ? Colors.black
                                                        : Colors.grey.shade400,
                                                  ),
                                                ),
                                              ),
                                              AnimatedSwitcher(
                                                duration: const Duration(milliseconds: 200),
                                                transitionBuilder: (child, animation) =>
                                                    ScaleTransition(
                                                      scale: animation,
                                                      child: child,
                                                    ),
                                                child: Text(
                                                  qty.toString(),
                                                  key: ValueKey(qty),
                                                  style: AppTheme.bodyBold.copyWith(
                                                    fontSize: 14,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                borderRadius: BorderRadius.circular(10),
                                                onTap: () {
                                                  HapticFeedback.lightImpact();
                                                  setState(() {
                                                    item['quantity'] = qty + 1;
                                                  });
                                                },
                                                child: Container(
                                                  width: 36,
                                                  height: 36,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: kPrimaryColor.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  child: Icon(
                                                    Icons.add,
                                                    size: 18,
                                                    color: kPrimaryColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete_outline_rounded,
                                            color: Colors.grey[800], size: 24),
                                        onPressed: () {
                                          setState(() {
                                            widget.cartItems.removeAt(index);
                                          });
                                        },
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Card(
                              margin: const EdgeInsets.symmetric(horizontal: 0),
                              color: Colors.grey.shade100,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    ...retailTotals.entries.map((entry) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Text(
                                        'مجموع المفرق (${entry.key}): ${entry.value}',
                                        textAlign: TextAlign.center,
                                        style: AppTheme.title.copyWith(fontSize: 15),
                                      ),
                                    )),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/icons/img.png',
                              width: 200,
                              height: 200,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'لا توجد منتجات مضافة للسلة',
                              style: AppTheme.body.copyWith(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: hasItems
                    ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _printInvoice,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              backgroundColor: kPrimaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              'طباعة',
                              style: AppTheme.bodyBold
                                  .copyWith(fontSize: 14, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: state is VisitLoading ? null : _sendOrder,
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: state is VisitLoading
                                ? const CircularProgressIndicator()
                                : Text(
                              'إرسال',
                              style: AppTheme.bodyBold
                                  .copyWith(fontSize: 14, color: Colors.black),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}