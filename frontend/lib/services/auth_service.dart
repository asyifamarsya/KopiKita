
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class AuthService {
  static const String tokenKey = 'token';

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Api.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode != 200) {
        return {
          'success': false,
          'message': result['message'] ?? 'Login gagal',
        };
      }

      final data = result['data'] is Map ? result['data'] : {};
      final user = result['user'] ?? data['user'] ?? data;

      final token = result['token'] ??
          data['token'] ??
          user['token'];

      if (token == null || token.toString().isEmpty) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan dari server',
        };
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, token.toString());

      return {
        'success': true,
        'message': result['message'] ?? 'Login berhasil',
        'data': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // REGISTER
  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(Api.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 201,
        'message': result['message'] ?? 'Pendaftaran selesai',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server',
      };
    }
  }

  // AMBIL TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // CEK USER LOGIN
  static Future<Map<String, dynamic>> getMe() async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Belum login',
        };
      }

      final response = await http.get(
        Uri.parse(Api.me),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      final result = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'data': result['user'] ?? result['data'],
        'message': result['message'] ?? '',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal mengambil data pengguna',
      };
    }
  }

  // LOGOUT
  static Future<void> logout() async {
    final token = await getToken();

    try {
      if (token != null) {
        await http.post(
          Uri.parse('${Api.baseUrl}/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }
}
