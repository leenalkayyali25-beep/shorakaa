// // lib/Features/home/manager/home_company_state.dart
//
// import 'package:equatable/equatable.dart';
// import '../../data/models/filter_company_model.dart';
//
//
// abstract class HomeCompanyState extends Equatable {
//   const HomeCompanyState();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class HomeCompanyInitial extends HomeCompanyState {}
//
// class HomeCompanyLoading extends HomeCompanyState {}
//
// class HomeCompanyLoaded extends HomeCompanyState {
//   final List<CompanyVisit> companies;
//
//   const HomeCompanyLoaded(this.companies);
//
//   @override
//   List<Object?> get props => [companies];
// }
//
// class HomeCompanyError extends HomeCompanyState {
//   final String message;
//
//   const HomeCompanyError(this.message);
//
//   @override
//   List<Object?> get props => [message];
// }
// lib/Features/home/manager/home_company_state.dart

import 'package:equatable/equatable.dart';
import '../../data/models/filter_company_model.dart';

abstract class HomeCompanyState extends Equatable {
  const HomeCompanyState();

  @override
  List<Object?> get props => [];
}

/// الحالة الابتدائية عند تشغيل التطبيق أول مرة
class HomeCompanyInitial extends HomeCompanyState {}

/// تستخدم هذه الحالة أثناء جلب البيانات أول مرة أو أثناء عمل "Refresh" شامل
class HomeCompanyLoading extends HomeCompanyState {}

/// الحالة الأساسية التي تحتوي على قائمة الشركات
class HomeCompanyLoaded extends HomeCompanyState {
  final List<CompanyVisit> companies;

  // أضفنا هاد المتغير الاختياري (timestamp) لضمان أن BlocBuilder
  // سيعيد بناء الواجهة حتى لو كانت القائمة تحمل نفس المرجع (Reference)
  final DateTime? updateTime;

  const HomeCompanyLoaded(this.companies, {this.updateTime});

  @override
  List<Object?> get props => [companies, updateTime];
}

/// حالة مخصصة للأخطاء (فشل API، انقطاع إنترنت، خطأ في الحفظ)
class HomeCompanyError extends HomeCompanyState {
  final String message;

  const HomeCompanyError(this.message);

  @override
  List<Object?> get props => [message];
}

/// حالة مخصصة لنجاح التحديث (مفيدة لإظهار SnackBar أو Toast)
/// دون التأثير على محتوى القائمة المعروضة في الخلفية
class HomeRefreshSuccess extends HomeCompanyState {}