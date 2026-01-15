import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  // Menerima data produk dari halaman sebelumnya
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 100,
        elevation: 0,
        backgroundColor: Colors.white,
        leading: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Padding(
          padding: EdgeInsets.only(top: 20),
          child: Text(
            "Detail Produk",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Gambar Produk
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  product['gambar'] ?? '',
                  height: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.icecream, size: 100, color: AppColors.primaryPink),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Nama Produk
            Text(
              product['namaproduk'] ?? '',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 150, 31, 71),
              ),
            ),
            const SizedBox(height: 40),
            // Informasi Detail (Harga, Stok, Kategori)
            _buildDetailRow("Harga", "Rp ${product['harga']}"),
            _buildDetailRow("Stok", "${product['stok']}"),
            _buildDetailRow("Kategori", "${product['kategori']}"),
          ],
        ),
      ),
    );
  }

  // Widget pendukung untuk baris informasi yang sudah diperbaiki
  Widget _buildDetailRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20), // Jarak antar kotak detail
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.primaryPink.withOpacity(0.7),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // BAGIAN 1: Label rata kiri dengan ruang yang proporsional
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),

          // BAGIAN 2: Titik dua (:) tetap di posisi tengah yang sejajar
          const SizedBox(
            width: 20,
            child: Text(
              ":",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // BAGIAN 3: Keterangan (Value) otomatis rata kanan
          Expanded(
            flex: 4,
            child: Text(
              value,
              textAlign: TextAlign.right, // Membuat teks mepet ke kanan kotak
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}