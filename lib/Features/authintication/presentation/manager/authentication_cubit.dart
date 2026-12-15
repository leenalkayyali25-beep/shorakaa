import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../../../core/utils/service_locater.dart';
import '../../../home/presentation/manager/company_cubit.dart';
import '../../data/repos/auth_repo_impl.dart';
import 'authentication_state.dart';
import '../../../../core/utils/cache_helper.dart';
import '../../../home/presentation/views/home_page.dart';
import 'package:flutter/material.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginRepoImpl repo;

  LoginCubit(this.repo) : super(LoginInitial());

  Future<void> login(String username, String password, {BuildContext? context}) async {
    emit(LoginLoading());

    try {
      final data = await repo.login(username: username, password: password);
      print('LOGIN DATA RAW: $data');

      final mapData = (data is Map) ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      final successValue = mapData['success'] ?? mapData['status'] ?? mapData['ok'];
      final bool isSuccess = (successValue == 1) || (successValue == true) || (successValue == '1');

      if (isSuccess) {
        final seller = mapData['seller'] ?? mapData['user'] ?? mapData['data'] ?? {};
        final sellerMap = seller is Map ? Map<String, dynamic>.from(seller) : <String, dynamic>{};
        final sellerUsername = sellerMap['username'] ?? sellerMap['name'] ?? sellerMap['user_name'] ?? '';
        final sellerId = sellerMap['id']?.toString() ?? sellerMap['seller_id']?.toString() ?? '';

        final List<String> addresses = mapData['address'] != null
            ? List<String>.from(mapData['address'])
            : [];

        await CacheHelper.saveData(key: 'username', value: sellerUsername);
        await CacheHelper.saveData(key: 'password', value: password);
        await CacheHelper.saveData(key: 'seller_id', value: sellerId);
        
        // حفظ المناطق في Hive
        var areasBox = await Hive.openBox<String>('areasBox');
        await areasBox.clear();
        await areasBox.addAll(addresses);

        if (context != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("جاري جلب البيانات للعمل أوفلاين، يرجى الانتظار...")),
          );
          
          await context.read<HomeCompanyCubit>().syncAllDataFirstTime();
          
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context, 
              MaterialPageRoute(builder: (_) => const HomePage()),
              (route) => false,
            );
          }
        }
        
        emit(LoginSuccess(data));
      } else {
        final message = (data is Map)
            ? (data['msg'] ?? data['message'] ?? data['error'] ?? 'حدث خطأ أثناء تسجيل الدخول')
            : 'حدث خطأ أثناء تسجيل الدخول';
        emit(LoginError(message.toString()));
      }
    } catch (e) {
      print('LOGIN ERROR: $e');
      if (e is Exception) {
        emit(LoginError(e.toString().replaceAll('Exception: ', '')));
      } else {
        emit(LoginError('يرجى الاتصال بالإنترنت ثم إعادة المحاولة'));
      }
    }
  }
}
