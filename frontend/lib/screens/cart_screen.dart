
import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../config/api.dart';
import 'order_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List cartItems = [];
  bool isLoading = true;
  bool isCheckingOut = false;
  double total = 0;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String selectedPayment = 'Cash';

  static const Color cream = Color(0xFFF7F0E6);
  static const Color mocha = Color(0xFF795548);
  static const Color espresso = Color(0xFF3E3028);
  static const Color caramel = Color(0xFFB88A65);
  static const Color beige = Color(0xFFE8D5C0);
  static const Color cardColor = Color(0xFFFFFCF7);

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  String getCartImageUrl(dynamic image) {
    if (image == null || image.toString().isEmpty) {
      return '';
    }

    final imagePath = image.toString();

    if (imagePath.startsWith('http')) {
      return imagePath;
    }

    final serverUrl = Api.baseUrl.replaceFirst('/api', '');

    return '$serverUrl${imagePath.startsWith('/') ? '' : '/'}$imagePath';
  }

  String rupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;
    final formatted = number.toInt().toString();

    return 'Rp ${formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  Future<void> loadCart() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    final result = await CartService.getCart();

    if (!mounted) return;

    setState(() {
      cartItems = result['data'] ?? [];
      total = double.tryParse(result['total'].toString()) ?? 0;
      isLoading = false;
    });
  }

  Future<void> changeQuantity(int id, int quantity) async {
    if (quantity < 1) return;

    final success = await CartService.updateCart(id, quantity);

    if (!mounted) return;

    if (success) {
      await loadCart();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengubah jumlah produk. Periksa stok.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deleteItem(int id) async {
    final success = await CartService.removeItem(id);

    if (!mounted) return;

    if (success) {
      await loadCart();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus produk'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> handleCheckout() async {
    if (cartItems.isEmpty || isCheckingOut) return;

    final formKey = GlobalKey<FormState>();
    String paymentMethod = selectedPayment;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Data Pemesanan',
                style: TextStyle(
                  color: espresso,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Isi data penerima pesanan terlebih dahulu.',
                        style: TextStyle(color: mocha, fontSize: 13),
                      ),
                      const SizedBox(height: 18),

                      checkoutField(
                        controller: nameController,
                        label: 'Nama Penerima',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Nama minimal 2 karakter';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 13),

                      checkoutField(
                        controller: phoneController,
                        label: 'Nomor HP',
                        hint: 'Contoh: 081234567890',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          final phone = value?.trim() ?? '';
                          if (phone.length < 10) {
                            return 'Nomor HP minimal 10 digit';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 13),

                      checkoutField(
                        controller: addressController,
                        label: 'Alamat',
                        hint: 'Masukkan alamat lengkap',
                        icon: Icons.location_on_outlined,
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().length < 5) {
                            return 'Alamat wajib diisi';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Metode Pembayaran',
                        style: TextStyle(
                          color: espresso,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      paymentChoice(
                        title: 'Cash',
                        subtitle: 'Bayar langsung di kasir',
                        icon: Icons.money_rounded,
                        selected: paymentMethod,
                        onTap: () {
                          setDialogState(() => paymentMethod = 'Cash');
                        },
                      ),

                      paymentChoice(
                        title: 'QRIS',
                        subtitle: 'Pembayaran melalui QRIS',
                        icon: Icons.qr_code_rounded,
                        selected: paymentMethod,
                        onTap: () {
                          setDialogState(() => paymentMethod = 'QRIS');
                        },
                      ),

                      paymentChoice(
                        title: 'Transfer',
                        subtitle: 'Pembayaran melalui transfer',
                        icon: Icons.account_balance_rounded,
                        selected: paymentMethod,
                        onTap: () {
                          setDialogState(() => paymentMethod = 'Transfer');
                        },
                      ),

                      const SizedBox(height: 15),

                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: cream,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pesanan',
                              style: TextStyle(
                                color: espresso,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              rupiah(total),
                              style: const TextStyle(
                                color: mocha,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: mocha),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: espresso,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Konfirmasi Pesanan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;

    selectedPayment = paymentMethod;

    setState(() => isCheckingOut = true);

    final result = await CartService.checkout(
      customerName: nameController.text.trim(),
      customerPhone: phoneController.text.trim(),
      customerAddress: addressController.text.trim(),
      paymentMethod: paymentMethod,
    );

    if (!mounted) return;

    setState(() => isCheckingOut = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dibuat!'),
          backgroundColor: mocha,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OrderScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'].toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget checkoutField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: espresso,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(color: espresso, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: caramel, fontSize: 13),
            prefixIcon: Icon(icon, color: mocha, size: 20),
            filled: true,
            fillColor: cream,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: beige),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: beige),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: caramel, width: 1.5),
            ),
            errorStyle: const TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget paymentChoice({
    required String title,
    required String subtitle,
    required IconData icon,
    required String selected,
    required VoidCallback onTap,
  }) {
    final isSelected = selected == title;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isSelected ? beige.withValues(alpha: 0.5) : cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? caramel : beige,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: mocha),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: espresso,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: mocha,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected ? mocha : caramel,
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyCart() {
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
                Icons.shopping_bag_outlined,
                size: 55,
                color: espresso,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Keranjang Masih Kosong',
              style: TextStyle(
                color: espresso,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Yuk, pilih menu favoritmu dan nikmati kopi bersama KopiKita.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mocha, height: 1.5),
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

  Widget cartItemCard(dynamic item) {
    final id = int.tryParse(item['id'].toString()) ?? 0;
    final quantity = int.tryParse(item['quantity'].toString()) ?? 1;
    final price = double.tryParse(item['price'].toString()) ?? 0;
    final imageUrl = getCartImageUrl(item['image']);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: beige),
        boxShadow: [
          BoxShadow(
            color: espresso.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: 75,
              height: 75,
              color: beige,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.local_cafe_rounded,
                          size: 32,
                          color: espresso,
                        );
                      },
                    )
                  : const Icon(
                      Icons.local_cafe_rounded,
                      size: 32,
                      color: espresso,
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name']?.toString() ?? 'Produk',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: espresso,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  rupiah(price),
                  style: const TextStyle(
                    color: mocha,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    quantityButton(
                      Icons.remove,
                      () => changeQuantity(id, quantity - 1),
                      disabled: quantity <= 1,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(
                          color: espresso,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    quantityButton(
                      Icons.add,
                      () => changeQuantity(id, quantity + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => deleteItem(id),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFF9B4141),
            ),
            tooltip: 'Hapus produk',
          ),
        ],
      ),
    );
  }

  Widget quantityButton(
    IconData icon,
    VoidCallback onPressed, {
    bool disabled = false,
  }) {
    return InkWell(
      onTap: disabled ? null : onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(
          color: disabled ? beige.withValues(alpha: 0.5) : beige,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 17,
          color: disabled ? caramel : espresso,
        ),
      ),
    );
  }

  Widget checkoutSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
      decoration: BoxDecoration(
        color: cardColor,
        border: const Border(top: BorderSide(color: beige)),
        boxShadow: [
          BoxShadow(
            color: espresso.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  color: espresso,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                rupiah(total),
                style: const TextStyle(
                  color: mocha,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Isi data penerima sebelum menyelesaikan pesanan.',
              style: TextStyle(color: mocha, fontSize: 12),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton(
              onPressed: isCheckingOut ? null : handleCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: espresso,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: isCheckingOut
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'CHECKOUT SEKARANG',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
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
          'Keranjang Saya',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: espresso),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: mocha),
            )
          : cartItems.isEmpty
              ? emptyCart()
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          const Text(
                            'Pesananmu',
                            style: TextStyle(
                              fontFamily: 'serif',
                              color: espresso,
                              fontSize: 29,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Periksa kembali menu pilihanmu sebelum checkout.',
                            style: TextStyle(
                              color: mocha,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 23),
                          ...cartItems.map(cartItemCard),
                        ],
                      ),
                    ),
                    checkoutSummary(),
                  ],
                ),
    );
  }
}
