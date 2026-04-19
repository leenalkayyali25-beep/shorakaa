// lib/Features/authentication/data/models/seller_model.dart
import 'customer_model.dart';
import 'seller_time_model.dart';

class SellerModel {
  final int id;
  final String name;
  final String username;
  final String phone;
  final String password;
  final int status;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final String registerId;
  final int userId;
  final List<SellerTimeModel> sellerTime;
  final List<CustomerModel> customers;

  SellerModel({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    required this.password,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.registerId,
    required this.userId,
    required this.sellerTime,
    required this.customers,
  });

  factory SellerModel.fromJson(Map<String, dynamic> json) => SellerModel(
    id: json['id'],
    name: json['name'],
    username: json['username'],
    phone: json['phone'],
    password: json['password'],
    status: json['status'],
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
    deletedAt: json['deleted_at'],
    registerId: json['register_id'],
    userId: json['user_id'],
    sellerTime: json['seller_time'] != null
        ? List<SellerTimeModel>.from(
        json['seller_time'].map((x) => SellerTimeModel.fromJson(x)))
        : [],
    // sellerTime: json['SellerTime'] != null
    //     ? List<SellerTimeModel>.from(
    //     json['SellerTime'].map((x) => SellerTimeModel.fromJson(x)))
    //     : [],
    customers: json['customers'] != null
        ? List<CustomerModel>.from(
        json['customers'].map((x) => CustomerModel.fromJson(x)))
        : [],
  );
}
