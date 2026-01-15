import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../product/logic/product_services.dart';
import 'petugas_settings_screen.dart'; // Halaman pengaturan petugas

class PetugasMainScreen extends StatefulWidget {
  const PetugasMainScreen({super.key});

  @override
  State<PetugasMainScreen> createState() => _PetugasMainScreenState();
}

class _PetugasMainScreenState extends State<PetugasMainScreen> {
  int _selectedIndex = 1; // Default ke tab Produk agar mirip screenshot
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    // List halaman untuk Bottom Navigation
    final List<Widget> _pages = [
      const Center(child: Text("Halaman Beranda")), // Beranda
      _buildProductListView(),                       // Produk (View Only)
      const Center(child: Text("Halaman Pelanggan")),
      const Center(child: Text("Halaman Struk")),
      const PetugasSettingsScreen(),                 // Pengaturan
    ];

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primaryPink,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: "Produk"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Pelanggan"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Struk"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Pengaturan"),
        ],
      ),
    );
  }

  // WIDGET UTAMA DAFTAR PRODUK (IDENTIK DENGAN ADMIN TAPI VIEW ONLY)
  Widget _buildProductListView() {
    // Mengambil data user aktif dari Supabase untuk profil dinamis
    final user = Supabase.instance.client.auth.currentUser;
    final String userEmail = user?.email ?? "petugas@mail.com";
    final String displayName = userEmail.split('@')[0]; // Ambil nama depan email
    final String initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : "P";

    return Column(
      children: [
        // HEADER: Profil Dinamis & Tanggal (Sesuai Screenshot)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primaryPink,
                    child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
                      const Text("Petugas", style: TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        // SEARCH BAR & FILTER BUTTON
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: "search...",
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                    filled: true,
                    fillColor: AppColors.primaryPink,
                    hintStyle: const TextStyle(color: Colors.white70),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primaryPink, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.tune, color: Colors.white),
              )
            ],
          ),
        ),

        // LIST PRODUK DENGAN STREAM (VIEW ONLY - TANPA TOMBOL CRUD)
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: ProductServices().productStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              // Logika Search
              final allProducts = snapshot.data ?? [];
              final filteredProducts = allProducts.where((p) => 
                p['namaproduk'].toString().toLowerCase().contains(_searchQuery.toLowerCase())
              ).toList();

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final p = filteredProducts[index];
                  return _buildPetugasProductCard(p);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // CARD PRODUK: Desain Kapsul Tanpa Tombol Edit & Hapus
  Widget _buildPetugasProductCard(Map<String, dynamic> p) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      height: 110,
      child: Stack(
        children: [
          // Background Kapsul
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.only(left: 70, right: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC1D6).withOpacity(0.4),
                borderRadius: BorderRadius.circular(60),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p['namaproduk'] ?? '', 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFFB01E68))),
                  Text(p['kategori'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  Text("Rp ${p['harga']}", 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFB01E68))),
                ],
              ),
            ),
          ),
          // Info Stok (Pojok Kanan Atas Kapsul)
          Positioned(
            right: 40,
            top: 25,
            child: Text("Stok : ${p['stok']}", 
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          // Gambar Produk (Circle di Kiri)
          Positioned(
            left: 5,
            child: Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              child: ClipOval(
                child: Image.network(
                  p['gambar'] ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}