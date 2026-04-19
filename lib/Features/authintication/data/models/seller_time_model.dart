// lib/Features/authentication/data/models/seller_time_model.dart
class SellerTimeModel {
  final int id;
  final String name;
  final String address;
  final String number;
  final String mobileNumber;
  final String day;
  final int orderType;

  SellerTimeModel({
    required this.id,
    required this.name,
    required this.address,
    required this.number,
    required this.mobileNumber,
    required this.day,
    required this.orderType,
  });

  factory SellerTimeModel.fromJson(Map<String, dynamic> json) =>
      SellerTimeModel(
        id: json['id'],
        name: json['name'],
        address: json['address'],
        number: json['number'],
        mobileNumber: json['mobile_number'],
        day: json['day'],
        orderType: json['orderType'],
      );
}
