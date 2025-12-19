// item_belanja.dart

class ItemBelanja {
  String id;
  String nama; // 1. Nama item
  int jumlah; // 1. Jumlah
  String kategori; // 2. Kategori
  bool sudahDibeli; // 3. Status (Sudah dibeli/Belum)

  ItemBelanja({
    required this.id,
    required this.nama,
    required this.jumlah,
    required this.kategori,
    this.sudahDibeli = false,
  });

  // Konversi dari Map ke Object (Deserialisasi dari storage) [cite: 23]
  factory ItemBelanja.fromJson(Map<String, dynamic> json) {
    return ItemBelanja(
      id: json['id'],
      nama: json['nama'],
      jumlah: json['jumlah'],
      kategori: json['kategori'],
      sudahDibeli: json['sudahDibeli'] as bool,
    );
  }

  // Konversi dari Object ke Map (Serialisasi untuk disimpan ke storage) [cite: 32]
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'jumlah': jumlah,
      'kategori': kategori,
      'sudahDibeli': sudahDibeli,
    };
  }
}

// Daftar kategori yang tersedia
const List<String> daftarKategori = [
  'Makanan',
  'Minuman',
  'Elektronik',
  'Kebutuhan Rumah Tangga',
  'Lain-lain',
];