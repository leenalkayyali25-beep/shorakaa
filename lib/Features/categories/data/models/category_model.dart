// class Category {
//   final int id;
//   final String name;
//
//   Category({
//     required this.id,
//     required this.name,
//   });
//
//   factory Category.fromJson(Map<String, dynamic> json) {
//     return Category(
//       id: json['id'],
//       name: json['name'],
//     );
//   }
// }

import 'package:hive/hive.dart';
// [تعديل] استيراد موديل المنتجات ليتمكن الموديل من التعرف عليه وتخزينه
import 'package:sales_rep2/Features/products/data/models/products_model.dart';

part 'category_model.g.dart';

@HiveType(typeId: 2)
class Category extends HiveObject {

  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int? brandId;

  // [تعديل] إضافة حقل المنتجات لاستيعاب البيانات المتداخلة من السيرفر (Refresh)
  @HiveField(3)
  final List<Product> products;

  Category({
    required this.id,
    required this.name,
    this.brandId,
    required this.products, // [تعديل]
  });

  factory Category.fromJson(Map<String, dynamic> json, {int? brandId}) {
    // [تعديل] تحويل قائمة المنتجات القادمة داخل الـ JSON الخاص بالتصنيف
    var productList = json['products'] as List? ?? [];
    List<Product> productsItems = productList.map((i) => Product.fromJson(i)).toList();

    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      brandId: brandId ?? json['brand_id'],
      products: productsItems, // [تعديل] ربط المنتجات المستخرجة بالتصنيف
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand_id': brandId,
      // [تعديل] تحويل المنتجات أيضاً إلى Json عند الحاجة
      'products': products.map((e) => e.toJson()).toList(),
    };
  }
}