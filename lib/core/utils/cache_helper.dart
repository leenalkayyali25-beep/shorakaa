import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static SharedPreferences? _prefs;
// تهيئة SharedPreferences عند بدء التطبيق
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
// حفظ بيانات
  static Future<void> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (value is String) await _prefs!.setString(key, value);
    else if (value is int) await _prefs!.setInt(key, value);
    else if (value is bool) await _prefs!.setBool(key, value);
    else if (value is double) await _prefs!.setDouble(key, value);
    else if (value is List<String>) await _prefs!.setStringList(key, value);
    else throw Exception("Unsupported type");
  }
// جلب بيانات
  static dynamic getData(String key) => _prefs!.get(key);
// حذف قيمة
  static Future<bool> removeData(String key) async => await _prefs!.remove(key);
// مسح كل البيانات
  static Future<bool> clear() async => await _prefs!.clear();
// حفظ List<String>
  Future<void> setStringOfList({
    required String key,
    required List<String> value,
  }) async {
    await _prefs!.setStringList(key, value);
  }
// جلب List<String>
  List<String>? getStringOfList({required String key}) {
    return _prefs!.getStringList(key);
  }

  // جلب كل المفاتيح المخزنة في SharedPreferences
  static Set<String> getAllKeys() {
    return _prefs?.getKeys() ?? <String>{};
  }
}