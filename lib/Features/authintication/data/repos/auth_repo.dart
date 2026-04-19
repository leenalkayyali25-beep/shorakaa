// lib/Features/authentication/data/repo/login_repo.dart
abstract class LoginRepo {
  Future<dynamic> login({
    required String username,
    required String password,
  });
}
