import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../../widgets/product_card.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  int _selectedCategoryId = 0;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final cats = await ApiService.getCategories();
      final prods = await ApiService.getProducts(
        categoryId: _selectedCategoryId > 0 ? _selectedCategoryId : null,
        search: _searchController.text.trim(),
      );

      setState(() {
        _categories = cats;
        _products = prods;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadProductsOnly() async {
    try {
      final prods = await ApiService.getProducts(
        categoryId: _selectedCategoryId > 0 ? _selectedCategoryId : null,
        search: _searchController.text.trim(),
      );
      setState(() {
        _products = prods;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  void _confirmDelete(ProductModel product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Menu Produk?',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF1C1917)),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${product.name}"?\nData yang dihapus dari sistem tidak dapat dipulihkan.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF78716C), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF78716C), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await ApiService.deleteProduct(product.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Produk dihapus'),
                    backgroundColor: result['success'] == true ? const Color(0xFF10B981) : const Color(0xFFDC2626),
                  ),
                );
                if (result['success'] == true) {
                  _loadData();
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2), // Warm Oat-Milk Cafe Canvas
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kelola Menu & Stok',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1C1917)),
            ),
            Text(
              'Panel manajemen produk UMKM Kopi Asik',
              style: TextStyle(fontSize: 11, color: Color(0xFF78716C), fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF1E3932)),
            tooltip: 'Segarkan data',
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
          if (added == true) _loadData();
        },
        backgroundColor: const Color(0xFF1E3932),
        elevation: 3,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah Menu Baru',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => _loadProductsOnly(),
                  style: const TextStyle(fontSize: 13, color: Color(0xFF1C1917)),
                  decoration: InputDecoration(
                    hintText: 'Cari menu berdasarkan nama...',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFA8A29E)),
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFA8A29E), size: 19),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Color(0xFFA8A29E), size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _loadProductsOnly();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFEBE6DE)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFEBE6DE)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF1E3932), width: 1.5),
                    ),
                  ),
                ),
              ),

              // Minimalist Category Pills
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    _buildCategoryPill(0, 'Semua Menu'),
                    ..._categories.map((c) => _buildCategoryPill(c.id, c.name)),
                  ],
                ),
              ),

              // Section Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Daftar Menu Tersedia',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1C1917),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEBF4EE),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFD8EADF)),
                          ),
                          child: Text(
                            '${_products.length} Item',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3932),
                            ),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () async {
                        final added = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
                        );
                        if (added == true) _loadData();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3932),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Tambah',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Responsive Grid View of Clean Cards
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF1E3932),
                  backgroundColor: Colors.white,
                  onRefresh: _loadData,
                  child: _buildGridContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPill(int id, String name) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedCategoryId = id);
          _loadProductsOnly();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1E3932) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFF1E3932) : const Color(0xFFEBE6DE),
              width: 1,
            ),
          ),
          child: Text(
            name,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF57534E),
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1E3932)));
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 44, color: Color(0xFFDC2626)),
              const SizedBox(height: 10),
              Text(
                'Gagal memuat produk:\n$_errorMessage',
                style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _loadData,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3932)),
                child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(
        child: Text('Belum ada menu produk.', style: TextStyle(color: Color(0xFFA8A29E))),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 90),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240, // Elegant compact card
        mainAxisExtent: 282,     // Perfectly proportioned height with zero overflow
        crossAxisSpacing: 10,
        mainAxisSpacing: 12,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return ProductCard(
          product: product,
          isAdmin: true, // Shows edit & delete controls
          onEdit: () async {
            final updated = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
            );
            if (updated == true) _loadData();
          },
          onDelete: () => _confirmDelete(product),
        );
      },
    );
  }
}
