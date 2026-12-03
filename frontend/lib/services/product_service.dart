
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import '../config/api.dart';

class ProductService {
  static const Duration requestTimeout = Duration(seconds: 20);

  static Future<Map<String, String>> headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  static Map<String, dynamic> parseResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      return {};
    } catch (_) {
      return {};
    }
  }

  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse(Api.products),
        headers: await headers(),
      ).timeout(requestTimeout);

      final result = parseResponse(response.body);

      return {
        'success': response.statusCode == 200 &&
            result['success'] != false,
        'data': result['data'] ?? [],
        'message': result['message'] ?? '',
      };
    } catch (e) {
      return {
        'success': false,
        'data': [],
        'message': 'Gagal mengambil produk: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> saveProduct({
    int? id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    XFile? image,
  }) async {
    try {
      final isEdit = id != null;

      final uri = Uri.parse(
        isEdit ? '${Api.products}/$id' : Api.products,
      );

      final request = http.MultipartRequest(
        isEdit ? 'PUT' : 'POST',
        uri,
      );

      request.headers.addAll(await headers());

      request.fields.addAll({
        'category_id': categoryId.toString(),
        'name': name,
        'description': description,
        'price': price.toString(),
        'stock': stock.toString(),
      });

      if (image != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            await image.readAsBytes(),
            filename: image.name,
          ),
        );
      }

      final streamedResponse =
          await request.send().timeout(requestTimeout);

      final response =
          await http.Response.fromStream(streamedResponse);

      print('PRODUCT STATUS: ${response.statusCode}');
      print('PRODUCT RESPONSE: ${response.body}');

      final result = parseResponse(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result['success'] != false) {
        return {
          'success': true,
          'message': result['message'] ??
              (isEdit
                  ? 'Produk berhasil diperbarui'
                  : 'Produk berhasil ditambahkan'),
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Gagal menyimpan produk. Status: ${response.statusCode}. '
                'Detail: ${response.body}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat menyimpan produk: $e',
      };
    }
  }

  static Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${Api.products}/$id'),
        headers: await headers(),
      ).timeout(requestTimeout);

      final result = parseResponse(response.body);

      return response.statusCode == 200 &&
          result['success'] != false;
    } catch (e) {
      print('DELETE PRODUCT ERROR: $e');
      return false;
    }
  }
}
