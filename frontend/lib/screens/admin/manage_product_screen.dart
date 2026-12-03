
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/product_service.dart';
import '../../config/api.dart';

class ManageProductScreen extends StatefulWidget {
  const ManageProductScreen({super.key});

  @override
  State<ManageProductScreen> createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen> {
  List products = [];
  bool isLoading = true;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final categoryController = TextEditingController();

  XFile? selectedImage;

  static const cream = Color(0xFFF7F0E6);
  static const mocha = Color(0xFF795548);
  static const espresso = Color(0xFF3E3028);
  static const caramel = Color(0xFFB88A65);
  static const beige = Color(0xFFE8D5C0);
  static const cardColor = Color(0xFFFFFCF7);

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    stockController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loadProducts() async {
    setState(() => isLoading = true);

    final result = await ProductService.getProducts();

    if (!mounted) return;

    setState(() {
      products = result['data'] ?? [];
      isLoading = false;
    });

    if (result['success'] != true) {
      showMessage(
        result['message']?.toString() ?? 'Gagal mengambil produk',
      );
    }
  }

  Future<void> pickImage(StateSetter setDialogState) async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setDialogState(() {
        selectedImage = image;
      });
    }
  }

  String getImageUrl(dynamic product) {
    final image = product['image_url'] ??
        product['image'] ??
        product['photo'];

    if (image == null || image.toString().isEmpty) return '';

    final value = image.toString();

    if (value.startsWith('http')) return value;

    final server = Api.baseUrl.replaceFirst('/api', '');

    return value.startsWith('/')
        ? '$server$value'
        : '$server/uploads/$value';
  }
  String rupiah(dynamic price) {
  final number = double.tryParse(price.toString()) ?? 0;
  final formatted = number.toInt().toString();

  return 'Rp ${formatted.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  )}';
}

  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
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
        borderSide: const BorderSide(color: caramel, width: 1.5),
      ),
    );
  }

  void showProductForm({Map? product}) {
    final isEdit = product != null;

    nameController.text = product?['name']?.toString() ?? '';
    descriptionController.text =
        product?['description']?.toString() ?? '';
    priceController.text = product?['price']?.toString() ?? '';
    stockController.text = product?['stock']?.toString() ?? '';
    categoryController.text =
        product?['category_id']?.toString() ?? '';

    selectedImage = null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                isEdit ? 'Edit Produk' : 'Tambah Produk',
                style: const TextStyle(
                  color: espresso,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: fieldDecoration('Nama Produk'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: fieldDecoration('Deskripsi'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: fieldDecoration('Harga'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: fieldDecoration('Stok'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: categoryController,
                        keyboardType: TextInputType.number,
                        decoration: fieldDecoration('ID Kategori'),
                      ),
                      const SizedBox(height: 18),

                      if (selectedImage != null)
                        FutureBuilder(
                          future: selectedImage!.readAsBytes(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const CircularProgressIndicator(
                                color: mocha,
                              );
                            }

                            return ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.memory(
                                snapshot.data!,
                                height: 140,
                                width: 140,
                                fit: BoxFit.cover,
                              ),
                            );
                          },
                        )
                      else if (isEdit && getImageUrl(product).isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            getImageUrl(product),
                            height: 140,
                            width: 140,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_not_supported,
                              size: 60,
                              color: mocha,
                            ),
                          ),
                        )
                      else
                        Container(
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            color: beige,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.add_a_photo,
                            color: mocha,
                            size: 40,
                          ),
                        ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: mocha,
                          side: const BorderSide(color: caramel),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => pickImage(setDialogState),
                        icon: const Icon(Icons.image),
                        label: const Text('Pilih Foto Produk'),
                      ),
                      if (!isEdit)
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Text(
                            'Foto produk wajib diunggah',
                            style: TextStyle(
                              color: mocha,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: mocha),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: espresso,
                    foregroundColor: cream,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text);
                    final stock = int.tryParse(stockController.text);
                    final categoryId =
                        int.tryParse(categoryController.text);

                    if (name.isEmpty ||
                        price == null ||
                        stock == null ||
                        categoryId == null ||
                        price < 0 ||
                        stock < 0 ||
                        categoryId < 1) {
                      showMessage('Lengkapi data produk dengan benar');
                      return;
                    }

                    if (!isEdit && selectedImage == null) {
                      showMessage('Foto produk wajib diunggah');
                      return;
                    }

                    final result = await ProductService.saveProduct(
                      id: isEdit
                          ? int.tryParse(product['id'].toString())
                          : null,
                      categoryId: categoryId,
                      name: name,
                      description: descriptionController.text.trim(),
                      price: price,
                      stock: stock,
                      image: selectedImage,
                    );

                    if (!mounted) return;

                    if (result['success'] == true) {
                      Navigator.pop(dialogContext);
                      showMessage(result['message'].toString());
                      loadProducts();
                    } else {
                      showMessage(
                        result['message']?.toString() ??
                            'Gagal menyimpan produk',
                      );
                    }
                  },
                  child: Text(isEdit ? 'Simpan' : 'Tambah'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Hapus Produk?',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Yakin ingin menghapus produk ini?',
          style: TextStyle(color: mocha),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal', style: TextStyle(color: mocha)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await ProductService.deleteProduct(id);

    if (!mounted) return;

    showMessage(
      success ? 'Produk berhasil dihapus' : 'Gagal menghapus produk',
    );

    if (success) loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Kelola Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: espresso,
        foregroundColor: cream,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: espresso,
        foregroundColor: cream,
        onPressed: () => showProductForm(),
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: mocha),
            )
          : products.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada produk',
                    style: TextStyle(color: mocha),
                  ),
                )
              : RefreshIndicator(
                  color: mocha,
                  onRefresh: loadProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final image = getImageUrl(product);

                      return Card(
                        color: cardColor,
                        elevation: 2,
                        shadowColor: mocha.withOpacity(0.1),
                        margin: const EdgeInsets.only(bottom: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          leading: image.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    image,
                                    width: 55,
                                    height: 55,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(
                                      Icons.local_cafe,
                                      color: mocha,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: beige,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.local_cafe,
                                    color: mocha,
                                  ),
                                ),
                          title: Text(
                            product['name']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: espresso,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              '${rupiah(product['price'])} • Stok ${product['stock']}',
                              style: const TextStyle(color: mocha),
                            ),
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(
                              Icons.more_vert,
                              color: mocha,
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                showProductForm(product: product);
                              } else if (value == 'delete') {
                                deleteProduct(
                                  int.parse(product['id'].toString()),
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus'),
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
