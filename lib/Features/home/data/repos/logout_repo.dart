import '../models/logout_model.dart';

abstract class LogoutRepo {
  Future<LogoutResponse> logout();
}
