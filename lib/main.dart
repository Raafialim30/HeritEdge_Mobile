import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'forum_screen.dart';
// import 'map_screen.dart'; // Hapus atau comment ini karena tidak dipakai di navbar lagi
import 'profile_screen.dart';
import 'article_list_screen.dart'; // IMPORT FILE BARU TADI

void main() {
  runApp(const HeritEdgeApp());
}

class HeritEdgeApp extends StatelessWidget {
  const HeritEdgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HeritEdge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFDFDFD),
      ),
      home: const LoginScreen(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  
  // --- DAFTAR HALAMAN MENU ---
  final List<Widget> _screens = [
    const HomeScreen(),        // Index 0: Beranda
    const CatalogScreen(),     // Index 1: Katalog
    const ArticleListScreen(), // Index 2: ARTIKEL (DULUNYA PETA)
    const ForumScreen(),       // Index 3: Forum
    const ProfileScreen(),     // Index 4: Profil
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: Colors.white,
        elevation: 10,
        indicatorColor: Colors.brown.shade100,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined), 
            selectedIcon: Icon(Icons.home),
            label: 'Beranda'
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view), 
            label: 'Katalog'
          ),
          // --- GANTI MENU DI SINI JADI ARTIKEL ---
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined), 
            selectedIcon: Icon(Icons.newspaper),
            label: 'Artikel'
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined), 
            selectedIcon: Icon(Icons.forum),
            label: 'Forum'
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline), 
            selectedIcon: Icon(Icons.person),
            label: 'Profil'
          ),
        ],
      ),
    );
  }
}