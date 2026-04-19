// lib/core/utils/api_service.dart
import 'package:dio/dio.dart';
import 'app_constants.dart'; // استيراد ملف الثوابت

class ApiService {
  final Dio _dio;
  // استخدام الثابت بدلاً من الرابط المباشر
  final String baseUrl = AppConstants.baseUrl;

  ApiService(Dio dio)
      : _dio = dio..options = BaseOptions(
    baseUrl: AppConstants.baseUrl,
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
  );

  // POST request
  Future<Response> post({
    required String endPoint,
    required dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        endPoint,
        data: data,
        options: options,
      );
      return response;
    } catch (e) {
      print(' ApiService POST error: $e');
      rethrow;
    }
  }

  // GET request
  Future<Response> get({
    required String endPoint,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get(
        endPoint,
        options: Options(
          headers: headers,
        ),
      );
      return response;
    } catch (e) {
      print(' ApiService GET error: $e');
      rethrow;
    }
  }
}
