import 'package:hive/hive.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/utils/cache_helper.dart';
import '../models/category_model.dart';
import 'categories_repo.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final ApiService apiService;

  CategoriesRepositoryImpl(this.apiService);

  @override
  Future<List<Category>> getCategoriesByBrand(int brandId) async {
    final Box<Category> categoryBox = Hive.box<Category>('categoriesBox');

    // 🔹 تحسين الأوفلاين: البحث عن التصنيفات المخزنة لهذه الماركة أولاً
    List<Category> cachedCategories = categoryBox.values
        .where((category) => category.brandId == brandId)
        .toList();

    if (cachedCategories.isNotEmpty) {
      return cachedCategories;
    }

    try {
      final username = CacheHelper.getData('username');
      final password = CacheHelper.getData('password');

      if (username == null || password == null) {
        throw Exception('User not logged in');
      }

      final response = await apiService.post(
        endPoint: 'https://makeup2.shorakaa-sy.com/public/api/login',
        data: {
          "Username": username,
          "UserPassword": password,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == 1) {
        final brands = response.data['brands'] as List<dynamic>?;
        if (brands == null) return [];

        final brand = brands.firstWhere(
          (b) => b['id'] == brandId,
          orElse: () => null,
        );

        if (brand == null) return [];

        final categoriesData = brand['categories'] as List<dynamic>?;
        if (categoriesData == null) return [];

        List<Category> categories = categoriesData
            .map((c) => Category.fromJson(c as Map<String, dynamic>, brandId: brandId))
            .toList();

        for (var cat in categories) {
          await categoryBox.put(cat.id, cat);
        }

        return categories;
      } else {
        throw Exception('Failed to fetch categories');
      }
    } catch (e) {
      // محاولة أخيرة من الكاش في حال فشل الإنترنت
      cachedCategories = categoryBox.values
          .where((category) => category.brandId == brandId)
          .toList();

      if (cachedCategories.isNotEmpty) {
        return cachedCategories;
      }
      throw Exception('لا يوجد اتصال بالإنترنت ولا توجد بيانات مخزنة لهذه الماركة');
    }
  }
}
