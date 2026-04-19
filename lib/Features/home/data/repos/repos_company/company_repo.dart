import '../../models/filter_company_model.dart';

abstract class HomeCompanyRepository {
  Future<List<CompanyVisit>> fetchCompanies();

  Future<void> refreshAllData();

  // [إضافة] تعريف دالة فحص تحديث المنتجات
  Future<String> checkProductUpdate();
}
