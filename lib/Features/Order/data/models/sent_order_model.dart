import 'package:hive/hive.dart';

part 'sent_order_model.g.dart';

@HiveType(typeId: 10)
class SentOrderResponse extends HiveObject {
  @HiveField(0)
  final List<SentOrderModel> data;
  @HiveField(1)
  final int total;

  SentOrderResponse({required this.data, required this.total});

  factory SentOrderResponse.fromJson(Map<String, dynamic> json) {
    return SentOrderResponse(
      data: (json['data'] as List).map((i) => SentOrderModel.fromJson(i)).toList(),
      total: json['total'] ?? 0,
    );
  }
}

@HiveType(typeId: 11)
class SentOrderModel extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String start;
  @HiveField(2)
  final String? note;
  @HiveField(3)
  final num price;
  @HiveField(4)
  final String date;
  @HiveField(5)
  final List<SentProductModel> products;
  @HiveField(6)
  final SentCustomerModel customer;

  SentOrderModel({
    required this.id,
    required this.start,
    this.note,
    required this.price,
    required this.date,
    required this.products,
    required this.customer,
  });

  factory SentOrderModel.fromJson(Map<String, dynamic> json) {
    return SentOrderModel(
      id: json['id'] ?? 0,
      start: json['start'] ?? '',
      note: json['note'],
      price: json['price'] ?? 0,
      date: json['date'] ?? '',
      products: (json['products'] as List).map((i) => SentProductModel.fromJson(i)).toList(),
      customer: SentCustomerModel.fromJson(json['customer'] ?? {}),
    );
  }
}

@HiveType(typeId: 12)
class SentProductModel extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String nameAr;
  @HiveField(2)
  final num price;
  @HiveField(3)
  final num priceF;
  @HiveField(4)
  final String priceType;
  @HiveField(5)
  final String image;
  @HiveField(6)
  final SentPivotModel pivot;

  SentProductModel({
    required this.id,
    required this.nameAr,
    required this.price,
    required this.priceF,
    required this.priceType,
    required this.image,
    required this.pivot,
  });

  factory SentProductModel.fromJson(Map<String, dynamic> json) {
    return SentProductModel(
      id: json['id'] ?? 0,
      nameAr: json['name_ar'] ?? '',
      price: json['price'] ?? 0,
      priceF: json['price_f'] ?? 0,
      priceType: json['price_type'] ?? 'ل.س',
      image: json['image'] ?? '',
      pivot: SentPivotModel.fromJson(json['pivot'] ?? {}),
    );
  }
}

@HiveType(typeId: 13)
class SentPivotModel extends HiveObject {
  @HiveField(0)
  final int quantity;
  @HiveField(1)
  final String detail;

  SentPivotModel({required this.quantity, required this.detail});

  factory SentPivotModel.fromJson(Map<String, dynamic> json) {
    return SentPivotModel(
      quantity: json['quantity'] ?? 0,
      detail: json['detail'] ?? '',
    );
  }
}

@HiveType(typeId: 14)
class SentCustomerModel extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String? address;

  SentCustomerModel({required this.id, required this.name, this.address});

  factory SentCustomerModel.fromJson(Map<String, dynamic> json) {
    return SentCustomerModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'],
    );
  }
}
