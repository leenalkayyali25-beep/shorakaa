import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/logout_model.dart';
import 'logout_repo.dart';


class LogoutRepoImpl implements LogoutRepo {
  final String baseUrl = 'https://makeup2.shorakaa-sy.com/public/api/logout';

  @override
  Future<LogoutResponse> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final sellerId = prefs.getInt('sellerId');

    if (sellerId == null) {
      throw ('لا يوجد sellerId مخزن');
    }

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({"sellerId": sellerId}),
    );

    if (response.statusCode == 200) {
      await prefs.remove('sellerId'); // مسح cache بعد تسجيل الخروج
      return LogoutResponse.fromJson(json.decode(response.body));
    } else {
      throw ('فشل تسجيل الخروج: ${response.reasonPhrase}');
    }
  }
}
