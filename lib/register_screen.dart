import 'package:flutter/material.dart';
import 'api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>(); 
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  // Helper untuk Validasi Nama
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName wajib diisi.';
    }
    return null;
  }
  
  // Helper untuk Validasi Email
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email wajib diisi.';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  // REVISI: Validasi Password minimal 8 karakter
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi.';
    if (value.length < 8) {
      return 'Password minimal harus 8 karakter.';
    }
    return null;
  }

  void _handleRegister() async {
    // Validasi form sebelum memproses
    if (_formKey.currentState!.validate()) {
      
      // Validasi tambahan: Nama dan Password tidak boleh sama
      if (_nameController.text.trim().toLowerCase() == _passController.text.trim().toLowerCase()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pendaftaran Gagal: Nama dan Password tidak boleh sama.'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);
      final success = await ApiService.register(
        _nameController.text, 
        _emailController.text, 
        _passController.text
      );
      setState(() => _isLoading = false);

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil Daftar! Silakan masuk.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context); 
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pendaftaran Gagal. Email mungkin sudah terdaftar.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      // Notifikasi jika validasi form (termasuk panjang password) gagal
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon perbaiki kesalahan di formulir (Password min. 8 karakter).'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Akun")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.app_registration, size: 80, color: Colors.blue),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Nama Lengkap", 
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _validateRequired(value, "Nama Lengkap"),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController, 
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Email", 
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passController, 
                    obscureText: true, 
                    decoration: const InputDecoration(
                      labelText: "Password", 
                      helperText: "Minimal 8 karakter (huruf/angka)",
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validatePassword, // Menggunakan validator 8 karakter
                  ),
                  const SizedBox(height: 24),
                  _isLoading 
                    ? const CircularProgressIndicator() 
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _handleRegister, 
                          child: const Text("Daftar", style: TextStyle(fontSize: 16)),
                        ),
                      )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}