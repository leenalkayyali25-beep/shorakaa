// class OrderModel {
//   final int sellerId;
//   final int customerId;
//   final String note;
//   final String start;
//   final String end;
//   final List<ProductOrderModel> products;
//
//   OrderModel({
//     required this.sellerId,
//     required this.customerId,
//     required this.note,
//     required this.start,
//     required this.end,
//     required this.products,
//   });
//
//   OrderModel copyWith({
//     int? sellerId,
//     int? customerId,
//     String? note,
//     String? start,
//     String? end,
//     List<ProductOrderModel>? products,
//   }) {
//     return OrderModel(
//       sellerId: sellerId ?? this.sellerId,
//       customerId: customerId ?? this.customerId,
//       note: note ?? this.note,
//       start: start ?? this.start,
//       end: end ?? this.end,
//       products: products ?? this.products,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "sellerId": sellerId,
//       "customerId": customerId,
//       "note": note.trim(),
//       "start": start,
//       "end": end,
//       "product": products.isNotEmpty
//           ? products.map((x) => x.toJson()).toList()
//           : [],
//     };
//   }
//
//   @override
//   String toString() {
//     return toJson().toString();
//   }
// }
//
// class ProductOrderModel {
//   final int productId;
//   final int quantity;
//   final String detail;
//
//   ProductOrderModel({
//     required this.productId,
//     required this.quantity,
//     required this.detail,
//   });
//
//   ProductOrderModel copyWith({
//     int? productId,
//     int? quantity,
//     String? detail,
//   }) {
//     return ProductOrderModel(
//       productId: productId ?? this.productId,
//       quantity: quantity ?? this.quantity,
//       detail: detail ?? this.detail,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "product_id": productId,
//       "quantity": quantity,
//       "detail": detail.trim().isEmpty ? "-" : detail.trim(),
//     };
//   }
//
//   @override
//   String toString() {
//     return toJson().toString();
//   }
// }
//
//
import 'package:hive/hive.dart';


part 'create_order_model.g.dart';

@HiveType(typeId: 7)
class OrderModel extends HiveObject {
  @HiveField(0)
  final int sellerId;
  @HiveField(1)
  final int customerId;
  @HiveField(2)
  final String note;
  @HiveField(3)
  final String start;
  @HiveField(4)
  final String end;
  @HiveField(5)
  final List<ProductOrderModel> products;

  // [إضافة] حقل اختياري لتخزين اسم العميل للعرض في القائمة فقط
  @HiveField(6)
  final String? customerName;

  OrderModel({
    required this.sellerId,
    required this.customerId,
    required this.note,
    required this.start,
    required this.end,
    required this.products,
    this.customerName,
  });

  OrderModel copyWith({
    int? sellerId,
    int? customerId,
    String? note,
    String? start,
    String? end,
    List<ProductOrderModel>? products,
    String? customerName,
  }) {
    return OrderModel(
      sellerId: sellerId ?? this.sellerId,
      customerId: customerId ?? this.customerId,
      note: note ?? this.note,
      start: start ?? this.start,
      end: end ?? this.end,
      products: products ?? this.products,
      customerName: customerName ?? this.customerName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "sellerId": sellerId,
      "customerId": customerId,
      "note": note.trim(),
      "start": start,
      "end": end,
      "product": products.isNotEmpty
          ? products.map((x) => x.toJson()).toList()
          : [],
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }
}

@HiveType(typeId: 8) // [تعديل] تعريف موديل المنتجات داخل الطلبية كـ HiveType
class ProductOrderModel extends HiveObject {
  @HiveField(0)
  final int productId;
  @HiveField(1)
  final int quantity;
  @HiveField(2)
  final String detail;

  // [إضافة] حقل اختياري لتخزين اسم المنتج للعرض في التفاصيل أوفلاين
  @HiveField(3)
  final String? productName;

  ProductOrderModel({
    required this.productId,
    required this.quantity,
    required this.detail,
    this.productName,
  });

  ProductOrderModel copyWith({
    int? productId,
    int? quantity,
    String? detail,
    String? productName,
  }) {
    return ProductOrderModel(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      detail: detail ?? this.detail,
      productName: productName ?? this.productName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "product_id": productId,
      "quantity": quantity,
      "detail": detail.trim().isEmpty ? "-" : detail.trim(),
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }
}