import 'package:hive/hive.dart';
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

  @HiveField(3)
  final List<Product> products;

  Category({
    required this.id,
    required this.name,
    this.brandId,
    required this.products,
  });

  factory Category.fromJson(Map<String, dynamic> json, {int? brandId}) {
    var productList = json['products'] as List? ?? [];
    List<Product> productsItems = [];
    for (int i = 0; i < productList.length; i++) {
      final pItem = productList[i];
      if (pItem is Map<String, dynamic>) {
        productsItems.add(Product.fromJson(pItem, index: i));
      }
    }
    productsItems.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      brandId: brandId ?? json['brand_id'],
      products: productsItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand_id': brandId,
      'products': products.map((e) => e.toJson()).toList(),
    };
  }
}
