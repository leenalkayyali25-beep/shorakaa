// class FeatureItem {
//   final int id;
//   final String name;
//
//   FeatureItem({
//     required this.id,
//     required this.name,
//   });
//
//   factory FeatureItem.fromJson(Map<String, dynamic> json) {
//     return FeatureItem(
//       id: json['id'],
//       name: json['name'],
//     );
//   }
// }
import 'package:hive/hive.dart';

part 'feature_item_model.g.dart';

@HiveType(typeId: 5)
class FeatureItem extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  FeatureItem({required this.id, required this.name});

  factory FeatureItem.fromJson(Map<String, dynamic> json) {
    return FeatureItem(
      id: json['id'],
      name: json['name'],
    );
  }

  // [إضافة] دالة toJson لتحويل العنصر إلى Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}