import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import 'package:sales_rep2/Features/Order/data/repos/repos/order_repo.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_state.dart';


class VisitCubit extends Cubit<VisitState> {
  final VisitRepository visitRepository;

  int? _customerId;
  String? _customerName;

  Timer? _timer;
  int _seconds = 0;
  DateTime? _startDateTime;

  VisitCubit(this.visitRepository) : super(VisitInitial());

  void startVisitTimer(int customerId, String customerName) {
    _customerId = customerId;
    _customerName = customerName;

    _seconds = 0;
    _startDateTime = DateTime.now();
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds++;
      emit(VisitTimerUpdated(_seconds));
    });
  }

  String get startTimeFormatted =>
      DateFormat('yyyy-MM-dd HH:mm').format(
        _startDateTime ?? DateTime.now(),
      );

  int get currentSeconds => _seconds;
  int? get currentCustomerId => _customerId;

  Future<void> submitVisit({
    required int sellerId,
    required String note,
    required List<Map<String, dynamic>> cartItems,
    int? manualCustomerId,
    String? manualCustomerName,
  }) async {
    final targetCustomerId = manualCustomerId ?? _customerId;
    final targetCustomerName = manualCustomerName ?? _customerName;

    if (targetCustomerId == null) {
      emit(VisitError("لا يوجد عميل محدد"));
      return;
    }

    emit(VisitLoading());

    try {
      final String startStr = startTimeFormatted;
      final String endStr = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());

      final formattedProducts = cartItems.map((item) {
        return {
          "id": item["id"] ?? 0,
          "name": item["name"] ?? "مادة مجهولة",
          "quantity": item["quantity"] ?? 1,
          "detail": item["unitName"]?.toString() ?? "-",
        };
      }).toList();

      final requestModel = OrderModel(
        sellerId: sellerId,
        customerId: targetCustomerId,
        customerName: targetCustomerName,
        note: note,
        start: startStr,
        end: endStr,
        products: formattedProducts.map((p) => ProductOrderModel(
          productId: p["id"],
          productName: p["name"],
          quantity: p["quantity"],
          detail: p["detail"],
        )).toList(),
      );

      final result = await visitRepository.saveVisit(requestModel);

      if (result['status'] == "offline") {
        _timer?.cancel();
        emit(VisitSuccess(result['message'] ?? "تم الحفظ أوفلاين بنجاح"));
        return;
      }

      if (result['status'] == 1) {
        _timer?.cancel();
        emit(VisitSuccess(result['msg'] ?? "تم الإرسال بنجاح"));

        final prefs = await SharedPreferences.getInstance();
        final existing = prefs.getStringList('sentOrders') ?? [];

        final newOrder = {
          "customerId": targetCustomerId,
          "customerName": targetCustomerName ?? "Unknown",
          "date": DateTime.now().toIso8601String(),
          "note": note,
          "products": formattedProducts,
        };

        existing.insert(0, jsonEncode(newOrder));
        await prefs.setStringList('sentOrders', existing);

      } else {
        emit(VisitError(result['msg'] ?? "فشل الحفظ"));
      }
    } catch (e) {
      emit(VisitError(e.toString()));
    }
  }

  // جلب الطلبات المرسلة مع دعم جلب كافة الصفحات وتخزينها
  Future<void> fetchSentOrders(int sellerId, {int page = 1, bool syncAll = false}) async {
    emit(FetchSentOrdersLoading());
    try {
      if (syncAll) {
        // جلب الصفحة الأولى لمعرفة العدد الإجمالي
        final firstPage = await visitRepository.fetchSentOrders(sellerId, page: 1);
        int totalOrders = firstPage.total;
        
        // الصفحة الواحدة تحتوي عادة 15 طلباً
        int lastPage = (totalOrders / 15).ceil();

        // جلب بقية الصفحات وتخزينها تراكمياً في الـ Cache
        for (int p = 2; p <= lastPage; p++) {
          await visitRepository.fetchSentOrders(sellerId, page: p);
        }

        // إعادة تحميل كل شيء من الـ Cache (الـ Repository سيتكفل بالترتيب)
        final allCached = await visitRepository.fetchSentOrders(sellerId, page: 1);
        emit(FetchSentOrdersSuccess(
          orders: allCached.data,
          total: allCached.total,
          currentPage: 1,
          lastPage: 1,
        ));
      } else {
        final response = await visitRepository.fetchSentOrders(sellerId, page: page);
        emit(FetchSentOrdersSuccess(
          orders: response.data,
          total: response.total,
          currentPage: page,
          lastPage: (response.total / 15).ceil(),
        ));
      }
    } catch (e) {
      emit(FetchSentOrdersError(e.toString()));
    }
  }

  void stopVisitTimer() {
    _timer?.cancel();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
