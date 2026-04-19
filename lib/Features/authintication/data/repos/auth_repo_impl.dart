// lib/Features/authentication/data/repo/login_repo_impl.dart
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
    final response = await api.post(
      endPoint: 'login',
      data: {
        "Username": username,
        "UserPassword": password,
      },
    );
    return response.data;
  }
}
