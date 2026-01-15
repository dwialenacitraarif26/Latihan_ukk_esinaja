import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class BackgroundPattern extends StatelessWidget {
  final Widget child;
  final bool usePrimaryBackground; // Untuk menentukan apakah pakai background pink atau transparan

  const BackgroundPattern({
    super.key, 
    required this.child, 
    this.usePrimaryBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Jika di Splash (true), tampilkan background pink. 
        // Jika di Login (false), biarkan transparan karena sudah dibungkus Container Pink di LoginScreen.
        if (usePrimaryBackground)
          Container(color: AppColors.primaryPink),
          
        // Lingkaran dekoratif (Posisi disesuaikan dengan gambar)
        Positioned(top: 50, left: -20, child: _circle(100)),
        Positioned(top: 180, right: -30, child: _circle(120)),
        Positioned(bottom: 120, left: -40, child: _circle(130)),
        Positioned(bottom: -30, right: 40, child: _circle(90)),
        Positioned(bottom: 250, right: 50, child: _circle(60)), // Lingkaran kecil tambahan
        
        child,
      ],
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15), // Efek putih transparan halus
        shape: BoxShape.circle,
      ),
    );
  }
}