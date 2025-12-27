import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // Untuk deteksi platform Web
import 'dart:typed_data'; // Untuk Uint8List
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

// Konstanta warna konsisten dengan HomeScreen
const Color kPrimaryColor = Color(0xFF5D4037);
const Color kSecondaryColor = Color(0xFF8B4513);
const Color kBackgroundColor = Color(0xFFFDF9F3);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  File? _imageFile; // Digunakan untuk Mobile
  Uint8List? _webImage; // Digunakan untuk pratinjau di Web
  Map<String, dynamic>? _user;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
    _loadCurrentData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _loadCurrentData() async {
    _user = await ApiService.getStoredUser();
    if (_user != null && mounted) {
      setState(() {
        _nameController.text = _user!['full_name'] ?? '';
        _phoneController.text = _user!['phone'] ?? '';
        _bioController.text = _user!['bio'] ?? '';
      });
    }
  }

  // Helper untuk resolusi URL gambar dari server
  String _resolveImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    // Menggunakan storageUrl dari ApiService agar tidak hardcoded IP
    return '${ApiService.storageUrl}$imagePath';
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          // Penanganan khusus Web: Baca sebagai bytes
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = bytes;
            _imageFile = File(pickedFile.path); // Path di web berupa blob URL
          });
        } else {
          // Penanganan Mobile
          setState(() {
            _imageFile = File(pickedFile.path);
          });
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Kirim data ke API. ApiService.updateProfile harus menangani kIsWeb
    final result = await ApiService.updateProfile(
      id: _user!['id'],
      name: _nameController.text,
      phone: _phoneController.text,
      bio: _bioController.text,
      avatarFile: _imageFile, 
    );

    if (mounted) {
      setState(() => _isLoading = false);

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profil berhasil diperbarui!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal memperbarui profil."),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: kPrimaryColor),
      labelStyle: GoogleFonts.poppins(color: Colors.grey[700]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Edit Profil", style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: kPrimaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // --- SECTION FOTO PROFIL ---
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: kPrimaryColor.withOpacity(0.2), width: 4),
                              ),
                              child: CircleAvatar(
                                radius: 65,
                                backgroundColor: kBackgroundColor,
                                backgroundImage: _webImage != null
                                    ? MemoryImage(_webImage!) // Prioritas 1: Preview Web
                                    : (_imageFile != null && !kIsWeb
                                        ? FileImage(_imageFile!) // Prioritas 2: Preview Mobile
                                        : (_user?['avatar'] != null && _user!['avatar'].toString().isNotEmpty
                                            ? NetworkImage(_resolveImageUrl(_user!['avatar'])) as ImageProvider
                                            : null)), // Prioritas 3: Foto dari Server
                                child: (_webImage == null && _imageFile == null && (_user?['avatar'] == null || _user!['avatar'].toString().isEmpty))
                                    ? const Icon(Icons.person, size: 70, color: kPrimaryColor)
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 5,
                              right: 5,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(color: kSecondaryColor, shape: BoxShape.circle),
                                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 22),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- INPUT FIELDS ---
                    TextFormField(
                      controller: _nameController,
                      style: GoogleFonts.poppins(),
                      decoration: _buildInputDecoration("Nama Lengkap", Icons.person_outline),
                      validator: (v) => v!.isEmpty ? "Nama tidak boleh kosong" : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: GoogleFonts.poppins(),
                      decoration: _buildInputDecoration("Nomor Telepon", Icons.phone_android_outlined),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 4,
                      style: GoogleFonts.poppins(),
                      decoration: _buildInputDecoration("Bio", Icons.article_outlined).copyWith(
                        alignLabelWithHint: true,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(bottom: 60),
                          child: Icon(Icons.article_outlined, color: kPrimaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- TOMBOL SIMPAN ---
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          "Simpan Perubahan",
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}