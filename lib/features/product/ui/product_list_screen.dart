import 'package:flutter/material.dart';
import 'package:latihan_ukk/features/product/ui/product_form_screen.dart';
import 'package:latihan_ukk/features/product/ui/product_detail_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../logic/product_services.dart';

class ProductListScreen extends StatelessWidget {
  final String searchQuery;
  final String? filterCategory;

  const ProductListScreen({
    super.key,
    required this.searchQuery,
    this.filterCategory,
  });

  @override
  Widget build(BuildContext context) {
    final ProductServices services = ProductServices();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: services.productStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Terjadi kesalahan: ${snapshot.error}",
              style: const TextStyle(color: AppColors.primaryPink),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryPink),
          );
        }

        final allProducts = snapshot.data ?? [];

        if (allProducts.isEmpty) {
          return const Center(
            child: Text(
              "Belum ada produk di database",
              style: TextStyle(color: AppColors.primaryPink),
            ),
          );
        }

        final filteredProducts = allProducts.where((p) {
          final name =
              (p['namaproduk'] ?? '').toString().toLowerCase();
          final matchesSearch =
              name.contains(searchQuery.toLowerCase());

          final dbCategory = p['kategori']?.toString();
          final matchesFilter =
              (filterCategory == null || filterCategory == "Semua")
                  ? true
                  : dbCategory == filterCategory;

          return matchesSearch && matchesFilter;
        }).toList();

        if (filteredProducts.isEmpty) {
          return const Center(
            child: Text(
              "Produk tidak ditemukan",
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            final p = filteredProducts[index];
            return _buildCapsuleCard(context, p);
          },
        );
      },
    );
  }

  // ================= CARD PRODUK =================
  Widget _buildCapsuleCard(
      BuildContext context, Map<String, dynamic> p) {

    // 🔥 FORMAT HARGA TANPA intl
    // 🔥 FORMAT HARGA TANPA DESIMAL
final rawHarga = p['harga'];
// Menggunakan .toDouble().toInt() untuk memastikan angka bulat meskipun dari DB datang sebagai double
final int hargaInt = (rawHarga is num) ? rawHarga.toInt() : 0; 
final String hargaFormatted = _formatRupiah(hargaInt);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProductDetailScreen(product: p),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(left: 10),
              padding:
                  const EdgeInsets.only(left: 100, right: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC1D6).withOpacity(0.5),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['namaproduk'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Color(0xFFB01E68),
                          ),
                        ),
                        Text(
                          "${p['kategori']}",
                          style: const TextStyle(
                            color: Color.fromARGB(
                                255, 118, 0, 39),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          hargaFormatted,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: Color(0xFFB01E68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Stok: ${p['stok']}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            constraints:
                                const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.edit,
                                color: Color(0xFFB01E68),
                                size: 18),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProductFormScreen(
                                          product: p),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            constraints:
                                const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.delete,
                                color: Color(0xFFB01E68),
                                size: 18),
                            onPressed: () =>
                                _confirmDelete(
                                    context, p['id']),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                    color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  p['gambar'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) =>
                          const Icon(Icons.icecream,
                              size: 40,
                              color: Color(0xFFB01E68)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= FORMAT RUPIAH =================
  String _formatRupiah(int value) {
    final str = value.toString();
    final buffer = StringBuffer('Rp ');
    for (int i = 0; i < str.length; i++) {
      buffer.write(str[i]);
      final pos = str.length - i - 1;
      if (pos % 3 == 0 && pos != 0) buffer.write('.');
    }
    return buffer.toString();
  }

  // ================= DELETE =================
  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          "Hapus Produk?",
          style: TextStyle(color: AppColors.primaryPink),
        ),
        content:
            const Text("Yakin ingin menghapus produk ini."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "Batal",
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPink,
            ),
            onPressed: () async {
              await ProductServices().deleteProduct(id);
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              "Hapus",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
