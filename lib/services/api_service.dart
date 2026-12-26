import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  Future<Map<String, dynamic>> getData(String path) async {
    final response = await http
        .get(Uri.parse('https://dummyjson.com/products$path'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<Product>> products() async {
    final data = await getData('?limit=0');
    const categories = [
      'smartphones',
      'laptops',
      'tablets',
      'mobile-accessories',
    ];
    return [
      for (final item in data['products'])
        if (categories.contains(item['category'])) Product.fromJson(item),
    ];
  }

  Future<Product> details(int id) async {
    return Product.fromJson(await getData('/$id'));
  }
}
