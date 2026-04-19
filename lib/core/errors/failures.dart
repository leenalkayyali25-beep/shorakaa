import 'package:dio/dio.dart';

// الكلاس الأساسي للأخطاء
abstract class Failure {
  final String errMessage;
  Failure(this.errMessage);
}

// كلاس خاص بالأخطاء المتعلقة بالسيرفر أو الشبكة
class ServerFailure extends Failure {
  ServerFailure(super.errMessage);

  // تحويل أخطاء Dio إلى ServerFailure
  factory ServerFailure.fromDiorError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
        return ServerFailure('هناك مشكلة في السيرفر');
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return ServerFailure('الرجاء التأكد من اتصالك بالانترنت');
      case DioExceptionType.badResponse:
        return ServerFailure.fromResponse(
          dioError.response!.statusCode!,
          dioError.response!.data,
        );
    }
  }

  // تحويل ردود السيرفر إلى رسالة خطأ مناسبة
  factory ServerFailure.fromResponse(int statusCode, dynamic response) {
    if (statusCode == 404) {
      return ServerFailure('طلبك غير موجود');
    } else if (statusCode == 500) {
      return ServerFailure('هناك مشكلة في السيرفر');
    } else if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
      // التأكد أن response يحتوي على البيانات المطلوبة
      if (response is Map && response['error'] != null && response['error']['message'] != null) {
        return ServerFailure(response['error']['message']);
      }
      return ServerFailure('هناك خطأ في الطلب');
    } else {
      return ServerFailure('هناك مشكلة في السيرفر الرجاء المحاولة لاحقاً');
    }
  }
}
