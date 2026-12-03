
import 'package:flutter/foundation.dart';

class Api {
  static const String baseUrl =
      'https://kopi-kita-o6jhe1gur-asyifa1.vercel.app/api';

  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get me => '$baseUrl/auth/me';
  static String get products => '$baseUrl/products';
  static String get categories => '$baseUrl/categories';
  static String get cart => '$baseUrl/cart';
  static String get orders => '$baseUrl/orders';
}
