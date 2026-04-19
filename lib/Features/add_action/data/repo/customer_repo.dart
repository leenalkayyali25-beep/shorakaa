import '../models/customer_models.dart';

abstract class AddCustomerRepository {
  Future<AddCustomerResponse> addCustomer({
    required String name,
    required String address,
    required String mobile,
    required String phone,
    required int sellerId,
    required int stand,
    required double lat,
    required double lng,
    required List<int> days,
    String? buyerName,
    String? taxNo,
    String? commercialNo,
    String? fullAddress,
  });
}
