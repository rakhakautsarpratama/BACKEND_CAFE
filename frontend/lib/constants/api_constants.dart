import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConstants {
  static const String _defaultPort = '5000';
  static const String defaultLocalIp = '10.14.7.172';

  // Smart default base URL depending on platform & access host
  static String get defaultBaseUrl {
    if (kIsWeb) {
      // In web, if accessed from phone browser, Uri.base.host routes to the PC's IP automatically
      final host = (Uri.base.host.isNotEmpty && Uri.base.host != '0.0.0.0') ? Uri.base.host : 'localhost';
      return 'http://$host:$_defaultPort/api';
    } else if (Platform.isAndroid) {
      // For physical HP or Android emulator, using LAN IP works across both
      return 'http://$defaultLocalIp:$_defaultPort/api';
    } else {
      return 'http://localhost:$_defaultPort/api';
    }
  }

  static String _customBaseUrl = '';

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('custom_base_url') ?? '';
    // Auto-clear legacy/outdated IPs saved from old network sessions
    if (saved.isNotEmpty &&
        (saved.contains('192.168.') ||
         (saved.contains('localhost') && Platform.isAndroid) ||
         (saved.contains('10.') && !saved.contains('10.14.7.172')))) {
      await prefs.remove('custom_base_url');
      _customBaseUrl = '';
    } else {
      _customBaseUrl = saved;
    }
  }

  static Future<void> setCustomBaseUrl(String url) async {
    _customBaseUrl = url.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_base_url', _customBaseUrl);
  }

  static String get baseUrl {
    if (_customBaseUrl.isNotEmpty) {
      return _customBaseUrl;
    }
    return defaultBaseUrl;
  }

  // Endpoints
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get me => '$baseUrl/auth/me';
  static String get updateProfile => '$baseUrl/auth/profile';

  static String get categories => '$baseUrl/categories';
  static String get products => '$baseUrl/products';
  static String get orders => '$baseUrl/orders';
  static String get dashboardStats => '$baseUrl/dashboard/stats';
}
