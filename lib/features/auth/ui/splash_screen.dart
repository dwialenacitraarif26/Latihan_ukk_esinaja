import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/background_pattern.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundPattern(
        usePrimaryBackground: true,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // MENGGUNAKAN STACK AGAR UKURAN BISA DIATUR SENDIRI-SENDIRI
              Stack(
                alignment: Alignment.center, // Agar logo tepat di tengah lingkaran
                children: [
                  // 1. LINGKARAN PUTIH (BACKGROUND LOGO)
                  Container(
                    width: 210,  // <--- ATUR UKURAN LINGKARAN DI SINI
                    height: 210, // <--- HARUS SAMA DENGAN WIDTH
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  
                  // 2. LOGO ES KRIM (DITUMPUK DI ATASNYA)
                  Positioned(
                    top: 5,
                    left: 5,
                    child:Image.asset(
                      AppAssets.logo,
                      width: 200,  // <--- ATUR UKURAN LOGO DI SINI (Buat sedikit lebih kecil dari lingkaran)
                      height: 200,
                      fit: BoxFit.contain,
                    )
                  ),
                ],
              ),
              const SizedBox(height: 30),
              // Teks esin aajaa
              const Text(
                "ESIN\nAAJAA", // tambah \n agar bisa atas bawah teksyna
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Pacifino', // Pastikan sesuai pubspec.yaml
                  fontSize: 47, // Sesuaikan agar tidak terlalu besar
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}