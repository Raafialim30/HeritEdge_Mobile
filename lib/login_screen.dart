import 'package:flutter/material.dart';
import 'api_service.dart';
import 'main.dart'; // Pastikan MainNavigation ada di file main.dart
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  // --- LOGIKA LOGIN ---
  void _handleLogin() async {
    setState(() => _isLoading = true);
    final userMap = await ApiService.login(_emailController.text, _passController.text);
    setState(() => _isLoading = false);

    if (userMap != null) {
      if (!mounted) return;

      // --- NOTIFIKASI BERHASIL LOGIN ---
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil Login'),
          backgroundColor: Colors.green, // Warna hijau untuk sukses
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );

      // Berpindah ke MainNavigation jika login sukses
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const MainNavigation())
      );
    } else {
      if (!mounted) return;

      // --- NOTIFIKASI GAGAL LOGIN ---
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Login Gagal, periksa email/password'),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo atau Icon Aplikasi
              const Icon(Icons.account_balance, size: 80, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                "HeritEdge",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Masuk untuk menjelajahi warisan budaya",
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),

              // Form Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                        border: UnderlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock_outline),
                        border: UnderlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    _isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _handleLogin,
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text("Masuk", style: TextStyle(fontSize: 16)),
                            ),
                          ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Navigasi ke Halaman Daftar
              TextButton(
                onPressed: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const RegisterScreen())
                ),
                child: RichText(
                  text: TextSpan(
                    text: "Belum punya akun? ",
                    style: TextStyle(color: Colors.grey.shade600, fontFamily: 'Poppins'),
                    children: [
                      TextSpan(
                        text: "Daftar Sekarang",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}