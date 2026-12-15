import 'package:hive/hive.dart';
import 'product_features_model.dart';

part 'products_model.g.dart';

@HiveType(typeId: 3)
class Product extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String image;
  @HiveField(3)
  final num price;
  @HiveField(4)
  final num priceF;
  @HiveField(5)
  final int categoryId;
  @HiveField(6)
  final List<ProductFeature> features;
  @HiveField(7)
  final String? priceType;
  @HiveField(8)
  final int sortOrder;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.priceF,
    required this.categoryId,
    required this.features,
    this.priceType,
    this.sortOrder = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json, {int? index}) {
    int? explicitSort;

    // 1. القراءة المباشرة من كائن المنتج الأساسي
    for (var key in ['sort', 'sort_order', 'order', 'sort_order_index']) {
      if (json[key] != null) {
        final val = int.tryParse(json[key].toString());
        if (val != null) {
          explicitSort = val;
          break;
        }
      }
    }

    // 2. القراءة من كائن pivot المفصلي إذا وجد
    if (explicitSort == null && json['pivot'] != null && json['pivot'] is Map) {
      final pivotMap = json['pivot'] as Map;
      for (var key in ['sort', 'sort_order', 'order']) {
        if (pivotMap[key] != null) {
          final pSort = int.tryParse(pivotMap[key].toString());
          if (pSort != null) {
            explicitSort = pSort;
            break;
          }
        }
      }
    }

    final finalSort = explicitSort ?? (index ?? 0);

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name_ar'] ?? json['name'] ?? '',
      image: json['image'] ?? '',
      price: json['price'] ?? 0,
      priceF: json['price_f'] ?? 0,
      categoryId: (json['category_id'] as num?)?.toInt() ?? 0,
      priceType: json['price_type'] ?? json['currency'] ?? json['price_unit'] ?? 'ل.س',
      sortOrder: finalSort,
      features: json['features'] != null
          ? List<ProductFeature>.from(
        json['features'].map((x) => ProductFeature.fromJson(x)),
      )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'price_f': priceF,
      'category_id': categoryId,
      'price_type': priceType,
      'sort_order': sortOrder,
      'features': features.map((x) => x.toJson()).toList(),
    };
  }
}
