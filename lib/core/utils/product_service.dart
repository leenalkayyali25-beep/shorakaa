import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

class ProductService {
  final box = Hive.box('productsBox');

  Future<void> fetchAndStoreProducts() async {
    if (box.containsKey('products')) return;

    final url = Uri.parse('https://makeup2.shorakaa-sy.com/public/api/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final products = jsonDecode(response.body);
      await box.put('products', products);
      print("Products saved locally");
    } else {
      print("Failed to fetch products");
      throw ('Failed to load products');
    }
  }

  List getLocalProducts() {
    return box.get('products', defaultValue: []);
  }
}
