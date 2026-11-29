import 'package:intl/intl.dart';
import 'order_model.dart';

class DashboardStatsModel {
  final double totalRevenue;
  final int totalOrders;
  final int totalProducts;
  final int totalStock;
  final int totalCustomers;
  final List<OrderModel> recentOrders;

  DashboardStatsModel({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalProducts,
    required this.totalStock,
    required this.totalCustomers,
    this.recentOrders = const [],
  });

  String get formattedRevenue =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(totalRevenue);

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    var rawRecent = json['recent_orders'] as List? ?? [];
    List<OrderModel> orders =
        rawRecent.map((o) => OrderModel.fromJson(o)).toList();

    return DashboardStatsModel(
      totalRevenue: json['total_revenue'] != null
          ? double.tryParse(json['total_revenue'].toString()) ?? 0.0
          : 0.0,
      totalOrders: json['total_orders'] != null
          ? int.tryParse(json['total_orders'].toString()) ?? 0
          : 0,
      totalProducts: json['total_products'] != null
          ? int.tryParse(json['total_products'].toString()) ?? 0
          : 0,
      totalStock: json['total_stock'] != null
          ? int.tryParse(json['total_stock'].toString()) ?? 0
          : 0,
      totalCustomers: json['total_customers'] != null
          ? int.tryParse(json['total_customers'].toString()) ?? 0
          : 0,
      recentOrders: orders,
    );
  }
}

