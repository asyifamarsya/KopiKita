
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


import '../config/api.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import 'login_screen.dart';
import 'cart_screen.dart';
import 'order_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List products = [];
  List categories = [];

  bool isLoading = true;
  String errorMessage = '';
  String searchQuery = '';
  String selectedCategory = 'Semua';

  final TextEditingController searchController = TextEditingController();

  static const Color cream = Color(0xFFF7F0E6);
  static const Color mocha = Color(0xFF795548);
  static const Color espresso = Color(0xFF3E3028);
  static const Color caramel = Color(0xFFB88A65);
  static const Color beige = Color(0xFFE8D5C0);
  static const Color cardColor = Color(0xFFFFFCF7);
  static const Color accent = Color(0xFF792D3B);

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse(Api.products)),
        http.get(Uri.parse(Api.categories)),
      ]);

      final productResult = jsonDecode(responses[0].body);
      final categoryResult = jsonDecode(responses[1].body);

      if (!mounted) return;

      if (responses[0].statusCode == 200) {
        setState(() {
          products = productResult['data'] ?? [];

          if (responses[1].statusCode == 200) {
            categories = categoryResult['data'] ?? [];
          }

          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              productResult['message'] ?? 'Gagal mengambil produk';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server';
        isLoading = false;
      });
    }
  }

  List get filteredProducts {
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      final matchesSearch = name.contains(searchQuery.toLowerCase());

      final categoryId = product['category_id']?.toString();

      final selected = categories.where(
        (category) =>
            category['name']?.toString() == selectedCategory,
      );

      final matchesCategory = selectedCategory == 'Semua' ||
          (selected.isNotEmpty &&
              categoryId == selected.first['id'].toString()) ||
          product['category_name']?.toString() == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

String rupiah(dynamic price) {
  final number = double.tryParse(price.toString()) ?? 0;
  final formatted = number.toInt().toString();

  final result = formatted.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp $result';
}

  String imageUrl(dynamic product) {
    final image = product['image_url'] ??
        product['image'] ??
        product['photo'];

    if (image == null || image.toString().isEmpty) return '';

    final value = image.toString();

    if (value.startsWith('http')) return value;

    final serverUrl = Api.baseUrl.replaceFirst('/api', '');

    if (value.startsWith('/')) {
      return '$serverUrl$value';
    }

    return '$serverUrl/uploads/$value';
  }

  Future<void> addToCart(dynamic productId, int quantity) async {
    final id = int.tryParse(productId.toString());

    if (id == null) return;

    final result = await CartService.addToCart(id, quantity);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['success'] == true
              ? 'Produk berhasil masuk keranjang!'
              : result['message'].toString(),
        ),
        backgroundColor:
            result['success'] == true ? mocha : Colors.red,
      ),
    );
  }

  void showProductDetail(dynamic product) {
    int quantity = 1;
    final stock = int.tryParse(product['stock'].toString()) ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                22,
                22,
                MediaQuery.of(context).viewInsets.bottom + 25,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: beige,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: double.infinity,
                        height: 220,
                        child: imageUrl(product).isNotEmpty
                            ? Image.network(
                                imageUrl(product),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    productPlaceholder(),
                              )
                            : productPlaceholder(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      product['name']?.toString() ?? 'Produk',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: espresso,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      rupiah(product['price'] ?? 0),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: mocha,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      product['description']?.toString() ??
                          'Nikmati menu favorit dari KopiKita.',
                      style: const TextStyle(
                        color: mocha,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Stok tersedia: $stock',
                      style: const TextStyle(color: espresso),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        const Text(
                          'Jumlah',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: espresso,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: quantity > 1
                              ? () => setModalState(() => quantity--)
                              : null,
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: mocha,
                          ),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: espresso,
                          ),
                        ),
                        IconButton(
                          onPressed: quantity < stock
                              ? () => setModalState(() => quantity++)
                              : null,
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: mocha,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: stock < 1
                            ? null
                            : () async {
                                Navigator.pop(context);
                                await addToCart(
                                  product['id'],
                                  quantity,
                                );
                              },
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: Text(
                          stock < 1
                              ? 'Stok Habis'
                              : 'Tambah ke Keranjang',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: espresso,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget productPlaceholder() {
    return Container(
      color: beige,
      child: const Center(
        child: Icon(
          Icons.local_cafe_rounded,
          size: 65,
          color: mocha,
        ),
      ),
    );
  }

  Future<void> handleLogout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

Future<void> openCart() async {
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const CartScreen()),
  );

  if (!mounted) return;

  await loadProducts();
}

  void openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderScreen()),
    );
  }

  Widget categoryItem(String name, {bool horizontal = false}) {
    final isSelected = selectedCategory == name;

    return InkWell(
      onTap: () => setState(() => selectedCategory = name),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: horizontal ? null : double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 15,
        ),
        margin: EdgeInsets.only(
          right: horizontal ? 9 : 0,
          bottom: horizontal ? 0 : 7,
        ),
        decoration: BoxDecoration(
          color: isSelected ? beige : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: isSelected ? espresso : mocha,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget productCard(dynamic product) {
    final image = imageUrl(product);
    final stock = int.tryParse(product['stock'].toString()) ?? 0;

    return InkWell(
      onTap: () => showProductDetail(product),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE9E1D6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: image.isNotEmpty
                    ? Image.network(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            productPlaceholder(),
                      )
                    : productPlaceholder(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product['category_name'] != null)
                    Text(
                      product['category_name'].toString().toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: caramel,
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  const SizedBox(height: 6),

                  Text(
                    product['name']?.toString() ?? 'Produk',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: espresso,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          rupiah(product['price'] ?? 0),
                          style: const TextStyle(
                            color: mocha,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.add_circle,
                        color: espresso,
                        size: 27,
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    stock > 0 ? 'Stok: $stock' : 'Stok habis',
                    style: TextStyle(
                      color: stock > 0 ? mocha : Colors.red,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


Widget searchField() {
  return Container(
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: beige,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: espresso.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: TextField(
      controller: searchController,
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      style: const TextStyle(
        color: espresso,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: 'Cari menu favoritmu...',
        hintStyle: TextStyle(
          color: mocha.withOpacity(0.65),
          fontSize: 14,
        ),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 5, right: 8),
          child: Icon(
            Icons.search_rounded,
            color: caramel,
            size: 23,
          ),
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  searchController.clear();
                  setState(() => searchQuery = '');
                },
                icon: const Icon(
                  Icons.close_rounded,
                  color: mocha,
                  size: 19,
                ),
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    ),
  );
}


  Widget productGrid(int columns) {
    final displayedProducts = filteredProducts;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(60),
        child: Center(
          child: CircularProgressIndicator(color: mocha),
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          children: [
            Text(errorMessage),
            TextButton(
              onPressed: loadProducts,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (displayedProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(50),
        child: Center(
          child: Text(
            'Produk tidak ditemukan.',
            style: TextStyle(color: mocha),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayedProducts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 22,
        mainAxisSpacing: 22,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        return productCard(displayedProducts[index]);
      },
    );
  }

  Widget desktopMenu(double width) {
    final columns = width > 1250 ? 3 : 2;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 230,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PILIH KATEGORI',
                style: TextStyle(
                  color: mocha,
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 17),
              categoryItem('Semua'),
              ...categories.map(
                (category) => categoryItem(
                  category['name'].toString(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 45),

        Expanded(
          child: productGrid(columns),
        ),
      ],
    );
  }

  Widget mobileMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              categoryItem('Semua', horizontal: true),
              ...categories.map(
                (category) => categoryItem(
                  category['name'].toString(),
                  horizontal: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 500 ? 3 : 2;
            return productGrid(columns);
          },
        ),
      ],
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
        titleSpacing: 25,
        title: const Text(
          'KopiKita.',
          style: TextStyle(
            color: espresso,
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Pesanan Saya',
            onPressed: openOrders,
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Keranjang',
            onPressed: openCart,
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: handleLogout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 18),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadProducts,
        color: mocha,
        child: LayoutBuilder(
          builder: (context, screenConstraints) {
            final isDesktop = screenConstraints.maxWidth >= 850;
            final horizontalPadding =
                isDesktop ? 55.0 : 22.0;

            return ListView(
              children: [
                // HERO SECTION
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    isDesktop ? 75 : 45,
                    horizontalPadding,
                    isDesktop ? 75 : 45,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 9,
                            color: accent,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'MENU',
                            style: TextStyle(
                              color: mocha,
                              letterSpacing: 3,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Setiap cangkir, ',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: isDesktop ? 54 : 37,
                              height: 1.2,
                              color: espresso,
                            ),
                          ),
                          Text(
                            'dibuat untukmu.',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: isDesktop ? 54 : 37,
                              fontStyle: FontStyle.italic,
                              height: 1.2,
                              color: accent,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 760,
                        ),
                        child: const Text(
                          'Jelajahi seluruh menu KopiKita, mulai dari kopi favorit hingga racikan non-kopi dan camilan pilihan. Temukan teman terbaik untuk setiap harimu.',
                          style: TextStyle(
                            color: mocha,
                            fontSize: 16,
                            height: 1.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(
                  color: beige,
                  height: 1,
                  thickness: 1,
                ),

                // MENU SECTION
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    45,
                    horizontalPadding,
                    65,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Temukan menu favoritmu di sini.',
                        style: TextStyle(
                          color: mocha,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 30),

                      searchField(),

                      const SizedBox(height: 35),

                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Pilihan Menu',
                              style: TextStyle(
                                color: espresso,
                                fontFamily: 'serif',
                                fontSize: 28,
                              ),
                            ),
                          ),
                          Text(
                            '${filteredProducts.length} produk',
                            style: const TextStyle(
                              color: mocha,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      if (isDesktop)
                        desktopMenu(screenConstraints.maxWidth -
                            horizontalPadding * 2)
                      else
                        mobileMenu(),
                    ],
                  ),
                ),

                // FOOTER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: 20,
                  ),
                  color: espresso,
                  child: const Column(
                    children: [
                      Text(
                        'KopiKita.',
                        style: TextStyle(
                          color: cream,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'A little coffee, a lot of happiness. ☕',
                        style: TextStyle(
                          color: beige,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
