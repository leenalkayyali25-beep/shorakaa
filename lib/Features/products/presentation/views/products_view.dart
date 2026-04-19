import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/products/presentation/views/widgets/product_card.dart';
import '../../../../core/utils/service_locater.dart';
import '../manager/product_cubit.dart';
import '../manager/product_state.dart';

class ProductsView extends StatefulWidget {
  final int categoryId;
  final List<Map<String, dynamic>> cartItems;

  const ProductsView({super.key, required this.categoryId, required this.cartItems});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  String searchQuery = ''; // [جديد] متغير لتخزين نص البحث

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductsCubit>()..fetchProducts(widget.categoryId),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            'المنتجات',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 22, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Column(
          children: [
            // [جديد] حقل البحث
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  textAlign: TextAlign.right,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.trim();
                    });
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'ابحث عن منتج...',
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            Expanded(
              child: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (context, state) {
                  if (state is ProductsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ProductsLoaded) {
                    // [جديد] تصفية المنتجات بناءً على نص البحث
                    final filteredProducts = searchQuery.isEmpty
                        ? state.products
                        : state.products
                            .where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()))
                            .toList();

                    if (filteredProducts.isEmpty) {
                      return const Center(child: Text('لا توجد منتجات مطابقة للبحث'));
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.only(top: 4, right: 8, left: 8, bottom: 80),
                      itemCount: filteredProducts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.65,
                      ),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: (item) {
                            if (kDebugMode) {
                              print("➕ إضافة منتج للسلة: ${jsonEncode(item)}");
                            }
                            setState(() {
                              widget.cartItems.add(item);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("تمت إضافة المنتج للسلة"),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        );
                      },
                    );
                  } else if (state is ProductsEmpty) {
                    return const Center(child: Text('لا يوجد منتجات في هذا القسم'));
                  } else if (state is ProductsError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
