// main.dart
import 'package:flutter/material.dart';
import 'item_belanja.dart';
import 'local_storage_helper.dart'; // Import helper untuk data persisten
import 'dart:async'; // Untuk Future

void main() {
  runApp(const ShoppingListApp());
}

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Daftar Belanja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const ShoppingListScreen(),
    );
  }
}

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ItemBelanja> _shoppingList = [];
  final LocalStorageHelper _localStorage = LocalStorageHelper();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems(); // Muat data saat widget pertama kali dibuat [cite: 195, 436]
  }

  Future<void> _loadItems() async {
    final loadedItems = await _localStorage.loadItems();
    setState(() {
      _shoppingList = loadedItems;
      _isLoading = false;
    });
  }

  // 4. Total item yang sudah/belum dibeli
  int get _totalSudahDibeli =>
      _shoppingList.where((item) => item.sudahDibeli).length;

  int get _totalBelumDibeli =>
      _shoppingList.where((item) => !item.sudahDibeli).length;

  // --- Operasi CRUD ---

  Future<void> _addItem(String nama, int jumlah, String kategori) async {
    setState(() {
      // Panggil setState() untuk rebuild UI [cite: 114]
      _shoppingList.add(
        ItemBelanja(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          nama: nama,
          jumlah: jumlah,
          kategori: kategori,
        ),
      );
    });
    await _localStorage.saveItems(
      _shoppingList,
    ); // Simpan data setelah penambahan [cite: 426, 429]
  }

  Future<void> _toggleStatus(int index) async {
    setState(() {
      _shoppingList[index].sudahDibeli = !_shoppingList[index].sudahDibeli;
    });
    await _localStorage.saveItems(
      _shoppingList,
    ); // Simpan data setelah pembaruan status [cite: 428, 429]
  }

  Future<void> _deleteItem(int index) async {
    setState(() {
      _shoppingList.removeAt(index);
    });
    await _localStorage.saveItems(
      _shoppingList,
    ); // Simpan data setelah penghapusan [cite: 427, 429]
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item dihapus'),
        ), // Beri feedback kepada user [cite: 445]
      );
    }
  }

  // --- Dialog untuk Tambah/Edit Item ---
  void _showItemDialog({ItemBelanja? itemToEdit, int? index}) {
    if (!mounted) return;

    final isEdit = itemToEdit != null;
    final titleController = TextEditingController(
      text: isEdit ? itemToEdit.nama : '',
    );
    final jumlahController = TextEditingController(
      text: isEdit ? itemToEdit.jumlah.toString() : '1',
    );
    String selectedKategori = isEdit
        ? itemToEdit.kategori
        : daftarKategori.first;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            // Gunakan StatefulBuilder untuk mengelola state Dropdown dan loading
            return AlertDialog(
              title: Text(isEdit ? 'Edit Item Belanja' : 'Tambah Item Belanja'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      enabled: !isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Nama Item (1)',
                      ),
                    ),
                    TextField(
                      controller: jumlahController,
                      enabled: !isSaving,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah (1)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      // Input Kategori (2)
                      initialValue: selectedKategori,
                      onChanged: isSaving
                          ? null
                          : (String? newValue) {
                              if (newValue != null) {
                                setDialogState(() {
                                  selectedKategori = newValue;
                                });
                              }
                            },
                      decoration: const InputDecoration(
                        labelText: 'Kategori (2)',
                        border: OutlineInputBorder(),
                      ),
                      items: daftarKategori.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final nama = titleController.text.trim();
                          final jumlah =
                              int.tryParse(jumlahController.text.trim()) ?? 1;

                          if (nama.isNotEmpty && jumlah > 0) {
                            // Validasi input [cite: 442]
                            setDialogState(() {
                              isSaving = true;
                            });

                            try {
                              if (isEdit) {
                                // Implementasi edit (Update)
                                setState(() {
                                  itemToEdit.nama = nama;
                                  itemToEdit.jumlah = jumlah;
                                  itemToEdit.kategori = selectedKategori;
                                });
                                await _localStorage.saveItems(_shoppingList);
                              } else {
                                // Implementasi tambah (Create)
                                await _addItem(nama, jumlah, selectedKategori);
                              }

                              if (mounted && dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }
                            } catch (e) {
                              setDialogState(() {
                                isSaving = false;
                              });
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(isEdit ? 'Perbarui' : 'Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🛒 Daftar Belanja'),
        actions: [
          Center(
            // Menampilkan total item (4)
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                'Dibeli: $_totalSudahDibeli | Belum: $_totalBelumDibeli',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            ) // Gunakan loading indicator saat operasi async [cite: 444]
          : _shoppingList.isEmpty
          ? Center(
              // Tampilan jika list kosong [cite: 62]
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_basket_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada item belanja',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              // Menggunakan ListView.builder untuk data dinamis [cite: 48]
              itemCount: _shoppingList.length,
              itemBuilder: (context, index) {
                final item = _shoppingList[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: ListTile(
                    onTap: () =>
                        _showItemDialog(itemToEdit: item, index: index),
                    leading: Checkbox(
                      // Status (3)
                      value: item.sudahDibeli,
                      onChanged: (bool? newValue) async =>
                          await _toggleStatus(index),
                    ),
                    title: Text(
                      item.nama,
                      style: TextStyle(
                        decoration: item.sudahDibeli
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(
                      '${item.jumlah} pcs | ${item.kategori}',
                    ), // Nama item, Jumlah, Kategori (1, 2)
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async => await _deleteItem(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(),
        tooltip: 'Tambah Item',
        child: const Icon(Icons.add),
      ),
    );
  }
}
