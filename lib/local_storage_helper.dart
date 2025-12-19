// local_storage_helper.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'item_belanja.dart';

class LocalStorageHelper {
  static const String _key = 'shopping_list_data';

  // Menyimpan data [cite: 151]
  Future<void> saveItems(List<ItemBelanja> items) async {
    final prefs = await SharedPreferences.getInstance(); // Mendapatkan instance SharedPreferences [cite: 153]
    
    // Konversi List<ItemBelanja> ke List<Map> [cite: 156]
    List<Map<String, dynamic>> itemsJson =
        items.map((item) => item.toJson()).toList(); 
        
    // Encode List<Map> ke JSON String [cite: 159]
    String itemsString = jsonEncode(itemsJson); 
    
    await prefs.setString(_key, itemsString); // Simpan String JSON [cite: 160]
  }

  // Membaca data [cite: 161]
  Future<List<ItemBelanja>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    String? itemsString = prefs.getString(_key); // Dapatkan String JSON [cite: 164, 165]

    if (itemsString != null) {
      // Decode String JSON ke List<dynamic> [cite: 167, 169]
      List<dynamic> itemsJson = jsonDecode(itemsString);
      
      // Konversi List<Map> kembali ke List<ItemBelanja> [cite: 170]
      return itemsJson.map((json) => ItemBelanja.fromJson(json)).toList();
    }
    return [];
  }
}