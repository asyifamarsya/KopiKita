import 'package:flutter/foundation.dart';

class Api {
static const String _laptopIp = '172.20.10.11';
  static const int port = 8000;

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$port/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://$_laptopIp:$port/api';
    }

    return 'http://localhost:$port/api';
  }

  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get me => '$baseUrl/auth/me';
  static String get products => '$baseUrl/products';
  static String get categories => '$baseUrl/categories';
  static String get cart => '$baseUrl/cart';
  static String get orders => '$baseUrl/orders';
}