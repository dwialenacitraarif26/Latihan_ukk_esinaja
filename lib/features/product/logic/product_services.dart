import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductServices {
  final SupabaseClient supabase = Supabase.instance.client;

  // Mendengarkan data secara real-time
  Stream<List<Map<String, dynamic>>> get productStream =>
      supabase.from('produk').stream(primaryKey: ['id']).order('id', ascending: false);

  // Fungsi Upload Gambar (Disamakan namanya dengan yang dipanggil di Form)
  Future<String> uploadImageWebMobile(XFile pickedFile) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final path = 'public/$fileName.png';
    final bytes = await pickedFile.readAsBytes();
    
    await supabase.storage.from('produk_images').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/png'),
        );
    
    return supabase.storage.from('produk_images').getPublicUrl(path);
  }

  // Tambah Produk
  Future<void> addProduct(String name, String category, int price, int stock, String imageUrl) async {
    await supabase.from('produk').insert({
      'namaproduk': name,
      'harga': price,
      'stok': stock,
      'gambar': imageUrl,
      'kategori': category,
    });
  }

  // Update Produk (Pastikan semua parameter ini ada agar tidak error di Form)
  Future<void> updateProduct(int id, String name, String category, int price, int stock, String imageUrl) async {
    await supabase.from('produk').update({
      'namaproduk': name,
      'kategori': category,
      'harga': price,
      'stok': stock,
      'gambar': imageUrl,
    }).eq('id', id);
  }

  // Hapus Produk
  Future<void> deleteProduct(int id) async {
    await supabase.from('produk').delete().eq('id', id);
  }
}