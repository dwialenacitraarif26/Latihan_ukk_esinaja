import 'package:flutter/material.dart';
import 'package:latihan_ukk/features/auth/ui/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_colors.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/auth/ui/dashboard_screen.dart';
import 'features/petugas/ui/petugas_screen.dart';

void main() async {
  // 1. Pastikan widget binding sudah terinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi Supabase dengan URL dan Anon Key milikmu
  await Supabase.initialize(
    url: 'https://xavgeymphqjftciobokg.supabase.co',
    anonKey: 'sb_publishable_V0tLErb6fJGDHCzyWkUQgA_Ru0xJiZo',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Esin Aajaa',
      
      // Mengatur tema warna global sesuai desain (Pink)
      theme: ThemeData(
        primaryColor: AppColors.primaryPink,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryPink),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black, 
            fontSize: 18, 
            fontWeight: FontWeight.bold
          ),
        ),
      ),

      // Halaman awal aplikasi
      initialRoute: '/', 

      // Daftar rute navigasi
      routes: {
  '/': (context) => const SplashScreen(),
  '/login': (context) => const LoginScreen(),
  '/dashboard': (context) => const DashboardScreen(),
  '/petugas_dashboard': (context) => const PetugasMainScreen(), 
},
    );
  }
}