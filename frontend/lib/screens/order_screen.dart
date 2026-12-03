
import 'package:flutter/material.dart';
import '../services/order_service.dart';
import 'order_detail_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List orders = [];
  bool isLoading = true;

  static const Color cream = Color(0xFFF7F0E6);
  static const Color mocha = Color(0xFF795548);
  static const Color espresso = Color(0xFF3E3028);
  static const Color caramel = Color(0xFFB88A65);
  static const Color beige = Color(0xFFE8D5C0);
  static const Color cardColor = Color(0xFFFFFCF7);

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() => isLoading = true);

    final result = await OrderService.getOrders();

    if (!mounted) return;

    setState(() {
      orders = result['data'] ?? [];
      isLoading = false;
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

  String paymentMethod(dynamic value) {
    return value?.toString() ?? 'Cash';
  }

  void openDetail(int id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailScreen(orderId: id),
      ),
    );
  }

  Widget emptyOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 115,
              height: 115,
              decoration: BoxDecoration(
                color: beige,
                borderRadius: BorderRadius.circular(35),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 55,
                color: espresso,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Belum Ada Pesanan',
              style: TextStyle(
                color: espresso,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Pesanan yang kamu buat akan muncul di halaman ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mocha,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.coffee),
              label: const Text('Jelajahi Menu'),
              style: OutlinedButton.styleFrom(
                foregroundColor: espresso,
                side: const BorderSide(color: caramel),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget orderCard(dynamic order) {
    final status = order['status']?.toString() ?? 'Pending';
    final id = int.tryParse(order['id'].toString()) ?? 0;
    final color = statusColor(status);

    return InkWell(
      onTap: () => openDetail(id),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(17),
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
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: espresso,
                    size: 27,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesanan #$id',
                        style: const TextStyle(
                          color: espresso,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Pembayaran: ${paymentMethod(order['payment_method'])}',
                        style: const TextStyle(
                          color: mocha,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: caramel,
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: Divider(color: beige, height: 1),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(
                    color: mocha,
                    fontSize: 13,
                  ),
                ),
                Text(
                  rupiah(order['total_price']),
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),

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
                    horizontal: 13,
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
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
          'Pesanan Saya',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadOrders,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: mocha,
              ),
            )
          : orders.isEmpty
              ? emptyOrders()
              : RefreshIndicator(
                  color: mocha,
                  onRefresh: loadOrders,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Riwayat Pesanan',
                        style: TextStyle(
                          fontFamily: 'serif',
                          color: espresso,
                          fontSize: 29,
                        ),
                      ),

                      const SizedBox(height: 7),

                      const Text(
                        'Pantau pesanan dan status pembelianmu di sini.',
                        style: TextStyle(
                          color: mocha,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 23),

                      ...orders.map(orderCard),
                    ],
                  ),
                ),
    );
  }
}
