import 'package:sales_rep2/Features/products/data/models/products_model.dart';

abstract class ProductsRepo {
  Future<List<Product>> getProductsByCategory(int categoryId);
}

