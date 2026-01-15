import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../logic/auth_services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/background_pattern.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;

  final AuthServices _authServices = AuthServices();

Future<void> _signIn() async {
  setState(() {
    _emailError = null;
    _passwordError = null;
  });

  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  // Validasi kosong
  if (email.isEmpty || password.isEmpty) {
    setState(() {
      if (email.isEmpty) _emailError = "E-mail wajib diisi";
      if (password.isEmpty) _passwordError = "Password wajib diisi";
    });
    return;
  }

  try {
    await _authServices.signIn(email, password);

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final userData = await Supabase.instance.client
        .from('user')
        .select('role')
        .eq('id', user.id)
        .single();

    if (!mounted) return;

    if (userData['role'] == 'admin') {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/petugas_dashboard');
    }

  } on AuthException catch (e) {
    if (!mounted) return;

    if (e.message.contains('Invalid login credentials')) {
      setState(() {
        _passwordError = "Password salah";
        _emailError = null;
      });
    } else {
      setState(() {
        _passwordError = "Gagal login";
      });
    }
  } catch (e) {
    if (!mounted) return;
    setState(() {
      _passwordError = "Password salah";
      _emailError = null;
    });
  }
}


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ================= HEADER =================
          Container(
            height: MediaQuery.of(context).size.height * 0.27,
            width: double.infinity,
            color: Colors.white,
            child: Stack(
              children: [
                Positioned(
                  top: 60,
                  left: 30,
                  child: Image.asset(AppAssets.logo, height: 150),
                ),
                const Positioned(
                  top: 80,
                  right: 50,
                  child: Text(
                    "ESIN\nAAJAA",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Pacifino',
                      fontSize: 45,
                      height: 1.2,
                      color: AppColors.primaryPink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ================= FORM =================
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primaryPink,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(45),
                  topRight: Radius.circular(45),
                ),
              ),
              child: BackgroundPattern(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
                  child: Column(
                    children: [
                      _buildTextField(
                        hint: "E-mail",
                        icon: Icons.email_outlined,
                        controller: _emailController,
                        errorText: _emailError,
                        onChanged: (_) =>
                            setState(() => _emailError = null),
                      ),
                      const SizedBox(height: 25),
                      _buildTextField(
                        hint: "Password",
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _passwordController,
                        errorText: _passwordError,
                        onChanged: (_) =>
                            setState(() => _passwordError = null),
                      ),
                      const SizedBox(height: 50),
                      SizedBox(
                        width: 300,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.lightPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onPressed: _signIn,
                          child: const Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 25,
                              color: Color.fromARGB(219, 130, 1, 81),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TEXTFIELD =================
  Widget _buildTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    String? errorText,
    bool isPassword = false,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      obscureText: isPassword ? _obscurePassword : false,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primaryPink),
        errorText: errorText,
        errorStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
                onPressed: () => setState(
                    () => _obscurePassword = !_obscurePassword),
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }
}
