import 'seller_model.dart';

class LoginResponseModel {
  final int success;
  final SellerModel seller;
  final List<String> addresses;

  LoginResponseModel({
    required this.success,
    required this.seller,
    required this.addresses,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) => LoginResponseModel(
    success: json['success'],
    seller: SellerModel.fromJson(json['seller']),
    addresses: json['address'] != null ? List<String>.from(json['address']) : [],
  );
}
