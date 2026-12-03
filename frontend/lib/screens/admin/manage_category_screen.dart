
import 'package:flutter/material.dart';
import '../../services/category_service.dart';

class ManageCategoryScreen extends StatefulWidget {
  const ManageCategoryScreen({super.key});

  @override
  State<ManageCategoryScreen> createState() =>
      _ManageCategoryScreenState();
}

class _ManageCategoryScreenState extends State<ManageCategoryScreen> {
  List categories = [];
  bool isLoading = true;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  static const cream = Color(0xFFF7F0E6);
  static const mocha = Color(0xFF795548);
  static const espresso = Color(0xFF3E3028);
  static const caramel = Color(0xFFB88A65);
  static const beige = Color(0xFFE8D5C0);
  static const cardColor = Color(0xFFFFFCF7);

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    setState(() => isLoading = true);

    final result = await CategoryService.getCategories();

    if (!mounted) return;

    setState(() {
      categories = result['data'] ?? [];
      isLoading = false;
    });

    if (result['success'] != true) {
      showMessage(result['message']?.toString() ?? 'Gagal mengambil kategori');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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

  void showCategoryForm({Map? category}) {
    final isEdit = category != null;

    nameController.text =
        isEdit ? category['name']?.toString() ?? '' : '';

    descriptionController.text =
        isEdit ? category['description']?.toString() ?? '' : '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isEdit ? 'Edit Kategori' : 'Tambah Kategori',
            style: const TextStyle(
              color: espresso,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: fieldDecoration('Nama Kategori'),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: fieldDecoration('Deskripsi'),
                ),
              ],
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
                final description = descriptionController.text.trim();

                if (name.length < 2) {
                  showMessage('Nama kategori minimal 2 karakter');
                  return;
                }

                final data = {
                  'name': name,
                  'description': description.isEmpty ? null : description,
                };

                final result = isEdit
                    ? await CategoryService.updateCategory(
                        category['id'],
                        data,
                      )
                    : await CategoryService.createCategory(data);

                if (!mounted) return;

                Navigator.pop(dialogContext);
                showMessage(
                  result['message']?.toString() ?? 'Selesai',
                );

                if (result['success'] == true) {
                  loadCategories();
                }
              },
              child: Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteCategory(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Hapus Kategori?',
          style: TextStyle(
            color: espresso,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Yakin ingin menghapus kategori ini?',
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

    final result = await CategoryService.deleteCategory(id);

    if (!mounted) return;

    showMessage(result['message']?.toString() ?? 'Selesai');

    if (result['success'] == true) {
      loadCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Kelola Kategori',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: espresso,
        foregroundColor: cream,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: espresso,
        foregroundColor: cream,
        onPressed: () => showCategoryForm(),
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: mocha),
            )
          : categories.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada kategori',
                    style: TextStyle(color: mocha),
                  ),
                )
              : RefreshIndicator(
                  color: mocha,
                  onRefresh: loadCategories,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];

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
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: beige,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.category,
                              color: mocha,
                            ),
                          ),
                          title: Text(
                            category['name']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: espresso,
                            ),
                          ),
                          subtitle: Text(
                            category['description']?.toString().isNotEmpty == true
                                ? category['description'].toString()
                                : 'Tidak ada deskripsi',
                            style: const TextStyle(color: mocha),
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: mocha),
                            onSelected: (value) {
                              if (value == 'edit') {
                                showCategoryForm(category: category);
                              } else if (value == 'delete') {
                                deleteCategory(
                                  int.parse(category['id'].toString()),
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
