import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import '../../../../../core/utils/cache_helper.dart';
import '../../models/filter_company_model.dart';
import 'company_repo.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:sales_rep2/Features/products/data/models/products_model.dart';
import 'package:sales_rep2/Features/Order/data/models/brand_model.dart';
import 'package:sales_rep2/Features/categories/data/models/category_model.dart';

class HomeCompanyRepositoryImpl implements HomeCompanyRepository {
  final Dio dio;

  static const String baseUrl = 'https://makeup2.shorakaa-sy.com/public/api';

  HomeCompanyRepositoryImpl(this.dio);

  @override
  Future<List<CompanyVisit>> fetchCompanies() async {
    final username = CacheHelper.getData('username') as String?;
    final password = CacheHelper.getData('password') as String?;

    if (username == null || password == null) throw Exception('User not logged in');

    try {
      final response = await dio.post(
        '$baseUrl/login',
        data: {
          'Username': username,
          'UserPassword': password,
        },
      );

      if (response.statusCode == 200) {
        // تحديث المناطق (Areas) عند كل عملية جلب للبيانات لضمان المزامنة
        if (response.data['address'] != null) {
          final List<String> addresses = List<String>.from(response.data['address']);
          final areasBox = Hive.box<String>('areasBox');
          await areasBox.clear();
          await areasBox.addAll(addresses);
        }

        final List list = response.data['seller']['seller_time'] ?? [];
        return list.map((json) => CompanyVisit.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch companies');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> refreshAllData() async {
    final sellerId = CacheHelper.getData('seller_id');
    if (sellerId == null) return;

    final productBox = Hive.box<Product>('productsBox');
    final brandBox = Hive.box<Brand>('brandsBox');
    final categoryBox = Hive.box<Category>('categoriesBox');
    final visitsBox = Hive.box<CompanyVisit>('visitsBox');

    try {
      if (kDebugMode) print('Starting Optimized Global Sync...');

      // 🔹 تنفيذ طلبين في نفس الوقت لتوفير الوقت
      final List<dynamic> results = await Future.wait([
        dio.post(
          '$baseUrl/RefreshData',
          data: {'sellerid': sellerId},
          options: Options(
            sendTimeout: const Duration(seconds: 45), 
            receiveTimeout: const Duration(seconds: 45),
          ),
        ),
        fetchCompanies().catchError((e) => <CompanyVisit>[]), // استدعاء fetchCompanies سيقوم بتحديث المناطق أيضاً
      ]);

      final Response response = results[0];
      final List<CompanyVisit> companies = results[1];

      if (response.statusCode == 200 && response.data['success'] == 1) {
        final data = response.data;
        
        // تحديث المناطق أيضاً من RefreshData إذا كانت موجودة (للاحتياط)
        if (data['address'] != null) {
          final List<String> addresses = List<String>.from(data['address']);
          final areasBox = Hive.box<String>('areasBox');
          await areasBox.clear();
          await areasBox.addAll(addresses);
        }

        final List brandsList = data['brands'] ?? [];
        
        Map<int, Brand> brandsMap = {};
        Map<int, Category> categoriesMap = {};
        Map<int, Product> productsMap = {};

        int globalProductIndex = 0;
        for (var bJson in brandsList) {
          final brand = Brand.fromJson(bJson);
          brandsMap[brand.id] = brand;
          
          final List? cList = bJson['categories'];
          if (cList != null) {
            for (var cJson in cList) {
              final category = Category.fromJson(cJson, brandId: brand.id);
              categoriesMap[category.id] = category;
              
              final List? pList = cJson['products'];
              if (pList != null) {
                for (var pJson in pList) {
                  if (pJson is Map<String, dynamic>) {
                    pJson['category_id'] = category.id;
                    final product = Product.fromJson(pJson, index: globalProductIndex++);
                    productsMap[product.id] = product;
                  }
                }
              }
            }
          }
        }

        if (brandsMap.isNotEmpty) {
          await brandBox.clear();
          await brandBox.putAll(brandsMap);
        }

        if (categoriesMap.isNotEmpty) {
          await categoryBox.clear();
          await categoryBox.putAll(categoriesMap);
        }

        if (productsMap.isNotEmpty) {
          await productBox.clear();
          await productBox.putAll(productsMap);
        }

        if (companies.isNotEmpty) {
          await visitsBox.clear();
          await visitsBox.addAll(companies);
        }

        final serverTime = await checkProductUpdate();
        await CacheHelper.saveData(key: 'last_sync_time', value: serverTime.isNotEmpty ? serverTime : DateTime.now().toString());
        
        if (kDebugMode) print('Optimized Global Sync COMPLETED.');
      }
    } catch (e) {
      if (kDebugMode) print('Global Sync Error: $e');
      throw Exception('فشل في مزامنة البيانات، يرجى التأكد من استقرار الإنترنت');
    }
  }

  @override
  Future<String> checkProductUpdate() async {
    try {
      final response = await dio.post('$baseUrl/CheckProduct');
      if (response.statusCode == 200) {
        return response.data.toString().trim();
      }
      return "";
    } catch (e) {
      return "";
    }
  }
}
