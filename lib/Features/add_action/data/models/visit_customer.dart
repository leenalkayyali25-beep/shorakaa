import 'package:hive/hive.dart';

part 'visit_customer.g.dart';
@HiveType(typeId: 6)
class VisitCustomer extends HiveObject {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String address;
  @HiveField(3)
  final String number;
  @HiveField(4)
  final String mobileNumber;
  @HiveField(5)
  final bool stand;
  @HiveField(6)
  final String? lat;
  @HiveField(7)
  final String? lng;
  @HiveField(8)
  final String? taxNo;
  @HiveField(9)
  final String? commercialNo;

  VisitCustomer({
    required this.id,
    required this.name,
    required this.address,
    required this.number,
    required this.mobileNumber,
    required this.stand,
    this.lat,
    this.lng,
    this.taxNo,
    this.commercialNo,
  });

  factory VisitCustomer.fromJson(Map<String, dynamic> json) {
    return VisitCustomer(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      number: json['number'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      stand: json['stand'] == true || json['stand'] == 1,
      lat: json['lat']?.toString(),
      lng: json['lng']?.toString(),
      taxNo: json['tax_no']?.toString(),
      commercialNo: json['commercial_no']?.toString(),
    );
  }
}
