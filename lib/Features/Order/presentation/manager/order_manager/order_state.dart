import '../../../data/models/sent_order_model.dart';

abstract class VisitState {}

class VisitInitial extends VisitState {}
class VisitLoading extends VisitState {}

class VisitTimerUpdated extends VisitState {
  final int seconds;
  VisitTimerUpdated(this.seconds);
}

class VisitSuccess extends VisitState {
  final String message;
  VisitSuccess(this.message);
}

class VisitError extends VisitState {
  final String errorMessage;
  VisitError(this.errorMessage);
}

// [تعديل] حالات جلب الطلبات المرسلة مع دعم الترقيم
class FetchSentOrdersLoading extends VisitState {}

class FetchSentOrdersSuccess extends VisitState {
  final List<SentOrderModel> orders;
  final int total;
  final int currentPage;
  final int lastPage;

  FetchSentOrdersSuccess({
    required this.orders,
    required this.total,
    required this.currentPage,
    required this.lastPage,
  });
}

class FetchSentOrdersError extends VisitState {
  final String errorMessage;
  FetchSentOrdersError(this.errorMessage);
}
