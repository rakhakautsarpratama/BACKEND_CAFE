import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/colors.dart';
import '../models/order_model.dart';

class ReceiptModal extends StatelessWidget {
  final String orderNumber;
  final String customerName;
  final double totalAmount;
  final String paymentMethod;
  final String? notes;
  final DateTime dateTime;
  final String status;
  final List<ReceiptItemData> items;

  const ReceiptModal({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.totalAmount,
    required this.paymentMethod,
    this.notes,
    required this.dateTime,
    this.status = 'completed',
    required this.items,
  });

  /// Factory helper from OrderModel
  factory ReceiptModal.fromOrder(OrderModel order) {
    return ReceiptModal(
      orderNumber: order.orderNumber,
      customerName: order.customerName,
      totalAmount: order.totalAmount,
      paymentMethod: order.paymentMethod,
      notes: order.notes,
      dateTime: order.createdAt,
      status: order.status,
      items: order.items
          .map((i) => ReceiptItemData(
                name: i.productName,
                quantity: i.quantity,
                price: i.price,
                subtotal: i.subtotal,
              ))
          .toList(),
    );
  }

  /// Show dialog helper
  static void show(BuildContext context, {required OrderModel order}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ReceiptModal.fromOrder(order),
        ),
      ),
    );
  }

  /// Show dialog from individual parameters (useful right after checkout)
  static void showCustom(
    BuildContext context, {
    required String orderNumber,
    required String customerName,
    required double totalAmount,
    required String paymentMethod,
    String? notes,
    DateTime? dateTime,
    String status = 'pending',
    required List<ReceiptItemData> items,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ReceiptModal(
            orderNumber: orderNumber,
            customerName: customerName,
            totalAmount: totalAmount,
            paymentMethod: paymentMethod,
            notes: notes,
            dateTime: dateTime ?? DateTime.now(),
            status: status,
            items: items,
          ),
        ),
      ),
    );
  }

  String _formatRp(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yyyy HH:mm:ss').format(dateTime);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Bar Actions
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF1E3932), // Forest Green Header
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Struk Pembayaran Cafe',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Thermal Receipt Body (Scrollable if lots of items)
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Cafe Logo & Header
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF7F2),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFC67C4E), width: 1.5),
                    ),
                    child: const Icon(Icons.coffee_rounded, color: Color(0xFF1E3932), size: 26),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'KOPI ASIK',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      color: Color(0xFF1C1917),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'SMK TARUNA BHAKTI - UJI LEVEL RPL',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF44403C),
                    ),
                  ),
                  const Text(
                    'Jl. Pekapuran No. 1, Curug, Cimanggis, Depok',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      color: Color(0xFF78716C),
                    ),
                  ),
                  const Text(
                    'Telp: (021) 874 4810 • POS Terminal #01',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      color: Color(0xFF78716C),
                    ),
                  ),

                  const SizedBox(height: 14),
                  _buildDashedLine(),
                  const SizedBox(height: 10),

                  // Metadata Info
                  _buildMetaRow('No. Nota', orderNumber),
                  _buildMetaRow('Tanggal', formattedDate),
                  _buildMetaRow('Kasir', 'POS Digital (Barista)'),
                  _buildMetaRow('Pelanggan', customerName),
                  if (notes != null && notes!.isNotEmpty)
                    _buildMetaRow('Catatan', notes!),

                  const SizedBox(height: 10),
                  _buildDashedLine(),
                  const SizedBox(height: 12),

                  // Table Header
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ITEM PESANAN',
                        style: TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF44403C)),
                      ),
                      Text(
                        'TOTAL',
                        style: TextStyle(fontFamily: 'monospace', fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF44403C)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Items List
                  if (items.isEmpty)
                    _buildItemRow('Pesanan Menu Kopi Asik', 1, totalAmount, totalAmount)
                  else
                    ...items.map((item) => _buildItemRow(item.name, item.quantity, item.price, item.subtotal)),

                  const SizedBox(height: 8),
                  _buildDashedLine(),
                  const SizedBox(height: 10),

                  // Pricing Calculation
                  _buildPriceRow('Subtotal Pesanan', _formatRp(totalAmount)),
                  _buildPriceRow('Diskon Promosi', 'Rp 0'),
                  _buildPriceRow('Pajak Resto (PB1 0%)', 'Rp 0'),
                  const SizedBox(height: 6),
                  _buildDashedLine(),
                  const SizedBox(height: 8),

                  // Grand Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL BAYAR',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E3932),
                        ),
                      ),
                      Text(
                        _formatRp(totalAmount),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E3932),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildMetaRow('Metode Pembayaran', paymentMethod.toUpperCase()),
                  _buildMetaRow(
                    'Status',
                    status.toLowerCase() == 'completed'
                        ? 'LUNAS (SELESAI)'
                        : (status.toLowerCase() == 'processing' ? 'DIPROSES BARISTA' : 'MENUNGGU KONFIRMASI'),
                  ),

                  const SizedBox(height: 14),
                  _buildDashedLine(),
                  const SizedBox(height: 14),

                  // Barcode Graphic Mockup
                  _buildBarcodeGraphic(orderNumber),

                  const SizedBox(height: 14),
                  const Text(
                    '*** TERIMA KASIH ATAS KUNJUNGAN ANDA ***',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF44403C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Wi-Fi: KopiAsik_Free | Pass: nikmatkopi\nInstagram: @kopiasik.tb',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9,
                      color: Color(0xFF78716C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Simpan struk ini sebagai bukti transaksi yang sah.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 8.5,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFFA8A29E),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Button Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Tutup'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Row(
                            children: [
                              Icon(Icons.print_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text('Perintah cetak terkirim ke printer kasir thermal Kopi Asik!'),
                              ),
                            ],
                          ),
                          backgroundColor: Color(0xFF1E3932),
                          duration: Duration(seconds: 3),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.print_rounded, size: 16, color: Colors.white),
                    label: const Text('Cetak Struk', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3932),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedLine() {
    return Row(
      children: List.generate(
        35,
        (index) => Expanded(
          child: Container(
            color: index % 2 == 0 ? const Color(0xFFD6D3D1) : Colors.transparent,
            height: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: Color(0xFF78716C),
              ),
            ),
          ),
          const Text(': ', style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: Color(0xFF78716C))),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1917),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(String name, int qty, double price, double subtotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1917),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$qty x ${_formatRp(price)}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: Color(0xFF78716C),
                ),
              ),
              Text(
                _formatRp(subtotal),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1C1917),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.5,
              color: Color(0xFF57534E),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1C1917),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarcodeGraphic(String code) {
    return Column(
      children: [
        SizedBox(
          height: 38,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(46, (index) {
              final isBar = (index % 5 != 0);
              final width = (index % 3 == 0) ? 2.5 : 1.2;
              return Container(
                width: width,
                color: isBar ? Colors.black87 : Colors.transparent,
                margin: const EdgeInsets.symmetric(horizontal: 1.0),
              );
            }),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '* $code *',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 9.5,
            letterSpacing: 2,
            color: Color(0xFF44403C),
          ),
        ),
      ],
    );
  }
}

class ReceiptItemData {
  final String name;
  final int quantity;
  final double price;
  final double subtotal;

  ReceiptItemData({
    required this.name,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });
}
