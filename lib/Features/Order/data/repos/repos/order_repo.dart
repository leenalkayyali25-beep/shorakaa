import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import '../../models/sent_order_model.dart';

abstract class VisitRepository {
  Future<Map<String, dynamic>> saveVisit(
      OrderModel visitRequest,
      );

  // [تعديل] جلب الطلبات المرسلة مع دعم الترقيم
  Future<SentOrderResponse> fetchSentOrders(int sellerId, {int page = 1});
}
