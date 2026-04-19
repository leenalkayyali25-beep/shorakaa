import 'package:hive/hive.dart';
import 'package:sales_rep2/core/utils/api_service.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import '../models/brand_model.dart';
import 'brands_repo.dart';

class BrandsRepositoryImpl implements BrandsRepository {
  final ApiService apiService;
  BrandsRepositoryImpl(this.apiService);

  @override
  Future<List<Brand>> getBrands() async {
    final Box<Brand> brandBox = Hive.box<Brand>('brandsBox');

    // 🔹 تحسين الأوفلاين: إذا كان الصندوق يحتوي على بيانات، ارجعها فوراً
    if (brandBox.isNotEmpty) {
      return brandBox.values.toList();
    }

    try {
      final username = CacheHelper.getData('username') as String?;
      final password = CacheHelper.getData('password') as String?;

      if (username == null || password == null) {
        throw Exception('User not logged in');
      }

      final response = await apiService.post(
        endPoint: 'login',
        data: {
          'Username': username,
          'UserPassword': password,
        },
      );

      if (response.data != null && response.data['brands'] != null) {
        final data = response.data['brands'] as List<dynamic>;
        List<Brand> brands = data.map((json) => Brand.fromJson(json as Map<String, dynamic>)).toList();

        await brandBox.clear();
        for (var brand in brands) {
          await brandBox.put(brand.id, brand);
        }
        return brands;
      } else {
        throw Exception('البيانات فارغة');
      }
    } catch (e) {
      if (brandBox.isNotEmpty) {
        return brandBox.values.toList();
      }
      throw Exception('لا يوجد اتصال بالإنترنت ولا توجد بيانات مخزنة');
    }
  }
}
