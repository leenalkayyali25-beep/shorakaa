import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import '../models/products_model.dart';
import 'products_repo.dart';

class ProductsRepoImpl implements ProductsRepo {
  final Dio dio;

  ProductsRepoImpl(this.dio);

  @override
  Future<List<Product>> getProductsByCategory(int categoryId) async {
    final Box<Product> productBox = Hive.box<Product>('productsBox');

    // 🔹 تحسين الأوفلاين: البحث في Hive أولاً قبل أي طلب إنترنت
    List<Product> cachedProducts = categoryId == -1 
        ? productBox.values.toList() 
        : productBox.values.where((p) => p.categoryId == categoryId).toList();

    if (cachedProducts.isNotEmpty) {
      print('ProductsRepo: تم جلب ${cachedProducts.length} منتج من Hive (Offline First)');
      return cachedProducts;
    }

    try {
      final username = CacheHelper.getData('username') as String?;
      final password = CacheHelper.getData('password') as String?;

      if (username == null || password == null) {
        throw Exception('User not logged in');
      }

      final response = await dio.post(
        'https://api.yourdomain.com/api/login',
        data: {
          'Username': username,
          'UserPassword': password,
        },
      );

      if (response.statusCode == 200) {
        final brands = response.data['brands'] as List<dynamic>? ?? [];
        final List<Product> products = [];

        for (final brand in brands) {
          final List categories = brand['categories'] ?? [];
          for (final category in categories) {
            if (categoryId == -1 || category['id'] == categoryId) {
              final List prods = category['products'] ?? [];
              products.addAll(prods.map((e) => Product.fromJson(e)).toList());
            }
          }
        }

        // تحديث Hive
        for (var product in products) {
          await productBox.put(product.id, product);
        }

        return products;
      } else {
        throw ('Failed to fetch products');
      }
    } catch (e) {
      if (cachedProducts.isNotEmpty) return cachedProducts;
      throw ('لا توجد بيانات ');
    }
  }
}
