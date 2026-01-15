import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../product/ui/product_list_screen.dart';
import '../../product/ui/product_form_screen.dart';
import '../../product/ui/widgets/filter_dialog.dart';
import '../../settings/ui/settings_screen.dart';
import '../../auth/ui/transaction_report_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Inisialisasi ke index 1 agar langsung membuka halaman Produk
  int _selectedIndex = 1; 
  String searchQuery = "";
  String? filterCategory;

  @override
  Widget build(BuildContext context) {
    // Daftar halaman yang ditampilkan di body
    final List<Widget> pages = [
  const Center(child: Text("Halaman Beranda")),
  ProductListScreen(searchQuery: searchQuery, filterCategory: filterCategory),
  const Center(child: Text("Halaman Pelanggan")),
  const TransactionReportScreen(), // GANTI DISINI
  const SettingsScreen(),
];

    return Scaffold(
      backgroundColor: Colors.white,
      // AppBar disembunyikan jika di halaman Pengaturan (index 4)
      appBar: _selectedIndex == 4 ? null : AppBar(
        // [PENJELASAN] automaticallyImplyLeading: false digunakan untuk 
        // MEMAKSA tombol Back Arrow hilang meski ada history navigasi.
        automaticallyImplyLeading: false, 
        elevation: 0,
        backgroundColor: Colors.white,
        toolbarHeight: 80, 
        titleSpacing: 25, 
        title: const Padding(
          padding: EdgeInsets.only(top: 30),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryPink,
                child: Icon(Icons.person, color: Colors.white),
              ),
              SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children:[
                  Text("Alena", style: TextStyle(color: AppColors.primaryPink, fontSize: 16, fontWeight: FontWeight.bold)),
                  Text("Admin", style: TextStyle(color: AppColors.primaryPink, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Header hanya muncul di Tab Produk (index 1)
          if (_selectedIndex == 1) 
            Padding(
              padding: const EdgeInsets.only(top: 15), 
              child: _buildSearchHeader(),
            ),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
      
      // [PENJELASAN] FAB menggunakan logika Ternary Operator.
      // Hanya akan muncul jika _selectedIndex == 1 (Halaman Produk).
      floatingActionButton: _selectedIndex == 1
      ? FloatingActionButton(
          backgroundColor: AppColors.primaryPink,
          onPressed: () async {
            // [PENJELASAN] await ditambahkan agar aplikasi menunggu proses 
            // di ProductForm selesai sebelum user kembali ke halaman ini.
            await Navigator.push(
             context, 
             MaterialPageRoute(builder: (context) => const ProductFormScreen())
            );
          },
          child: const Icon(Icons.add, color: Colors.white),
        ) : null, // Bernilai null berarti tombol dihilangkan di index lain.

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.primaryPink,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: "Produk"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Pelanggan"),
          BottomNavigationBarItem(icon: Icon(Icons.history_edu), label: "Struk"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Pengaturan"),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (val) => setState(() => searchQuery = val),
              style: const TextStyle(color: Colors.white), 
              decoration: InputDecoration(
                hintText: "search...",
                hintStyle: const TextStyle(color: Colors.white70), 
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: AppColors.primaryPink,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.primaryPink),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => FilterDialog(onFilterApplied: (cat) => setState(() => filterCategory = cat)),
            ),
          )
        ],
      ),
    );
  }
}