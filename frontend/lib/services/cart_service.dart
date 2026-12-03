
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class CartService {
  static Future<Map<String, String>> headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  static Future<Map<String, dynamic>> getCart() async {
    try {
      final response = await http.get(
        Uri.parse(Api.cart),
        headers: await headers(),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'data': result['data'] ?? [],
        'total': result['total'] ?? 0,
        'message': result['message'] ?? '',
      };
    } catch (e) {
      return {
        'success': false,
        'data': [],
        'total': 0,
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  static Future<Map<String, dynamic>> addToCart(
    int productId,
    int quantity,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Api.cart),
        headers: await headers(),
        body: jsonEncode({
          'product_id': productId,
          'quantity': quantity,
        }),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200 ||
            response.statusCode == 201,
        'message': result['message'] ?? 'Gagal menambahkan produk',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  static Future<bool> updateCart(int id, int quantity) async {
    try {
      final response = await http.put(
        Uri.parse('${Api.cart}/$id'),
        headers: await headers(),
        body: jsonEncode({'quantity': quantity}),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> removeItem(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${Api.cart}/$id'),
        headers: await headers(),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> checkout({
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String paymentMethod,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Api.orders}/checkout'),
        headers: await headers(),
        body: jsonEncode({
          'customer_name': customerName,
          'customer_phone': customerPhone,
          'customer_address': customerAddress,
          'payment_method': paymentMethod,
        }),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200 ||
            response.statusCode == 201,
        'message': result['message'] ?? 'Checkout gagal',
        'data': result['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server: $e',
      };
    }
  }
}
