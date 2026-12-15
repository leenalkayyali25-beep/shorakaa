import 'package:dio/dio.dart';
import '../models/customer_models.dart';
import 'customer_repo.dart';

class AddCustomerRepositoryImpl implements AddCustomerRepository {
  final Dio dio;

  AddCustomerRepositoryImpl(this.dio);

  @override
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
  }) async {
    final requestBody = {
      "name": name,
      "address": address,
      "mobile": mobile,
      "phone": phone,
      "sellerId": sellerId,
      "stand": stand,
      "lat": lat.toString(),
      "lng": lng.toString(),
      "buyerName": buyerName,
      "days": days,
      "tax_no": taxNo,
      "commercial_no": commercialNo,
      "full_address": fullAddress,
    };

    try {
      final response = await dio.post(
      
        'https://makeup2.shorakaa-sy.com/public/api/addclient',
        data: requestBody,
        options: Options(
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );

      if (response.statusCode == 200) {
        return AddCustomerResponse.fromJson(response.data);
      } else {
        throw Exception('فشل إضافة العميل');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw Exception('انتهت مهلة الاتصال بالسيرفر، يرجى المحاولة لاحقاً');
      }
      throw Exception(e.response?.data['msg'] ?? 'حدث خطأ أثناء إضافة عميل,يرجى التأكد من الاتصال بالإنترنت');
    } catch (e) {
      throw Exception('خطأ غير متوقع');
    }
  }
}
