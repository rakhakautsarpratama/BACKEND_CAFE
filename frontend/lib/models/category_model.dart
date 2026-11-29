class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final int totalProducts;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.totalProducts = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      totalProducts: json['total_products'] != null
          ? int.tryParse(json['total_products'].toString()) ?? 0
          : 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}

