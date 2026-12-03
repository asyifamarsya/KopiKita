
import 'package:flutter/material.dart';
import '../services/order_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Map<String, dynamic>? order;
  bool isLoading = true;
  String errorMessage = '';

  static const Color cream = Color(0xFFF7F0E6);
  static const Color mocha = Color(0xFF795548);
  static const Color espresso = Color(0xFF3E3028);
  static const Color caramel = Color(0xFFB88A65);
  static const Color beige = Color(0xFFE8D5C0);
  static const Color cardColor = Color(0xFFFFFCF7);

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  Future<void> loadDetail() async {
    final result = await OrderService.getOrderDetail(widget.orderId);

    if (!mounted) return;

    setState(() {
      isLoading = false;

      if (result['success'] == true && result['data'] != null) {
        order = Map<String, dynamic>.from(result['data']);
      } else {
        errorMessage =
            result['message'] ?? 'Gagal mengambil detail pesanan';
      }
    });
  }

String rupiah(dynamic value) {
  final number = double.tryParse(value.toString()) ?? 0;
  final formatted = number.toInt().toString();

  return 'Rp ${formatted.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  )}';
}

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return const Color(0xFF477653);
      case 'dibatalkan':
        return const Color(0xFFAA4949);
      case 'diproses':
        return const Color(0xFF557A9B);
      default:
        return caramel;
    }
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: mocha,
              fontSize: 13,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: espresso,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget orderInformation() {
    final status = order!['status']?.toString() ?? 'Pending';
    final color = statusColor(status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: beige),
        boxShadow: [
          BoxShadow(
            color: espresso.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: beige,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: espresso,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  'Pesanan #${order!['id']}',
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: beige),
          ),

          infoRow(
            'Pelanggan',
            order!['customer_name']?.toString() ?? '-',
          ),

          infoRow(
            'Metode Pembayaran',
            order!['payment_method']?.toString() ?? '-',
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Pesanan',
                style: TextStyle(
                  color: mocha,
                  fontSize: 13,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget productItem(dynamic item) {
    final quantity = item['quantity']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: beige),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: beige,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_cafe_rounded,
              color: espresso,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['product_name']?.toString() ?? '-',
                  style: const TextStyle(
                    color: espresso,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$quantity x ${rupiah(item['price'])}',
                  style: const TextStyle(
                    color: mocha,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            rupiah(item['subtotal']),
            style: const TextStyle(
              color: espresso,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget totalCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              'Total Pembayaran',
              style: TextStyle(
                color: espresso,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            rupiah(order!['total_price']),
            style: const TextStyle(
              color: espresso,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: espresso,
        elevation: 0,
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: mocha),
            )
          : order == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 55,
                          color: caramel,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: mocha),
                        ),
                        const SizedBox(height: 15),
                        OutlinedButton.icon(
                          onPressed: loadDetail,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: espresso,
                            side: const BorderSide(color: caramel),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Your Order',
                      style: TextStyle(
                        color: mocha,
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Rincian Pesanan',
                      style: TextStyle(
                        fontFamily: 'serif',
                        color: espresso,
                        fontSize: 30,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Berikut detail pesanan KopiKita kamu.',
                      style: TextStyle(
                        color: mocha,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 23),

                    orderInformation(),

                    const SizedBox(height: 25),

                    const Text(
                      'Produk yang Dibeli',
                      style: TextStyle(
                        color: espresso,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 13),

                    ...((order!['items'] as List?) ?? [])
                        .map(productItem),

                    const SizedBox(height: 10),

                    totalCard(),

                    const SizedBox(height: 25),

                    const Center(
                      child: Text(
                        'MADE WITH LOVE & COFFEE',
                        style: TextStyle(
                          color: mocha,
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
