import '../../data/models/customer_models.dart';

abstract class CustomerState {}

class CustomerInitial extends CustomerState {}

class CustomerLoading extends CustomerState {}

class CustomerSuccess extends CustomerState {
  final String msg;


  CustomerSuccess({required this.msg});
}

class CustomerFailure extends CustomerState {
  final String msg;

  CustomerFailure({required this.msg});
}

abstract class AddCustomerState {}

class AddCustomerInitial extends AddCustomerState {}
class AddCustomerLoading extends AddCustomerState {}
class AddCustomerSuccess extends AddCustomerState {
  final String message;
  AddCustomerSuccess({required this.message});
}
class AddCustomerFailure extends AddCustomerState {
  final String error;
  AddCustomerFailure({required this.error});
}


