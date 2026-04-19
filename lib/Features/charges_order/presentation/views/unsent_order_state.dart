import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/core/constants/colors.dart';

class PendingOrdersPage extends StatelessWidget {
  const PendingOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Box<OrderModel> box = Hive.box<OrderModel>('pendingOrdersBox');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(

          backgroundColor: kPrimaryColor,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            "طلبات بانتظار الإرسال",
            style: AppTheme.bodyBold.copyWith(color: Colors.white),
          ),
          centerTitle: true,
          elevation: 2,
        ),
        body: ValueListenableBuilder<Box<OrderModel>>(
          valueListenable: box.listenable(),
          builder: (context, box, _) {

            final pendingOrders = box.values.toList().reversed.toList();

            if (pendingOrders.isEmpty) {
              return const Center(child: Text("لا توجد طلبات معلقة حالياً"));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: pendingOrders.length,
              itemBuilder: (context, index) {
                final order = pendingOrders[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: Colors.white,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(
                      order.customerName ?? "عميل غير معروف",
                      style: AppTheme.bodyBold.copyWith(fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          "تاريخ الطلب: ${order.start}",
                          style: AppTheme.body.copyWith(fontSize: 13, color: Colors.grey[600]),
                        ),
                        if (order.note != null && order.note!.isNotEmpty)
                          Text(
                            "ملاحظة: ${order.note}",
                            style: AppTheme.body.copyWith(fontSize: 12, color: Colors.blueGrey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.cloud_upload_rounded, color: Colors.orange[800], size: 28),
                        onPressed: () {
                          print("محاولة إرسال طلبية العميل: ${order.customerName}");
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}