import '../models/category_model.dart';

abstract class CategoriesRepository {
  Future<List<Category>> getCategoriesByBrand(int brandId);
}
