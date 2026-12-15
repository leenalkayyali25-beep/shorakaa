import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/products/presentation/manager/product_state.dart';
import '../../data/models/products_model.dart';
import '../../data/repos/products_repo.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRepo repo;

  ProductsCubit(this.repo) : super(ProductsInitial());

  int _compareProducts(Product a, Product b) {
    final cmp = a.sortOrder.compareTo(b.sortOrder);
    if (cmp != 0) return cmp;
    return a.id.compareTo(b.id);
  }

  Future<void> fetchProducts(int categoryId) async {
    final Box<Product> productBox = Hive.box<Product>('productsBox');

    // 1. عرض المنتجات المخزنة فوراً للمستخدم (Offline First)
    List<Product> cachedProducts = categoryId == -1 
        ? productBox.values.toList() 
        : productBox.values.where((p) => p.categoryId == categoryId).toList();

    cachedProducts.sort(_compareProducts);

    if (cachedProducts.isNotEmpty) {
      emit(ProductsLoaded(cachedProducts));
    } else {
      emit(ProductsLoading());
    }

    try {
      // 2. تجديد وجلب البيانات الكاملة من السيرفر في الخلفية
      final products = await repo.getProductsByCategory(categoryId);

      if (products.isEmpty) {
        final currentCached = categoryId == -1 
            ? productBox.values.toList() 
            : productBox.values.where((p) => p.categoryId == categoryId).toList();
        currentCached.sort(_compareProducts);

        if (currentCached.isEmpty) {
          emit(ProductsEmpty());
        } else {
          emit(ProductsLoaded(currentCached));
        }
      } else {
        products.sort(_compareProducts);
        emit(ProductsLoaded(products));
      }
    } catch (e) {
      final currentCached = categoryId == -1 
          ? productBox.values.toList() 
          : productBox.values.where((p) => p.categoryId == categoryId).toList();
      currentCached.sort(_compareProducts);

      if (currentCached.isNotEmpty) {
        emit(ProductsLoaded(currentCached));
      } else {
        emit(ProductsError(e.toString()));
      }
    }
  }
}
