//repo
import '../models/visit_customer.dart';

abstract class VisitCustomerRepository {
  Future<List<VisitCustomer>> fetchVisitCustomers();
}
