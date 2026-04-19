// class Brand {
//   final int id;
//   final String name;
//   final String image;
//
//   Brand({
//     required this.id,
//     required this.name,
//     required this.image,
//   });
//
//   factory Brand.fromJson(Map<String, dynamic> json) {
//     return Brand(
//       id: json['id'],
//       name: json['name'],
//       image: json['image'],
//     );
//   }
  //new
// // لتحويله إلى Map للتخزين في Hive
//   Map<String, dynamic> toMap() {
//     return {
//       'id': id,
//       'name': name,
//       'image': image,
//     };
//   }
//
//   // لاسترجاعه من Hive
//   factory Brand.fromMap(Map<String, dynamic> map) {
//     return Brand(
//       id: map['id'],
//       name: map['name'],
//       image: map['image'],
//     );
//   }
// }
import 'package:hive/hive.dart';
// [تعديل] استيراد موديل التصنيفات ليتمكن الموديل من التعرف عليه
import 'package:sales_rep2/Features/categories/data/models/category_model.dart';

part 'brand_model.g.dart';

@HiveType(typeId: 1)
class Brand extends HiveObject {

  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String image;

  // [تعديل] إضافة حقل التصنيفات لاستيعاب البيانات المتداخلة من السيرفر
  @HiveField(3)
  final List<Category> categories;

  Brand({
    required this.id,
    required this.name,
    required this.image,
    required this.categories, // [تعديل]
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    // [تعديل] تحويل قائمة التصنيفات القادمة داخل الماركة
    var categoryList = json['categories'] as List? ?? [];
    List<Category> categoriesItems = categoryList.map((i) => Category.fromJson(i)).toList();

    return Brand(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      categories: categoriesItems, // [تعديل] ربط التصنيفات بالماركة
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      // [تعديل] تحويل التصنيفات أيضاً إلى Json
      'categories': categories.map((e) => e.toJson()).toList(),
    };
  }
}

