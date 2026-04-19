import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/theme.dart';
import '../../../../core/utils/service_locater.dart';

import '../../../products/presentation/views/products_view.dart';
import '../manager/categories_cubit.dart';
import '../manager/categories_state.dart';

import 'category_card.dart';
class CategoriesView extends StatelessWidget {
  final int brandId;
  final String brandName;
  final List<Map<String, dynamic>> cartItems;


  const CategoriesView({
    super.key,
    required this.brandId,
    required this.brandName,
    required this.cartItems,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoriesCubit>()..fetchCategories(brandId),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor:Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
                brandName,
              style:AppTheme.title.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w800,
              ),
            ),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 22,
                color: Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
          ),
          body: BlocBuilder<CategoriesCubit, CategoriesState>(
            builder: (context, state) {
              if (state is CategoriesLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is CategoriesLoaded) {
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: state.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    return CategoryCard(
                      title: category.name,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductsView(
                              categoryId: category.id,
                              cartItems: cartItems,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              } else if (state is CategoriesError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
