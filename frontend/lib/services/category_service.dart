
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class CategoryService {
  static Future<Map<String, String>> headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  static Future<Map<String, dynamic>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse(Api.categories),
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

  static Future<Map<String, dynamic>> createCategory(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Api.categories),
        headers: await headers(),
        body: jsonEncode(data),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 201,
        'message': result['message'] ?? 'Gagal menambahkan kategori',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  static Future<Map<String, dynamic>> updateCategory(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('${Api.categories}/$id'),
        headers: await headers(),
        body: jsonEncode(data),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': result['message'] ?? 'Gagal memperbarui kategori',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteCategory(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${Api.categories}/$id'),
        headers: await headers(),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': result['message'] ?? 'Gagal menghapus kategori',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server',
      };
    }
  }
}
