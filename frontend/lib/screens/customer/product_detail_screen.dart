import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../models/product_model.dart';
import 'cart_checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  String _selectedSize = 'Regular';
  String _selectedSugar = 'Normal Sugar';

  bool get _isDrink {
    final cat = widget.product.categoryName.toLowerCase();
    final name = widget.product.name.toLowerCase();

    // Food, pastry, snack, bakery are NOT drinks
    if (cat.contains('pastry') ||
        cat.contains('bakery') ||
        cat.contains('snack') ||
        cat.contains('makanan') ||
        cat.contains('roti') ||
        name.contains('croissant') ||
        name.contains('french fries') ||
        name.contains('fries') ||
        name.contains('kentang') ||
        name.contains('toast') ||
        name.contains('cake') ||
        name.contains('roti')) {
      return false;
    }

    // Drinks
    if (cat.contains('coffee') ||
        cat.contains('minuman') ||
        cat.contains('tea') ||
        cat.contains('beverage') ||
        name.contains('kopi') ||
        name.contains('latte') ||
        name.contains('tea') ||
        name.contains('chocolate') ||
        name.contains('cokelat') ||
        name.contains('americano') ||
        name.contains('cappuccino') ||
        name.contains('macchiato') ||
        name.contains('matcha')) {
      return true;
    }

    return widget.product.categoryId == 1 || widget.product.categoryId == 2;
  }

  @override
  void initState() {
    super.initState();
    if (!_isDrink) {
      _selectedSugar = '';
    }
  }

  double get _totalPrice {
    double base = widget.product.price;
    if (_selectedSize == 'Large') base += 5000;
    return base * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 20,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // Scrollable Content
                  CustomScrollView(
                    slivers: [
                      // Top Image Header with Rounded Bottom and Proper Aspect
                      SliverToBoxAdapter(
                        child: Stack(
                          children: [
                            // Main Image Container
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                              child: Container(
                                height: 320,
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1C1917),
                                ),
                                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                    ? Image.network(
                                        product.imageUrl!,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.center,
                                        errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
                                      )
                                    : _buildFallbackImage(),
                              ),
                            ),

                            // Top Gradient Overlay for back button visibility
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 90,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.6),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Back Button
                            Positioned(
                              top: 16,
                              left: 16,
                              child: SafeArea(
                                child: GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.border),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 18,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Category Badge on Image Bottom-Left
                            Positioned(
                              bottom: 16,
                              left: 20,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  product.categoryName.isNotEmpty ? product.categoryName : 'Menu Spesial',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),

                            // Stock Badge on Image Bottom-Right
                            Positioned(
                              bottom: 16,
                              right: 20,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      product.stock > 0 ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                      size: 14,
                                      color: product.stock > 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      product.stock > 0 ? 'Tersedia: ${product.stock}' : 'Stok Habis',
                                      style: TextStyle(
                                        color: product.stock > 0 ? Colors.white : const Color(0xFFFCA5A5),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Details Body Section
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Title & Single Price
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    product.formattedPrice,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),

                              // Description Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFBF9F5),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary),
                                        SizedBox(width: 6),
                                        Text(
                                          'Deskripsi Menu',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      product.description.isNotEmpty
                                          ? product.description
                                          : 'Racikan istimewa dari bahan pilihan dengan cita rasa khas Kopi Asik yang nikmat dan memikat.',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Size Selection
                              Text(
                                _isDrink ? 'Pilih Ukuran (Size)' : 'Pilihan Porsi',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _buildChoicePill(
                                    _isDrink ? 'Regular' : 'Regular (1 Porsi)',
                                    'Regular',
                                  ),
                                  const SizedBox(width: 12),
                                  _buildChoicePill(
                                    _isDrink ? 'Large (+Rp 5.000)' : 'Jumbo (+Rp 5.000)',
                                    'Large',
                                  ),
                                ],
                              ),
                              if (_isDrink) ...[
                                const SizedBox(height: 22),

                                // Sugar Level (Only for Drinks)
                                const Text(
                                  'Tingkat Manis (Sugar Level)',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _buildSugarPill('Normal Sugar'),
                                    _buildSugarPill('Less Sugar'),
                                    _buildSugarPill('No Sugar'),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 24),

                              // Quantity Selector Card
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Jumlah Pesanan',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Atur porsi yang ingin dibeli',
                                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9F7F2),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove_rounded, size: 18),
                                            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10),
                                            child: Text(
                                              '$_quantity',
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add_rounded, size: 18),
                                            onPressed: _quantity < product.stock ? () => setState(() => _quantity++) : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Sticky Bottom Bar
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, -4),
                          ),
                        ],
                        border: const Border(
                          top: BorderSide(color: AppColors.border, width: 1),
                        ),
                      ),
                      child: SafeArea(
                        child: Row(
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Biaya',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                                Text(
                                  'Rp ${_totalPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: product.stock > 0
                                      ? () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => CartCheckoutScreen(
                                                product: product,
                                                quantity: _quantity,
                                                size: _selectedSize,
                                                sugar: _selectedSugar,
                                                subtotal: _totalPrice,
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: Colors.grey.shade300,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        product.stock > 0 ? 'Pesan Sekarang' : 'Stok Habis',
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward_rounded, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoicePill(String label, String value) {
    final isSelected = _selectedSize == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedSize = value),
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFF9F7F2),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildSugarPill(String label) {
    final isSelected = _selectedSugar == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedSugar = label),
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFF9F7F2),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      color: AppColors.sageLight,
      child: const Center(
        child: Icon(Icons.coffee_rounded, size: 72, color: AppColors.primary),
      ),
    );
  }
}
