import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/logic/auth_services.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Fungsi Pop-up Logout
  void _showLogoutDialog(BuildContext context) {
    final AuthServices authServices = AuthServices();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Yakin untuk logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tidak"),
          ),
          TextButton(
            onPressed: () async {
              await authServices.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text("Iya", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // [DINAMIS] Mengambil data user yang sedang login dari Supabase
    final user = Supabase.instance.client.auth.currentUser;
    final String userEmail = user?.email ?? "Email tidak ditemukan";
    final String initial = userEmail.isNotEmpty ? userEmail[0].toUpperCase() : "?";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false, 
        centerTitle: true,
        // [UBAH] toolbarHeight ditambah agar teks bisa diturunkan tanpa terpotong
        toolbarHeight: 100, 
        title: const Padding(
          // [KUNCI 1] Mengatur jarak teks "Pengaturan" dari atas layar
          padding: EdgeInsets.only(top: 20), 
          child: Text(
            "Pengaturan",
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          // [KUNCI 2] Mengatur jarak antara Avatar dengan teks "Pengaturan" di atasnya
          padding: const EdgeInsets.only(top: 10.0), 
          child: Column(
            children: [
              // Avatar dengan inisial dinamis
              CircleAvatar(
                radius: 50,
                backgroundColor: AppColors.primaryPink,
                child: Text(
                  initial,
                  style: const TextStyle(fontSize: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 30),

              // Field dinamis berdasarkan data login
              _buildStaticField("Nama", userEmail.split('@')[0]),
              _buildStaticField("Email", userEmail),
              _buildStaticField("Password", "********", isObscure: true),
              _buildStaticField("Sebagai", "Admin"),

              const SizedBox(height: 40),

              // Tombol Logout
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPink,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () => _showLogoutDialog(context),
                    child: const Text(
                      "Logout",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40), 
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStaticField(String label, String value, {bool isObscure = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primaryPink,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          TextField(
            readOnly: true,
            controller: TextEditingController(text: value),
            obscureText: isObscure,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              suffixIcon: isObscure
                  ? const Icon(Icons.visibility_off, color: AppColors.primaryPink)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}