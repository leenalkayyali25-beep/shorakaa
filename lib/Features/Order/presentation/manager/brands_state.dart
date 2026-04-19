import '../../data/models/brand_model.dart';

abstract class BrandsState {}

class BrandsInitial extends BrandsState {}

class BrandsLoading extends BrandsState {}

class BrandsLoaded extends BrandsState {
  final List<Brand> brands;
  BrandsLoaded(this.brands);
}

class BrandsError extends BrandsState {
  final String message;
  BrandsError(this.message);
}
// import '../../data/models/brand_model.dart';
//
// abstract class BrandsState {}
//
// class BrandsInitial extends BrandsState {}
//
// class BrandsLoading extends BrandsState {}
//
// class BrandsRefreshing extends BrandsState {}   // 👈 جديد
//
// class BrandsLoaded extends BrandsState {
//   final List<Brand> brands;
//   BrandsLoaded(this.brands);
// }
//
// class BrandsError extends BrandsState {
//   final String message;
//   BrandsError(this.message);
// }
