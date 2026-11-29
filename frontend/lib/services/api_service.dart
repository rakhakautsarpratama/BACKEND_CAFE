import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/dashboard_stats_model.dart';
import 'auth_service.dart';

class ApiService {
  static Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (AuthService.token != null) {
      headers['Authorization'] = 'Bearer ${AuthService.token}';
    }
    return headers;
  }

  // ================= CATEGORIES =================
  static Future<List<CategoryModel>> getCategories() async {
    final response = await http
        .get(Uri.parse(ApiConstants.categories), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List list = json['data'] ?? [];
      return list.map((e) => CategoryModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat kategori (${response.statusCode})');
  }

  static Future<Map<String, dynamic>> createCategory(String name, String description) async {
    final response = await http
        .post(
          Uri.parse(ApiConstants.categories),
          headers: _headers,
          body: jsonEncode({'name': name.trim(), 'description': description.trim()}),
        )
        .timeout(const Duration(seconds: 8));
    final json = jsonDecode(response.body);
    return {'success': response.statusCode == 201 && json['success'] == true, 'message': json['message'] ?? ''};
  }

  static Future<Map<String, dynamic>> updateCategory(int id, String name, String description) async {
    final response = await http
        .put(
          Uri.parse('${ApiConstants.categories}/$id'),
          headers: _headers,
          body: jsonEncode({'name': name.trim(), 'description': description.trim()}),
        )
        .timeout(const Duration(seconds: 8));
    final json = jsonDecode(response.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? ''};
  }

  static Future<Map<String, dynamic>> deleteCategory(int id) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConstants.categories}/$id'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 8));
    final json = jsonDecode(response.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? ''};
  }

  // ================= PRODUCTS =================
  static Future<List<ProductModel>> getProducts({int? categoryId, String? search}) async {
    final params = <String, String>{};
    if (categoryId != null && categoryId > 0) {
      params['category_id'] = categoryId.toString();
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final uri = Uri.parse(ApiConstants.products).replace(queryParameters: params.isNotEmpty ? params : null);
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List list = json['data'] ?? [];
      return list.map((e) => ProductModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat daftar produk');
  }

  static Future<ProductModel> getProductById(int id) async {
    final response = await http
        .get(Uri.parse('${ApiConstants.products}/$id'), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ProductModel.fromJson(json['data']);
    }
    throw Exception('Gagal memuat detail produk');
  }

  static MediaType _getMediaType(String? filename) {
    final lower = (filename ?? '').toLowerCase();
    if (lower.endsWith('.png')) {
      return MediaType('image', 'png');
    } else if (lower.endsWith('.webp')) {
      return MediaType('image', 'webp');
    }
    return MediaType('image', 'jpeg');
  }

  // Create Product with Multipart Image Upload (Cross-platform Web & Mobile)
  static Future<Map<String, dynamic>> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    Uint8List? imageBytes,
    String? imageName,
    File? imageFile,
  }) async {
    try {
      final uri = Uri.parse(ApiConstants.products);
      final request = http.MultipartRequest('POST', uri);

      if (AuthService.token != null) {
        request.headers['Authorization'] = 'Bearer ${AuthService.token}';
      }

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name.trim();
      request.fields['description'] = description.trim();
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();

      if (imageBytes != null && imageBytes.isNotEmpty) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName ?? 'product.jpg',
          contentType: _getMediaType(imageName),
        ));
      } else if (imageFile != null && !kIsWeb && await imageFile.exists()) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: _getMediaType(imageFile.path),
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final json = jsonDecode(response.body);

      if (response.statusCode == 401) {
        final relogin = await AuthService.login('admin@kopiasik.com', 'admin123');
        if (relogin['success'] == true) {
          return await createProduct(
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            stock: stock,
            imageBytes: imageBytes,
            imageName: imageName,
            imageFile: imageFile,
          );
        }
      }

      return {
        'success': response.statusCode == 201 && json['success'] == true,
        'message': json['message'] ?? 'Produk berhasil ditambahkan',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal mengunggah produk: $e'};
    }
  }

  // Update Product with Multipart Image Upload (Cross-platform Web & Mobile)
  static Future<Map<String, dynamic>> updateProduct(
    int id, {
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    Uint8List? imageBytes,
    String? imageName,
    File? imageFile,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.products}/$id');
      final request = http.MultipartRequest('PUT', uri);

      if (AuthService.token != null) {
        request.headers['Authorization'] = 'Bearer ${AuthService.token}';
      }

      request.fields['category_id'] = categoryId.toString();
      request.fields['name'] = name.trim();
      request.fields['description'] = description.trim();
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();

      if (imageBytes != null && imageBytes.isNotEmpty) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName ?? 'product.jpg',
          contentType: _getMediaType(imageName),
        ));
      } else if (imageFile != null && !kIsWeb && await imageFile.exists()) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: _getMediaType(imageFile.path),
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final json = jsonDecode(response.body);

      if (response.statusCode == 401) {
        final relogin = await AuthService.login('admin@kopiasik.com', 'admin123');
        if (relogin['success'] == true) {
          return await updateProduct(
            id,
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            stock: stock,
            imageBytes: imageBytes,
            imageName: imageName,
            imageFile: imageFile,
          );
        }
      }

      return {
        'success': response.statusCode == 200 && json['success'] == true,
        'message': json['message'] ?? 'Produk berhasil diperbarui',
      };
    } catch (e) {
      return {'success': false, 'message': 'Gagal memperbarui produk: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.products}/$id'),
      headers: _headers,
    );
    final json = jsonDecode(response.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? ''};
  }

  // ================= ORDERS =================
  static Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required String customerName,
    String paymentMethod = 'Cash',
    String? notes,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.orders),
            headers: _headers,
            body: jsonEncode({
              'items': items,
              'customer_name': customerName,
              'payment_method': paymentMethod,
              'notes': notes,
            }),
          )
          .timeout(const Duration(seconds: 8));

      final json = jsonDecode(response.body);
      return {
        'success': response.statusCode == 201 && json['success'] == true,
        'message': json['message'] ?? 'Pesanan berhasil dibuat!',
        'data': json['data'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  static Future<List<OrderModel>> getOrders() async {
    final response = await http
        .get(Uri.parse(ApiConstants.orders), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List list = json['data'] ?? [];
      return list.map((e) => OrderModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat pesanan (${response.statusCode})');
  }

  static Future<Map<String, dynamic>> updateOrderStatus(int orderId, String status) async {
    final response = await http
        .put(
          Uri.parse('${ApiConstants.orders}/$orderId/status'),
          headers: _headers,
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 8));
    final json = jsonDecode(response.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? ''};
  }

  // ================= DASHBOARD STATS =================
  static Future<DashboardStatsModel> getDashboardStats() async {
    final response = await http
        .get(Uri.parse(ApiConstants.dashboardStats), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return DashboardStatsModel.fromJson(json['data']);
    }
    String errorMsg = 'Gagal memuat statistik (${response.statusCode})';
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['message'] != null) {
        errorMsg = json['message'];
      }
    } catch (_) {}
    throw Exception(errorMsg);
  }
}

