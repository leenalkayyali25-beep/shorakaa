import '../models/products_model.dart';

abstract class ProductsRepo {
  Future<List<Product>> getProductsByCategory(int categoryId);
}

