
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class OrderService {
  static Future<Map<String, String>> headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  // AMBIL SEMUA PESANAN
  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final response = await http.get(
        Uri.parse(Api.orders),
        headers: await headers(),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'data': result['data'] ?? [],
        'message': result['message'] ?? '',
      };
    } catch (e) {
      return {
        'success': false,
        'data': [],
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  // DETAIL PESANAN
  static Future<Map<String, dynamic>> getOrderDetail(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${Api.orders}/$id'),
        headers: await headers(),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'data': result['data'],
        'message': result['message'] ?? '',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }
  static Future<Map<String, dynamic>> updateOrderStatus(
  int id,
  String status,
) async {
  try {
    final response = await http.patch(
      Uri.parse('${Api.orders}/$id/status'),
      headers: await headers(),
      body: jsonEncode({'status': status}),
    );

    final result = jsonDecode(response.body);

    return {
      'success': response.statusCode == 200,
      'message': result['message'] ?? 'Gagal mengubah status',
    };
  } catch (e) {
    return {
      'success': false,
      'message': 'Gagal terhubung ke server',
    };
  }
}
}
