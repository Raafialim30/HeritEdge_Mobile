import 'package:flutter/material.dart';
import 'api_service.dart';
import 'login_screen.dart';
// IMPORT FILE BARU (Pastikan file ini dibuat nanti di Langkah 2)
import 'edit_profile_screen.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // Fungsi untuk memuat data user
  void _loadUser() async {
    final user = await ApiService.getStoredUser();
    setState(() => _user = user);
  }

  // Fungsi ini dipanggil saat kembali dari halaman Edit untuk refresh data
  void _refreshUser() {
    _loadUser();
  }

  void _handleLogout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) return const Center(child: CircularProgressIndicator());

    // URL Gambar Placeholder (bisa diganti jika nanti sudah ada fitur upload real)
    final String photoUrl = "https://ui-avatars.com/api/?name=${_user!['full_name']}&background=random&size=200";

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER CURVE ---
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 180, width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: CircleAvatar(
                      radius: 50, 
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: NetworkImage(photoUrl),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),
            
            // --- INFO USER ---
            Text(_user!['full_name'] ?? 'Pengguna', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(_user!['email'] ?? 'email', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
            const SizedBox(height: 30),

            // --- MENU LIST (SUDAH DIREVISI) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Menu Edit Profil dengan Navigasi
                  _buildProfileItem(
                    context, 
                    Icons.person_outline, 
                    "Edit Profil", 
                    () async {
                      // Navigasi ke layar Edit dan tunggu hasilnya
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen())
                      );
                      // Saat kembali, refresh data di halaman ini
                      _refreshUser();
                    }
                  ),
                  
                  // MENU PENGATURAN & BANTUAN SUDAH DIHAPUS SESUAI PERMINTAAN

                  const SizedBox(height: 20),
                  // Tombol Keluar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleLogout, icon: const Icon(Icons.logout), label: const Text("Keluar"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade50, foregroundColor: Colors.red,
                        elevation: 0, side: BorderSide(color: Colors.red.shade100),
                      ),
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

  // Widget Builder Menu yang sudah diupdate untuk menerima aksi onTap
  Widget _buildProfileItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 5, offset: const Offset(0, 2))]
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.brown.shade50, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.brown),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap, // Aksi dijalankan saat diklik
      ),
    );
  }
}