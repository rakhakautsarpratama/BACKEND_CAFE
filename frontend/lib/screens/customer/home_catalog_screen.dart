import 'dart:async';
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/api_constants.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/server_settings_dialog.dart';
import 'product_detail_screen.dart';

class HomeCatalogScreen extends StatefulWidget {
  const HomeCatalogScreen({super.key});

  @override
  State<HomeCatalogScreen> createState() => _HomeCatalogScreenState();
}

class _HomeCatalogScreenState extends State<HomeCatalogScreen> {
  final _searchController = TextEditingController();
  final _pageController = PageController();
  int _currentPromoIndex = 0;
  Timer? _promoTimer;

  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];

  int _selectedCategoryId = 0; // 0 = Semua, -1 = Terlaris
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadData();
    _startPromoTimer();
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _startPromoTimer() {
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        final nextPage = (_currentPromoIndex + 1) % 3;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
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

  void _onCategorySelected(int categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    _loadProductsOnly();
  }

  Future<void> _loadProductsOnly() async {
    try {
      final prods = await ApiService.getProducts(
        categoryId: _selectedCategoryId > 0 ? _selectedCategoryId : null,
        search: _searchController.text.trim(),
      );

      List<ProductModel> filtered = prods;
      if (_selectedCategoryId == -1) {
        // Terlaris filter
        filtered = prods.where((p) {
          final n = p.name.toLowerCase();
          return n.contains('latte') || n.contains('caramel') || n.contains('croissant') || p.id <= 3;
        }).toList();
      }

      setState(() {
        _products = filtered;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  String _getCategoryIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('coffee') || lower.contains('kopi')) return '☕';
    if (lower.contains('non-coffee') || lower.contains('minuman')) return '🧃';
    if (lower.contains('pastry') || lower.contains('makanan') || lower.contains('roti')) return '🥐';
    if (lower.contains('snack') || lower.contains('camilan')) return '🍟';
    return '📦';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  // Top Bar Greeting + Live Status
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${user?.name ?? 'Rakha Kautsar'} 👋',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                // Cafe Live Status Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7), // Soft pastel emerald
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF86EFAC)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Glowing Green Dot
                                      Icon(Icons.circle, size: 8, color: Color(0xFF16A34A)),
                                      SizedBox(width: 6),
                                      Text(
                                        'Cafe Buka (08:00 - 22:00) • Siap Melayani',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF15803D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFEBE6DE)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.coffee_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Interactive Multi-Slide Promo Carousel
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 160,
                          child: PageView(
                            controller: _pageController,
                            onPageChanged: (idx) {
                              setState(() => _currentPromoIndex = idx);
                            },
                            children: [
                              // Slide 1: Special Promo SMK
                              _buildPromoSlide(
                                gradientColors: [const Color(0xFF1E3932), const Color(0xFF2D5A4C)],
                                badgeText: '🔥 Promo Spesial Hari Ini',
                                title: 'Diskon 20% Pelajar SMK!',
                                subtitle: 'Nikmati racikan kopi autentik dan camilan lezat.',
                                icon: Icons.local_cafe_rounded,
                              ),
                              // Slide 2: Buy 1 Get 1 Morning Latte
                              _buildPromoSlide(
                                gradientColors: [const Color(0xFFC67C4E), const Color(0xFFB56A3E)],
                                badgeText: '☕ Morning Deal (08:00 - 11:00)',
                                title: 'Beli 1 Gratis 1 Latte!',
                                subtitle: 'Semangat pagi bersama espresso murni Kopi Asik.',
                                icon: Icons.coffee_maker_rounded,
                              ),
                              // Slide 3: Order Pick-up Express
                              _buildPromoSlide(
                                gradientColors: [const Color(0xFF262626), const Color(0xFF404040)],
                                badgeText: '⚡ Layanan Cepat Tanpa Antre',
                                title: 'Pesan & Ambil di Barista',
                                subtitle: 'Pilih menu favoritmu, ambil hangat tanpa antre.',
                                icon: Icons.bolt_rounded,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Page Dots Indicator
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (index) {
                            final isActive = _currentPromoIndex == index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: isActive ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isActive ? AppColors.primary : const Color(0xFFD6D3D1),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => _loadProductsOnly(),
                        decoration: InputDecoration(
                          hintText: 'Cari menu kopi, makanan, atau camilan...',
                          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _loadProductsOnly();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Category Pills with Icons
                  SliverToBoxAdapter(
                    child: Container(
                      height: 52,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _buildCategoryPill(0, 'Semua', '⭐'),
                          _buildCategoryPill(-1, 'Terlaris', '🔥'),
                          ..._categories.map((c) => _buildCategoryPill(c.id, c.name, _getCategoryIcon(c.name))),
                        ],
                      ),
                    ),
                  ),

                  // Section Header: "Daftar Menu Pilihan" + Count Badge
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Flexible(
                                  child: Text(
                                    'Daftar Menu Pilihan',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.sageLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${_products.length} Menu',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Pilih & Pesan Cepat',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Responsive Products Grid
                  _buildProductGrid(),

                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPromoSlide({
    required List<Color> gradientColors,
    required String badgeText,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(int id, String name, String emoji) {
    final isSelected = _selectedCategoryId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => _onCategorySelected(id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: 1.2,
            ),
            boxShadow: [
              if (!isSelected)
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(Icons.check, size: 14, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                '$emoji $name',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    if (_isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.danger),
                  const SizedBox(height: 10),
                  const Text(
                    'Koneksi Server Terputus',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.danger),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Endpoint: ${ApiConstants.baseUrl}\nPastikan HP & laptop di Wi-Fi / Hotspot yang sama dan backend aktif.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red.shade800, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _loadData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Coba Lagi', style: TextStyle(fontSize: 12)),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showServerSettingsDialog(context, onSaved: _loadData),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                        ),
                        icon: const Icon(Icons.settings_outlined, size: 16),
                        label: const Text('Atur IP Server', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: Center(
            child: Text(
              'Belum ada menu di kategori ini.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 282,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final product = _products[index];
            return ProductCard(
              product: product,
              isAdmin: false,
              onOrder: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: product),
                  ),
                );
              },
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: product),
                  ),
                );
              },
            );
          },
          childCount: _products.length,
        ),
      ),
    );
  }
}
