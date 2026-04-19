import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_state.dart';
import 'package:sales_rep2/Features/home/presentation/manager/company_cubit.dart';
import 'package:sales_rep2/core/function/canceled_dialog.dart';
import '../../../../../core/constants/theme.dart';
import '../../../../categories/presentation/views/categories_view.dart';
import '../../../../products/presentation/views/products_view.dart';
import '../../manager/brands_cubit.dart';
import '../../manager/brands_state.dart';
import '../cart/cartpage.dart';
import 'brand_card.dart';

class OrderProductsView extends StatefulWidget {
  final int customerId;
  final String customerName;

  const OrderProductsView({
    super.key,
    required this.customerId,
    required this.customerName,
  });

  @override
  State<OrderProductsView> createState() => _OrderProductsViewState();
}

class _OrderProductsViewState extends State<OrderProductsView> {

  List<Map<String, dynamic>> cartItems = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<VisitCubit>().startVisitTimer(widget.customerId, widget.customerName);
    context.read<BrandsCubit>().fetchBrands();
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2,'0');
    final seconds = (totalSeconds % 60).toString().padLeft(2,'0');
    return '$seconds : $minutes';
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final confirm = await showReasonDialog(context: context, cartItems: cartItems);
        if (!confirm) return false;

        context.read<HomeCompanyCubit>().updateVisitState(
          widget.customerId, visited: true, bought: false, actionTaken: true,
        );
        Navigator.pop(context, false);
        return false;
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            title: BlocBuilder<VisitCubit, VisitState>(
              buildWhen: (previous, current) => current is VisitTimerUpdated,
              builder: (context, state) {
                int seconds = state is VisitTimerUpdated ? state.seconds : context.read<VisitCubit>().currentSeconds;
                return Text(_formatDuration(seconds), style: AppTheme.bodyBold.copyWith(fontSize: 18));
              },
            ),
            leading: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black, size: 25),
                  onPressed: () async {
                    final sent = await Navigator.push(context, MaterialPageRoute(builder: (_) => CartPage(cartItems: cartItems)));
                    if (sent == true) {
                      context.read<HomeCompanyCubit>().updateVisitState(widget.customerId, visited: true, bought: true, actionTaken: true);
                      Navigator.pop(context, true);
                    } else {
                      setState(() {});
                    }
                  },
                ),
                if (cartItems.isNotEmpty)
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text('${cartItems.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    ),
                  ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.black, size: 25),
                onPressed: () async {
                  final confirm = await showReasonDialog(context: context, cartItems: cartItems);
                  if (!confirm) return;
                  context.read<HomeCompanyCubit>().updateVisitState(widget.customerId, visited: true, bought: false, actionTaken: true);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(25)),
                  child: TextField(
                    textAlign: TextAlign.right,
                    onChanged: _onSearchChanged,
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'بحث', suffixIcon: Icon(Icons.search), contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
                  ),
                ),
              ),
              Expanded(
                child: BlocBuilder<BrandsCubit, BrandsState>(
                  builder: (context, state) {
                    if (state is BrandsLoading) return const Center(child: CircularProgressIndicator());
                    if (state is BrandsLoaded) {
                      final allBrands = state.brands;
                      final filteredBrands = _searchQuery.isEmpty ? allBrands : allBrands.where((b) => b.name.contains(_searchQuery)).toList();

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GridView.builder(
                          // [تعديل] إضافة واحد للعدد من أجل كارد "الكل"
                          itemCount: filteredBrands.length + 1,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 5, childAspectRatio: 0.75,
                          ),
                          itemBuilder: (context, index) {
                            // [تعديل] رسم كارد "الكل" كأول عنصر
                            if (index == 0) {
                              return BrandCard(
                                name: "الكل",
                                imageUrl: "assets/icons/all_products.png", // تأكد من وجود أيقونة أو سنضع أيقونة افتراضية
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductsView(
                                        categoryId: -1, // نرسل -1 كإشارة لجلب الكل
                                        cartItems: cartItems,
                                      ),
                                    ),
                                  );
                                  setState(() {});
                                },
                              );
                            }

                            final brand = filteredBrands[index - 1];
                            return BrandCard(
                              name: brand.name,
                              imageUrl: brand.image,
                              onTap: () async {
                                await Navigator.push(context, MaterialPageRoute(builder: (_) => CategoriesView(brandId: brand.id, brandName: brand.name, cartItems: cartItems)));
                                setState(() {});
                              },
                            );
                          },
                        ),
                      );
                    }
                    if (state is BrandsError) return Center(child: Text(state.message));
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
