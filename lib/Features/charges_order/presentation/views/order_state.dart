import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import 'package:sales_rep2/Features/Order/data/models/sent_order_model.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_state.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'widgets/order_details.dart';
import 'widgets/toggles.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool isSent = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  void _fetchOrders({int page = 1}) {
    final sellerId = CacheHelper.getData('seller_id');
    if (sellerId != null) {
      context.read<VisitCubit>().fetchSentOrders(int.parse(sellerId.toString()), page: page);
    }
  }

  void _resendOrder(OrderModel order, int index, Box<OrderModel> box) async {
    final List<Map<String, dynamic>> itemsForCubit = order.products.map((p) => {
      "id": p.productId,
      "name": p.productName,
      "quantity": p.quantity,
      "unitName": p.detail,
    }).toList();

    await context.read<VisitCubit>().submitVisit(
      sellerId: order.sellerId,
      note: order.note ?? "",
      cartItems: itemsForCubit,
      manualCustomerId: order.customerId,
      manualCustomerName: order.customerName,
    );

    final currentState = context.read<VisitCubit>().state;
    if (currentState is VisitSuccess) {
      final actualKey = box.keyAt(box.length - 1 - index);
      await box.delete(actualKey);
      _fetchOrders();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم رفع الطلب بنجاح"), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "الطلبات",
            style: AppTheme.bodyBold.copyWith(color: Colors.black, fontSize: 20),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 25),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              OrdersToggle(
                isSent: isSent,
                onChange: (value) {
                  setState(() => isSent = value);
                  if (value) _fetchOrders();
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: isSent ? _buildSentOrdersSection() : _buildPendingOrdersSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSentOrdersSection() {
    return Column(
      children: [
        BlocBuilder<VisitCubit, VisitState>(
          builder: (context, state) {
            if (state is FetchSentOrdersLoading) {
              return const LinearProgressIndicator(minHeight: 2);
            }
            return const SizedBox(height: 2);
          },
        ),
        Expanded(
          child: ValueListenableBuilder<Box<SentOrderModel>>(
            valueListenable: Hive.box<SentOrderModel>('sentOrdersCacheBox').listenable(),
            builder: (context, box, _) {
              final orders = box.values.toList()
                ..sort((a, b) => b.id.compareTo(a.id));

              if (orders.isEmpty) {
                return BlocBuilder<VisitCubit, VisitState>(
                  builder: (context, state) {
                    if (state is FetchSentOrdersLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is FetchSentOrdersError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("خطأ: ${state.errorMessage}"),
                            ElevatedButton(onPressed: () => _fetchOrders(), child: const Text("إعادة المحاولة")),
                          ],
                        ),
                      );
                    }
                    return const Center(child: Text("لا توجد طلبات مرسلة مخزنة"));
                  },
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: _buildTableWrapper(
                      itemCount: orders.length,
                      itemBuilder: (index) {
                        final order = orders[index];
                        final formattedDate = order.start.length >= 10 
                            ? order.start.substring(0, 10) 
                            : order.start;

                        return _buildOrderRow(
                          name: order.customer.name,
                          date: formattedDate,
                          index: index,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => OrderDetailsPage(orderModel: order)),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  BlocBuilder<VisitCubit, VisitState>(
                    builder: (context, state) {
                      if (state is FetchSentOrdersSuccess && state.lastPage > 1) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_forward_ios, 
                                  color: state.currentPage > 1 ? Colors.black : Colors.grey[300],
                                  size: 18),
                                onPressed: state.currentPage > 1 
                                  ? () => _fetchOrders(page: state.currentPage - 1)
                                  : null,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "صفحة ${state.currentPage} من ${state.lastPage}",
                                  style: AppTheme.bodyBold.copyWith(fontSize: 14),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.arrow_back_ios, 
                                  color: state.currentPage < state.lastPage ? Colors.black : Colors.grey[300],
                                  size: 18),
                                onPressed: state.currentPage < state.lastPage 
                                  ? () => _fetchOrders(page: state.currentPage + 1)
                                  : null,
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPendingOrdersSection() {
    return ValueListenableBuilder<Box<OrderModel>>(
      valueListenable: Hive.box<OrderModel>('pendingOrdersBox').listenable(),
      builder: (context, box, _) {
        final pendingOrders = box.values.toList()
          ..sort((a, b) {
            final dateA = DateTime.tryParse(a.start) ?? DateTime.now();
            final dateB = DateTime.tryParse(b.start) ?? DateTime.now();
            return dateB.compareTo(dateA);
          });

        if (pendingOrders.isEmpty) {
          return const Center(child: Text("لا توجد طلبات غير مرسلة"));
        }

        return _buildTableWrapper(
          isPending: true,
          itemCount: pendingOrders.length,
          itemBuilder: (index) {
            final order = pendingOrders[index];
            final formattedDate = order.start.length >= 10 
                ? order.start.substring(0, 10) 
                : order.start;

            return _buildOrderRow(
              name: order.customerName ?? "Unknown",
              date: formattedDate,
              index: index,
              isPending: true,
              onTap: () => _resendOrder(order, index, box),
            );
          },
        );
      },
    );
  }

  Widget _buildTableWrapper({required int itemCount, required Widget Function(int) itemBuilder, bool isPending = false}) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[500],
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text("اسم العميل", style: AppTheme.title.copyWith(color: Colors.white))),
                    Expanded(flex: 4, child: Text("تاريخ الطلب", style: AppTheme.title.copyWith(color: Colors.white))),
                    const Expanded(flex: 1, child: SizedBox()),
                  ],
                ),
              ),
              Column(children: List.generate(itemCount, (index) => itemBuilder(index))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderRow({required String name, required String date, required int index, required VoidCallback onTap, bool isPending = false}) {
    final bgColor = index % 2 == 0 ? Colors.grey[200] : Colors.white;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: bgColor,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Row(
          children: [
            Expanded(flex: 3, child: Text(name, style: AppTheme.bodyBold)),
            Expanded(flex: 4, child: Text(date, style: AppTheme.body.copyWith(fontSize: 14))),
            Expanded(
              flex: 1,
              child: Icon(
                isPending ? Icons.cloud_upload_outlined : Icons.arrow_forward_ios, 
                size: 20, 
                color: isPending ? Colors.red[700] : Colors.black
              ),
            ),
          ],
        ),
      ),
    );
  }
}
