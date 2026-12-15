import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import '../../../../Order/data/models/sent_order_model.dart';

class OrderDetailsPage extends StatelessWidget {
  final SentOrderModel orderModel;

  const OrderDetailsPage({super.key, required this.orderModel});

  @override
  Widget build(BuildContext context) {
    final customerName = orderModel.customer.name;
    final dateStr = orderModel.start.split(' ').first;
    final note = orderModel.note ?? "";
    final products = orderModel.products;

    double totalSYP = 0;
    double totalUSD = 0;

    for (var product in products) {
      final subTotal = product.priceF * product.pivot.quantity;
      if (product.priceType.contains('\$') || product.priceType.toLowerCase().contains('usd')) {
        totalUSD += subTotal;
      } else {
        totalSYP += subTotal;
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("تفاصيل الطلب"),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 22, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("اسم العميل:", style: AppTheme.body.copyWith(color: Colors.grey, fontSize: 12)),
                                Text(customerName, style: AppTheme.title, overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text("التاريخ:", style: AppTheme.body.copyWith(color: Colors.grey, fontSize: 12)),
                              Text(dateStr, style: AppTheme.title.copyWith(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text("ملاحظة : $note", style: AppTheme.body.copyWith(fontSize: 14)),
                        ),
                      ),

                    const SizedBox(height: 12),
                    Divider(height: 1, color: Colors.grey.shade200),
                    const SizedBox(height: 12),

                    // جدول المنتجات المحدث
                    Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(15),
                                topRight: Radius.circular(15),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                            child: Row(
                              children: [
                                Expanded(flex: 3, child: Text("المنتج", style: AppTheme.bodyBold.copyWith(fontSize: 11))),
                                Expanded(flex: 1, child: Text("الوحدة", style: AppTheme.bodyBold.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                Expanded(flex: 1, child: Text("السعر", style: AppTheme.bodyBold.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                Expanded(flex: 1, child: Text("الكمية", style: AppTheme.bodyBold.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                Expanded(flex: 2, child: Text("الإجمالي", style: AppTheme.bodyBold.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                              ],
                            ),
                          ),

                          ...List.generate(products.length, (index) {
                            final item = products[index];
                            final subTotal = item.priceF * item.pivot.quantity;
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey.shade100, width: index == products.length - 1 ? 0 : 1)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(flex: 3, child: Text(item.nameAr, style: AppTheme.body.copyWith(fontSize: 12))),
                                  Expanded(flex: 1, child: Text(item.pivot.detail, style: AppTheme.body.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                  Expanded(flex: 1, child: Text("${item.priceF}", style: AppTheme.body.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                  Expanded(flex: 1, child: Text("${item.pivot.quantity}", style: AppTheme.body.copyWith(fontSize: 11), textAlign: TextAlign.center)),
                                  Expanded(flex: 2, child: Text("${subTotal.toStringAsFixed(0)} ${item.priceType}", style: AppTheme.bodyBold.copyWith(fontSize: 11, color: Colors.green.shade700), textAlign: TextAlign.center)),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("السعر الكلي للطلب:", style: AppTheme.title.copyWith(fontSize: 16)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (totalSYP > 0)
                                  Text("${totalSYP.toStringAsFixed(0)} ل.س", 
                                    style: AppTheme.title.copyWith(fontSize: 18, color: Colors.red.shade700)),
                                if (totalUSD > 0)
                                  Text("${totalUSD.toStringAsFixed(2)} \$", 
                                    style: AppTheme.title.copyWith(fontSize: 18, color: Colors.blue.shade700)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
