import 'package:flutter/material.dart';
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onOrder;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.isAdmin = false,
    this.onEdit,
    this.onDelete,
    this.onOrder,
    this.onTap,
  });

  bool get _isBestSeller {
    // Flag popular items (e.g. coffee latte, macchiato, croissant, or first few items)
    final nameLower = product.name.toLowerCase();
    return nameLower.contains('latte') ||
        nameLower.contains('caramel') ||
        nameLower.contains('croissant') ||
        product.id == 1 ||
        product.id == 2 ||
        product.id == 7;
  }

  String get _ratingText {
    // Deterministic realistic rating per product
    final ratings = ['4.9 (140+)', '4.8 (95+)', '4.7 (60+)', '4.9 (210+)', '4.8 (80+)'];
    return ratings[product.id % ratings.length];
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? (isAdmin ? onEdit : onOrder),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEBE6DE), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Header
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Stack(
                children: [
                  // Photo
                  SizedBox(
                    height: 132,
                    width: double.infinity,
                    child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                        ? Image.network(
                            product.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
                          )
                        : _buildFallbackImage(),
                  ),

                  // Top-Left Category Badge (Minimalist Dark Frosted Glass)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xCC1E293B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.categoryName.isNotEmpty ? product.categoryName : 'Menu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),

                  // Top-Right Rating Badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 12),
                          const SizedBox(width: 2.5),
                          Text(
                            _ratingText,
                            style: const TextStyle(
                              color: Color(0xFF1C1917),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom-Left Best Seller Badge (if applicable)
                  if (_isBestSeller)
                    Positioned(
                      bottom: 6,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFDC2626), Color(0xFFEA580C)],
                          ),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '🔥 Terlaris',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Bottom-Right Stock Indicator
                  Positioned(
                    bottom: 6,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xBF000000),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: product.stock > 0
                                  ? const Color(0xFF34D399) // Mint Green
                                  : const Color(0xFFF87171), // Red
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Stok ${product.stock}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C1917), // Deep Espresso
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),

                  // Description
                  Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'Racikan kopi pilihan dengan rasa khas...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF78716C), // Warm Stone Gray
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Bottom Row: Price & Actions (With Expanded & FittedBox to prevent any overflow)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Price Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Harga',
                              style: TextStyle(
                                fontSize: 8.5,
                                color: Color(0xFFA8A29E),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                product.formattedPrice,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E3932), // Forest Green
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),

                      // Action Button (Admin has Delete + Edit; Customer has Pesan)
                      if (isAdmin)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Delete button (soft red square with trash icon)
                            GestureDetector(
                              onTap: onDelete,
                              child: Container(
                                padding: const EdgeInsets.all(5.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFDC2626),
                                  size: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Edit button
                            GestureDetector(
                              onTap: onEdit,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3932),
                                  borderRadius: BorderRadius.circular(7),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x241E3932),
                                      blurRadius: 3,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit_rounded, size: 11, color: Colors.white),
                                    SizedBox(width: 2.5),
                                    Text(
                                      'Edit',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        // Customer: Pesan Button
                        GestureDetector(
                          onTap: onOrder ?? onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E3932),
                              borderRadius: BorderRadius.circular(7),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x241E3932),
                                  blurRadius: 3,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded, size: 12, color: Colors.white),
                                SizedBox(width: 2),
                                Text(
                                  'Pesan',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      color: const Color(0xFFF4EFE6),
      child: const Center(
        child: Icon(
          Icons.coffee_rounded,
          size: 34,
          color: Color(0xFFA8A29E),
        ),
      ),
    );
  }
}
