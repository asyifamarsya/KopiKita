
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../login_screen.dart';
import 'admin_order_screen.dart';
import 'manage_category_screen.dart';
import 'manage_product_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  static const cream = Color(0xFFF7F0E6);
  static const mocha = Color(0xFF795548);
  static const espresso = Color(0xFF3E3028);
  static const caramel = Color(0xFFB88A65);
  static const beige = Color(0xFFE8D5C0);
  static const cardColor = Color(0xFFFFFCF7);

  Future<void> handleLogout(BuildContext context) async {
    await AuthService.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: cardColor,
      elevation: 2,
      shadowColor: mocha.withOpacity(0.12),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: beige,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: mocha, size: 27),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: espresso,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: mocha,
              fontSize: 12,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: caramel,
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: espresso,
        foregroundColor: cream,
        elevation: 0,
        title: const Text(
          'Admin KopiKita',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => handleLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 28,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: mocha.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(25),
                  ),
child: ClipRRect(
  borderRadius: BorderRadius.circular(25),
  child: Image.asset(
    'assets/kopikita_logo.png',
    width: 85,
    height: 85,
    fit: BoxFit.contain,
  ),
),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Selamat Datang, Admin!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: espresso,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Kelola aktivitas toko KopiKita di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mocha,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'MENU ADMIN',
            style: TextStyle(
              color: mocha,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          menuCard(
            icon: Icons.inventory_2,
            title: 'Kelola Produk',
            subtitle: 'Tambah, edit, dan hapus menu KopiKita.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManageProductScreen(),
                ),
              );
            },
          ),

          menuCard(
            icon: Icons.category,
            title: 'Kelola Kategori',
            subtitle: 'Tambah, edit, dan hapus kategori menu.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManageCategoryScreen(),
                ),
              );
            },
          ),

          menuCard(
            icon: Icons.receipt_long,
            title: 'Kelola Pesanan',
            subtitle: 'Lihat pesanan dan ubah status pelanggan.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminOrderScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
