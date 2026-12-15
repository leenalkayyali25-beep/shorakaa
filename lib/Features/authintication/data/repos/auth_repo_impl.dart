// lib/Features/authentication/data/repo/login_repo_impl.dart
import 'package:dio/dio.dart';

import 'auth_repo.dart';
import '../../../../core/utils/api_service.dart';

class LoginRepoImpl implements LoginRepo {
  final ApiService api;

  LoginRepoImpl(this.api);

  @override
  Future<dynamic> login({
    required String username,
    required String password,
  }) async {
    final payload = {
      'username': username,
      'password': password,
      'Username': username,
      'UserPassword': password,
      'email': username,
    };

    final response = await api.post(
      endPoint: 'login',
      data: payload,
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    print('LOGIN RESPONSE: ${response.data}');
    return response.data;
  }
}
