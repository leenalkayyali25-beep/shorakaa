import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/products/presentation/manager/product_state.dart';
import '../../data/models/products_model.dart';
import '../../data/repos/products_repo.dart';


class ProductsCubit extends Cubit<ProductsState> {
  final ProductsRepo repo;

  ProductsCubit(this.repo) : super(ProductsInitial());

  Future<void> fetchProducts(int categoryId) async {
    final Box<Product> productBox = Hive.box<Product>('productsBox');

    // 1. عرض المنتجات المخزنة لهذا القسم فوراً
    List<Product> cachedProducts = categoryId == -1 
        ? productBox.values.toList() 
        : productBox.values.where((p) => p.categoryId == categoryId).toList();

    if (cachedProducts.isNotEmpty) {
      emit(ProductsLoaded(cachedProducts));
    } else {
      emit(ProductsLoading());
    }

    try {
      // 2. تحديث البيانات من الإنترنت في الخلفية
      final products = await repo.getProductsByCategory(categoryId);

      if (products.isEmpty && cachedProducts.isEmpty) {
        emit(ProductsEmpty());
      } else {
        emit(ProductsLoaded(products));
      }
    } catch (e) {
      if (cachedProducts.isEmpty) {
        emit(ProductsError(e.toString()));
      }
    }
  }
}
