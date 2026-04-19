// lib/Features/authentication/data/models/customer_model.dart
class CustomerModel {
  final int id;
  final String name;
  final String address;
  final String number;
  final String mobileNumber;

  CustomerModel({
    required this.id,
    required this.name,
    required this.address,
    required this.number,
    required this.mobileNumber,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    number: json['number'],
    mobileNumber: json['mobile_number'],
  );
}


