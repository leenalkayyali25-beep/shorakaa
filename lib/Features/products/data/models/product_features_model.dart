// import 'feature_item_model.dart';
//
// class ProductFeature {
//   final int id;
//   final String name;
//   final String type;
//   final List<FeatureItem> items;
//
//   ProductFeature({
//     required this.id,
//     required this.name,
//     required this.type,
//     required this.items,
//   });
//
//   factory ProductFeature.fromJson(Map<String, dynamic> json) {
//     return ProductFeature(
//       id: json['id'],
//       name: json['name'],
//       type: json['type'],
//       items: json['feautresitem'] != null
//           ? List<FeatureItem>.from(
//         json['feautresitem'].map((x) => FeatureItem.fromJson(x)),
//       )
//           : [],
//     );
//   }
// }
//
//
import 'package:hive/hive.dart';
import 'feature_item_model.dart';

part 'product_features_model.g.dart';

@HiveType(typeId: 4)
class ProductFeature extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String type;
  @HiveField(3)
  final List<FeatureItem> items;

  ProductFeature({
    required this.id,
    required this.name,
    required this.type,
    required this.items,
  });

  factory ProductFeature.fromJson(Map<String, dynamic> json) {
    return ProductFeature(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      items: json['feautresitem'] != null
          ? List<FeatureItem>.from(
        json['feautresitem'].map((x) => FeatureItem.fromJson(x)),
      )
          : [],
    );
  }

  // [إضافة] دالة toJson لتحويل الميزة وعناصرها
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'feautresitem': items.map((x) => x.toJson()).toList(),
    };
  }
}