// import 'package:equatable/equatable.dart';
// import '../../data/models/visit_customer.dart';
//
// abstract class VisitCustomerState extends Equatable {
//   const VisitCustomerState();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class VisitCustomerInitial extends VisitCustomerState {}
//
// class VisitCustomerLoading extends VisitCustomerState {}
//
// class VisitCustomerLoaded extends VisitCustomerState {
//   final List<VisitCustomer> customers;
//   const VisitCustomerLoaded(this.customers);
//
//   @override
//   List<Object?> get props => [customers];
// }
//
// class VisitCustomerError extends VisitCustomerState {
//   final String message;
//   const VisitCustomerError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }
//
//
// class VisitCustomerSelected extends VisitCustomerState {
//   final int customerId;
//   final String customerName;
//   final String customerAddress;
//
//   const VisitCustomerSelected(this.customerId, this.customerName, this.customerAddress);
//
//   @override
//   List<Object?> get props => [customerId, customerName, customerAddress];
// }
import 'package:equatable/equatable.dart';
import '../../data/models/visit_customer.dart';

abstract class VisitCustomerState extends Equatable {
  const VisitCustomerState();

  @override
  List<Object?> get props => [];
}

class VisitCustomerInitial extends VisitCustomerState {}

class VisitCustomerLoading extends VisitCustomerState {}

class VisitCustomerLoaded extends VisitCustomerState {
  final List<VisitCustomer> customers;
  final int? selectedId; // 🔹 تم إضافة المعرف المختار هنا

  const VisitCustomerLoaded(this.customers, {this.selectedId});

  @override
  List<Object?> get props => [customers, selectedId];
}

class VisitCustomerError extends VisitCustomerState {
  final String message;
  const VisitCustomerError(this.message);

  @override
  List<Object?> get props => [message];
}

// 💡 ملاحظة: فئة VisitCustomerSelected لم نعد نحتاجها كحالة (State)
// لأننا دمجنا الاختيار داخل الـ Loaded، لكن سأتركها لك إذا كنت تستخدمها في مكان آخر.
class VisitCustomerSelected extends VisitCustomerState {
  final int customerId;
  final String customerName;
  final String customerAddress;

  const VisitCustomerSelected(this.customerId, this.customerName, this.customerAddress);

  @override
  List<Object?> get props => [customerId, customerName, customerAddress];
}