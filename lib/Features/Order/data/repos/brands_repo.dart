import '../models/brand_model.dart';

abstract class BrandsRepository {
  Future<List<Brand>> getBrands();
}
// import '../models/brand_model.dart';
//
// abstract class BrandsRepository {
//   Future<List<Brand>> getBrands({bool forceRefresh = false});
// }

