import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConstants {
  static const String _defaultPort = '5000';
  static const String defaultLocalIp = '10.35.43.172';
  static const String cloudApiUrl = 'https://projek-asas.vercel.app/api';

  // Smart default base URL depending on platform & access host
  static String get defaultBaseUrl {
    if (kIsWeb) {
      final host = (Uri.base.host.isNotEmpty && Uri.base.host != '0.0.0.0') ? Uri.base.host : 'localhost';
      // In cloud deployment (e.g. Vercel, Render, or any HTTPS domain), use the same HTTPS origin
      if (host.contains('vercel.app') || Uri.base.scheme == 'https') {
        return '${Uri.base.origin}/api';
      }
      return 'http://$host:$_defaultPort/api';
    } else if (Platform.isAndroid) {
      // Default to cloud Vercel API so mobile APK works anywhere without USB cable or local backend
      return cloudApiUrl;
    } else {
      return 'http://localhost:$_defaultPort/api';
    }
  }

  static String _customBaseUrl = '';

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('custom_base_url') ?? '';
    // Auto-clear legacy/outdated IPs or corrupted vercel:5000 sessions
    if (saved.isNotEmpty &&
        (saved.contains('192.168.') ||
         (saved.contains('localhost') && Platform.isAndroid) ||
         (saved.contains('vercel.app') && saved.contains('5000')) ||
         (saved.contains('10.') && !saved.contains(defaultLocalIp)))) {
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
    if (kIsWeb && (Uri.base.host.contains('vercel.app') || Uri.base.scheme == 'https')) {
      if (_customBaseUrl.isNotEmpty && !_customBaseUrl.contains('5000')) {
        return _customBaseUrl;
      }
      return '${Uri.base.origin}/api';
    }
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
