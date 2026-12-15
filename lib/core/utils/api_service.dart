// lib/core/utils/api_service.dart
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import 'app_constants.dart'; // استيراد ملف الثوابت

class ApiService {
  final Dio _dio;
  // استخدام الثابت بدلاً من الرابط المباشر
  final String baseUrl = AppConstants.baseUrl;

  ApiService(Dio dio)
      : _dio = dio..options = BaseOptions(
    baseUrl: AppConstants.baseUrl.endsWith('/')
        ? AppConstants.baseUrl
        : '${AppConstants.baseUrl}/',
    headers: {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
  ) {
    if (!kIsWeb && kDebugMode) {
      final adapter = _dio.httpClientAdapter;
      if (adapter is IOHttpClientAdapter) {
        adapter.onHttpClientCreate = (HttpClient client) {
          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
          return client;
        };
      }
    }
  }

  String _formatEndPoint(String endPoint) {
    if (endPoint.startsWith('http://') || endPoint.startsWith('https://')) {
      return endPoint;
    }
    return endPoint.startsWith('/') ? endPoint.substring(1) : endPoint;
  }

  // POST request
  Future<Response> post({
    required String endPoint,
    required dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        _formatEndPoint(endPoint),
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
        _formatEndPoint(endPoint),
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
