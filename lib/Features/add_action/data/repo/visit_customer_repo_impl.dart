import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import '../repo/visit_customer_repo.dart';
import '../models/visit_customer.dart';
import '../../../../core/utils/cache_helper.dart';

class VisitCustomerRepositoryImpl implements VisitCustomerRepository {
  final Dio dio;

  VisitCustomerRepositoryImpl(this.dio);

  @override
  Future<List<VisitCustomer>> fetchVisitCustomers() async {
    final Box<VisitCustomer> customerBox = Hive.box<VisitCustomer>('customersBox');

    final username = CacheHelper.getData('username') as String?;
    final password = CacheHelper.getData('password') as String?;

    if (username == null || password == null) {
      throw Exception('User not logged in');
    }

    try {
      final response = await dio.post(
        'https://makeup2.shorakaa-sy.com/public/api/login',
        data: {
          'Username': username,
          'UserPassword': password,
        },
      );

      if (response.statusCode == 200) {
        final sellerData = response.data['seller'];
        if (sellerData == null) {
          throw Exception('Seller data not found');
        }

        final List customersJson = sellerData['customers'] ?? [];
        final List<VisitCustomer> customers = customersJson
            .map((json) => VisitCustomer.fromJson(json))
            .toList();

        // 🔹 تحسين السرعة: استخدام putAll بدلاً من Loop
        Map<int, VisitCustomer> customersMap = {
          for (var item in customers) item.id: item
        };
        
        await customerBox.clear(); 
        await customerBox.putAll(customersMap);

        return customers;
      } else {
        throw Exception('Failed to fetch customers');
      }
    } catch (e) {
      if (customerBox.isNotEmpty) {
        return customerBox.values.toList();
      } else {
        throw Exception('لا يوجد اتصال بالإنترنت');
      }
    }
  }
}
