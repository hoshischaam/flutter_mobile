import 'package:flutter/material.dart';
// --- TAMBAHKAN IMPORT INI ---
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dart:developer' as developer; // <-- Import untuk logging
import 'package:dio/dio.dart'; // <-- TAMBAHKAN BARIS INI
// ---

// HAPUS IMPORT INI (SUDAH TIDAK DIPAKAI)
// import 'saldo_pln_page.dart';
import 'register_page.dart';
import 'resetpassword_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;

  // State loading diambil dari AuthProvider

  // --- Definisi Warna Konsisten ---
  static const Color primaryColor = Color.fromRGBO(35, 196, 219, 1);
  static const Color accentColor = Color.fromRGBO(0, 162, 186, 1);
  static const Color buttonTextColor = Colors.white;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// FUNGSI LOGIN (TERHUBUNG KE PROVIDER)
  void _handleLogin() async {
    final email = _emailController.text.trim(); // Trim email input
    final password = _passwordController.text;

    // Tambahkan validasi sederhana di frontend (opsional)
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan password tidak boleh kosong.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      // Panggil AuthProvider
      await Provider.of<AuthProvider>(
        context,
        listen: false,
      ).login(email, password);
      // Navigasi sukses ditangani oleh Consumer di main.dart
    } catch (e, st) {
      // --- Log error yang lebih detail ---
      developer.log(
        'Login error caught in LoginPage',
        name: 'LoginPage',
        error: e, // Gunakan parameter 'error'
        stackTrace: st,
      );
      // --- Selesai Log ---

      // Tangani error dan tampilkan pesan
      if (mounted) {
        String errorMessage = 'Periksa koneksi Anda.'; // Default message
        if (e is DioException) {
          // Handle specific Dio errors
          if (e.response?.statusCode == 401) {
            errorMessage = 'Email atau password salah.';
          } else if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.connectionError) {
            errorMessage = 'Koneksi ke server gagal. Coba lagi nanti.';
          } else {
            errorMessage =
                'Terjadi kesalahan jaringan (${e.response?.statusCode}).';
          }
        } else {
          // Handle other general errors
          errorMessage = 'Terjadi kesalahan: ${e.toString()}';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Gagal: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    // Tidak ada blok 'finally' karena loading dihandle provider
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Logo
              Image(
                image: AssetImage('assets/images/logo_pln_mobile.png'),
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 32.0),
              // 2. Judul & Subjudul
              const Text(
                'Selamat Datang',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Masuk ke akun Saldo PLN Mobile Anda',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 40.0),

              // 3. Input Email
              _buildTextField(
                controller: _emailController,
                hintText: 'Email atau Nomor HP',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress, // Keyboard email
              ),
              const SizedBox(height: 16.0),

              // 4. Input Password
              _buildTextField(
                controller: _passwordController,
                hintText: 'Password',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscureText,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: accentColor,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16.0),

              // 5. Tombol Lupa Password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ResetPasswordPage(),
                      ),
                    );
                  },
                  child: const Text(
                    'Lupa Password?',
                    style: TextStyle(color: accentColor),
                  ),
                ),
              ),
              const SizedBox(height: 24.0),

              // 6. Tombol Login (TERHUBUNG KE PROVIDER)
              SizedBox(
                height: 50,
                child: Consumer<AuthProvider>(
                  builder: (context, auth, child) {
                    return ElevatedButton(
                      onPressed: auth.isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: buttonTextColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Masuk',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32.0),

              // 7. Link Daftar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Belum punya akun? ',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Daftar di sini',
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget (Tidak berubah)
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType, // Tambahkan keyboardType
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType, // Gunakan keyboardType
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: accentColor),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color.fromARGB(255, 245, 245, 245),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.0),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.0),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15.0),
          borderSide: const BorderSide(color: primaryColor, width: 2.0),
        ),
      ),
    );
  }
}
