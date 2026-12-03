
import 'package:flutter/material.dart';
import '../../services/order_service.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  List orders = [];
  bool isLoading = true;

  static const cream = Color(0xFFF7F0E6);
  static const mocha = Color(0xFF795548);
  static const espresso = Color(0xFF3E3028);
  static const caramel = Color(0xFFB88A65);
  static const beige = Color(0xFFE8D5C0);
  static const cardColor = Color(0xFFFFFCF7);

  final List<String> statuses = [
    'Pending',
    'Diproses',
    'Selesai',
    'Dibatalkan',
  ];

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
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      case 'diproses':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Future<void> changeStatus(int id, String status) async {
    final result = await OrderService.updateOrderStatus(id, status);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Status diperbarui'),
      ),
    );

    if (result['success'] == true) {
      loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Kelola Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: espresso,
        foregroundColor: cream,
        actions: [
          IconButton(
            onPressed: loadOrders,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: mocha),
            )
          : orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.receipt_long, size: 65, color: caramel),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada pesanan',
                        style: TextStyle(
                          color: espresso,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: mocha,
                  onRefresh: loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final status =
                          order['status']?.toString() ?? 'Pending';

                      return Card(
                        color: cardColor,
                        elevation: 2,
                        shadowColor: mocha.withOpacity(0.12),
                        margin: const EdgeInsets.only(bottom: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(17),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: beige,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.receipt_long,
                                      color: mocha,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Pesanan #${order['id']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                        color: espresso,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor(status).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: statusColor(status),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'Pelanggan: ${order['customer_name'] ?? '-'}',
                                style: const TextStyle(color: mocha),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'Total: ${rupiah(order['total_price'])}',
                                style: const TextStyle(
                                  color: espresso,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              if (order['payment_method'] != null) ...[
                                const SizedBox(height: 7),
                                Text(
                                  'Pembayaran: ${order['payment_method']}',
                                  style: const TextStyle(color: mocha),
                                ),
                              ],
                              const SizedBox(height: 18),
                              DropdownButtonFormField<String>(
                                value: statuses.contains(status)
                                    ? status
                                    : 'Pending',
                                decoration: InputDecoration(
                                  labelText: 'Ubah Status Pesanan',
                                  labelStyle: const TextStyle(color: mocha),
                                  filled: true,
                                  fillColor: cream,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: beige),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: caramel),
                                  ),
                                ),
                                items: statuses.map((value) {
                                  return DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null && value != status) {
                                    changeStatus(
                                      int.parse(order['id'].toString()),
                                      value,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
