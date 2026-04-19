import 'package:hive/hive.dart';

part 'filter_company_model.g.dart';

@HiveType(typeId: 20)
class CompanyVisit extends HiveObject {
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
  bool visited;
  @HiveField(9)
  bool bought;
  @HiveField(10)
  bool actionTaken;

  @HiveField(11)
  final int day;
  @HiveField(12)
  final int sort;

  CompanyVisit({
    required this.id,
    required this.name,
    required this.address,
    required this.number,
    required this.mobileNumber,
    required this.stand,
    this.lat,
    this.lng,
    required this.day,
    required this.sort,
    this.visited = false,
    this.bought = false,
    this.actionTaken = false,
  });

  factory CompanyVisit.fromJson(Map<String, dynamic> json) {
    final pivot = json['pivot'] ?? {};
    return CompanyVisit(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      number: json['number'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      stand: json['stand'] == true || json['stand'] == 1,
      lat: json['lat']?.toString(),
      lng: json['lng']?.toString(),
      day: int.tryParse(pivot['day']?.toString() ?? '0') ?? 0,
      sort: int.tryParse(pivot['sort']?.toString() ?? '0') ?? 0,
      visited: false,
      bought: false,
      actionTaken: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'number': number,
      'mobileNumber': mobileNumber,
      'stand': stand,
      'lat': lat,
      'lng': lng,
      'day': day,
      'sort': sort,
      'visited': visited,
      'bought': bought,
      'actionTaken': actionTaken,
    };
  }

  factory CompanyVisit.fromCacheJson(Map<String, dynamic> json) {
    return CompanyVisit(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      number: json['number'] ?? '',
      mobileNumber: json['mobileNumber'] ?? '',
      stand: json['stand'] ?? false,
      lat: json['lat'],
      lng: json['lng'],
      day: json['day'] ?? 0,
      sort: json['sort'] ?? 0,
      visited: json['visited'] ?? false,
      bought: json['bought'] ?? false,
      actionTaken: json['actionTaken'] ?? false,
    );
  }

  CompanyVisit copyWith({
    bool? visited,
    bool? bought,
    bool? actionTaken,
    int? day,
    int? sort,
  }) {
    return CompanyVisit(
      id: id,
      name: name,
      address: address,
      number: number,
      mobileNumber: mobileNumber,
      stand: stand,
      lat: lat,
      lng: lng,
      day: day ?? this.day,
      sort: sort ?? this.sort,
      visited: visited ?? this.visited,
      bought: bought ?? this.bought,
      actionTaken: actionTaken ?? this.actionTaken,
    );
  }
}
