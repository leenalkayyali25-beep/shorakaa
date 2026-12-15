import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import 'package:sales_rep2/Features/Order/data/repos/repos/order_repo.dart';
import '../../models/sent_order_model.dart';

class VisitRepositoryImpl implements VisitRepository {
  final Dio dio;

  VisitRepositoryImpl(this.dio);

  @override
  Future<Map<String, dynamic>> saveVisit(
      OrderModel visitRequest,
      ) async {
    final Box<OrderModel> pendingBox = Hive.box<OrderModel>('pendingOrdersBox');

    try {
      final response = await dio.post(
        'https://makeup2.shorakaa-sy.com/public/api/set-order',
        data: visitRequest.toJson(),
        options: Options(
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
          },
        ),
      );

      return response.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.message?.contains('SocketException') == true) {

        await pendingBox.add(visitRequest);
        return {
          "status": "offline",
          "message": "تم حفظ الطلب في الطلبات غير المرسلة لعدم توفر إنترنت",
        };
      }

      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          throw data['msg'] ?? data['message'] ?? "فشل في حفظ الطلب";
        } else {
          throw "فشل في حفظ الطلب: ${e.response?.statusCode}";
        }
      } else {
        throw "فشل الاتصال، يرجى المحاولة لاحقاً";
      }
    } catch (e) {
      await pendingBox.add(visitRequest);
      return {
        "status": "offline",
        "message": "تم تأمين الطلب في الذاكرة المحلية (خطأ غير متوقع)",
      };
    }
  }

  @override
  Future<SentOrderResponse> fetchSentOrders(int sellerId, {int page = 1}) async {
    final Box<SentOrderModel> cacheBox = Hive.box<SentOrderModel>('sentOrdersCacheBox');

    try {
      final response = await dio.post(
        'https://makeup2.shorakaa-sy.com/public/api/getOrders?page=$page',
        data: {
          "cseller": sellerId,
        },
        options: Options(
          headers: {
            "Content-Type": "application/json",
          },
        ),
      );

      if (response.statusCode == 200) {
        final result = SentOrderResponse.fromJson(response.data);

        // تحديث الكاش المحلي بشكل تراكمي
        // نستخدم ID الطلب كمفتاح لضمان عدم التكرار وتحديث البيانات إذا تغيرت
        for (var order in result.data) {
          await cacheBox.put(order.id, order);
        }

        // ملاحظة: في حالة النجاح، نعيد بيانات الصفحة الحالية فقط كما يتوقع الـ Cubit
        return result;
      } else {
        throw "فشل في جلب الطلبات: ${response.statusCode}";
      }
    } on DioException catch (e) {
      // في حال فشل الإنترنت، جلب "كل" البيانات المخزنة تراكمياً
      if (cacheBox.isNotEmpty) {
        final List<SentOrderModel> cachedOrders = cacheBox.values.toList();
        
        // ترتيب تنازلي حسب التاريخ (الأحدث أولاً)
        cachedOrders.sort((a, b) {
          // محاولة ترتيب ذكي بناءً على الـ ID أو التاريخ
          return b.id.compareTo(a.id);
        });
        
        return SentOrderResponse(
          data: cachedOrders,
          total: cachedOrders.length,
        );
      } else {
        throw "تحقق من اتصال الإنترنت، لا توجد بيانات مخزنة";
      }
    } catch (e) {
      if (cacheBox.isNotEmpty) {
        final List<SentOrderModel> cachedOrders = cacheBox.values.toList();
        cachedOrders.sort((a, b) => b.id.compareTo(a.id));
        return SentOrderResponse(data: cachedOrders, total: cachedOrders.length);
      }
      throw "حدث خطأ غير متوقع: $e";
    }
  }
}
