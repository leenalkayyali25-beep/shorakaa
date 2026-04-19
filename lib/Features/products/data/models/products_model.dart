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

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.priceF,
    required this.categoryId,
    required this.features,
    this.priceType,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name_ar'] ?? json['name'] ?? '',
      image: json['image'] ?? '',
      price: json['price'] ?? 0,
      priceF: json['price_f'] ?? 0,
      categoryId: json['category_id'],
      // [تعديل] التحقق من مفاتيح بديلة قد يرسلها السيرفر
      priceType: json['price_type'] ?? json['currency'] ?? json['price_unit'] ?? 'ل.س', 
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
      'features': features.map((x) => x.toJson()).toList(),
    };
  }
}
