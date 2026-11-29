import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';

class AuthService {
  static UserModel? _currentUser;
  static String? _token;

  static UserModel? get currentUser => _currentUser;
  static String? get token => _token;
  static bool get isLoggedIn => _token != null && _currentUser != null;
  static bool get isAdmin => _currentUser?.isAdmin ?? false;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');
    if (userJson != null) {
      try {
        final Map<String, dynamic> decoded = Map<String, dynamic>.from(jsonDecode(userJson));
        if (decoded['name'] == 'Admin Kopi Asik' ||
            decoded['name'] == 'Rakha Customer' ||
            decoded['name'] == 'wkwkwk') {
          decoded['name'] = 'Rakha Kautsar';
          await prefs.setString('user_data', jsonEncode(decoded));
        }
        _currentUser = UserModel.fromJson(decoded);
      } catch (_) {
        _currentUser = null;
      }
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      ).timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw Exception('Koneksi timeout (8 detik). Server tidak merespon.'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        _token = data['token'];
        _currentUser = UserModel.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', jsonEncode(data['user']));

        return {'success': true, 'message': data['message'] ?? 'Login berhasil!'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login gagal. Periksa email & password.',
        };
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('timeout') ||
          msg.contains('SocketException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection refused')) {
        return {
          'success': false,
          'message': 'Gagal terhubung ke server (${ApiConstants.baseUrl}). Tekan ikon ⚙️ di pojok kanan atas untuk mengecek IP server.',
        };
      }
      return {'success': false, 'message': 'Koneksi ke server gagal: $e'};
    }
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String role = 'costumer',
    String? adminSecret,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'phone': phone?.trim(),
          'role': role,
          'admin_secret': adminSecret?.trim(),
        }),
      ).timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw Exception('Koneksi timeout (8 detik). Server tidak merespon.'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        _token = data['token'];
        _currentUser = UserModel.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', jsonEncode(data['user']));

        return {'success': true, 'message': data['message'] ?? 'Registrasi berhasil!'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registrasi gagal.',
        };
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('timeout') ||
          msg.contains('SocketException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection refused')) {
        return {
          'success': false,
          'message': 'Gagal terhubung ke server (${ApiConstants.baseUrl}). Tekan ikon ⚙️ di pojok kanan atas untuk mengecek IP server.',
        };
      }
      return {'success': false, 'message': 'Koneksi ke server gagal: $e'};
    }
  }

  static Future<UserModel?> refreshProfile() async {
    if (_token == null) return null;
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.me),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      ).timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['user'] != null) {
        _currentUser = UserModel.fromJson(data['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(data['user']));
        return _currentUser;
      }
    } catch (_) {}
    return _currentUser;
  }

  static Future<Map<String, dynamic>> updateProfile({required String name, String? phone}) async {
    if (_token == null) return {'success': false, 'message': 'Belum login.'};
    try {
      final response = await http.put(
        Uri.parse(ApiConstants.updateProfile),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'name': name.trim(),
          'phone': phone?.trim(),
        }),
      ).timeout(const Duration(seconds: 8));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true && data['user'] != null) {
        _currentUser = UserModel.fromJson(data['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(data['user']));
        return {'success': true, 'message': data['message'] ?? 'Profil berhasil diperbarui.'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal memperbarui profil.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi ke server gagal: $e'};
    }
  }

  static Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }
}

