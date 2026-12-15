import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/products/data/models/products_model.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'products_repo.dart';

class ProductsRepoImpl implements ProductsRepo {
  final Dio dio;

  ProductsRepoImpl(this.dio);

  int _compareProducts(Product a, Product b) {
    final cmp = a.sortOrder.compareTo(b.sortOrder);
    if (cmp != 0) return cmp;
    return a.id.compareTo(b.id);
  }

  @override
  Future<List<Product>> getProductsByCategory(int categoryId) async {
    final Box<Product> productBox = Hive.box<Product>('productsBox');

    // المنتجات المخزنة محلياً مرتبة بحسب sortOrder
    List<Product> cachedProducts = categoryId == -1
        ? productBox.values.toList()
        : productBox.values.where((p) => p.categoryId == categoryId).toList();

    cachedProducts.sort(_compareProducts);

    try {
      final username = CacheHelper.getData('username') as String?;
      final password = CacheHelper.getData('password') as String?;

      if (username == null || password == null) {
        if (cachedProducts.isNotEmpty) return cachedProducts;
        throw Exception('User not logged in');
      }

      final response = await dio.post(
        'https://makeup2.shorakaa-sy.com/public/api/login',
        data: {
          'Username': username,
          'UserPassword': password,
        },
      );

      if (response.statusCode == 200) {
        final brands = response.data['brands'] as List<dynamic>? ?? [];
        final Map<int, Product> productsMap = {};

        int globalProductIndex = 0;
        for (final brand in brands) {
          final List categories = brand['categories'] ?? [];
          for (final category in categories) {
            final catId = (category['id'] as num?)?.toInt() ?? 0;
            final List prods = category['products'] ?? [];

            for (var pJson in prods) {
              if (pJson is Map<String, dynamic>) {
                final index = globalProductIndex++;

                if (categoryId == -1 || catId == categoryId) {
                  pJson['category_id'] = catId;
                  final product = Product.fromJson(pJson, index: index);
                  productsMap[product.id] = product;
                }
              }
            }
          }
        }

        // حذف أية منتجات قديمة في هذا القسم محلياً لإحلال البيانات الفرش بحقل الـ sort الجديد
        final staleKeys = productBox.values
            .where((p) => categoryId == -1 || p.categoryId == categoryId)
            .map((p) => p.id)
            .where((id) => !productsMap.containsKey(id))
            .toList();
        await productBox.deleteAll(staleKeys);

        // تحديث البيانات في Hive
        if (productsMap.isNotEmpty) {
          await productBox.putAll(productsMap);
        }

        final result = productsMap.values.toList()..sort(_compareProducts);

        return result.isNotEmpty ? result : cachedProducts;
      } else {
        if (cachedProducts.isNotEmpty) return cachedProducts;
        throw ('فشل جلب المنتجات');
      }
    } catch (e) {
      if (cachedProducts.isNotEmpty) return cachedProducts;
      throw ('تعذر جلب المنتجات');
    }
  }
}
