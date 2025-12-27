import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';
import 'quiz_screen.dart';
import 'article_screen.dart';
import 'map_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'catalog_screen.dart';
import 'forum_screen.dart';

// --- KONSTANTA & STYLES ---
const Color kPrimaryColor = Color(0xFF5D4037);
const Color kSecondaryColor = Color(0xFF8B4513);
const Color kBackgroundColor = Color(0xFFFDF9F3);
const Color kCreamColor = Color(0xFFFFF0E0);
const Color kOffWhiteColor = Color(0xFFfaf9f6);
const Color kDarkTextColor = Color(0xFF2c2c2c);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final user = await ApiService.getStoredUser();
    if (mounted) {
      setState(() {
        _userData = user;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ApiService.logout();
      if (mounted) {
        setState(() => _userData = null);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil keluar.'),
            behavior: SnackBarBehavior.floating,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  String _resolveImageUrl(String? image) {
    if (image == null || image.isEmpty) {
      return 'https://via.placeholder.com/300x200?text=No+Image';
    }
    if (image.startsWith('http')) return image;
    
    // Menggunakan storageUrl yang sudah kita definisikan di ApiService
    return '${ApiService.storageUrl}$image';
  }

  Widget _buildAppBarActions() {
    if (_userData == null) {
      return Row(
        children: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            child: Text(
              'Masuk',
              style: GoogleFonts.poppins(
                color: kPrimaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Daftar',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "Halo, ${_userData?['full_name'] ?? 'User'}",
              style: GoogleFonts.poppins(
                color: kPrimaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
          tooltip: 'Keluar',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  centerTitle: false,
                  expandedHeight: 80.0,
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.white,
                  elevation: 0.5,
                  title: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 32,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.museum, color: kPrimaryColor),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'HeritEdge',
                        style: GoogleFonts.playfairDisplay(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ],
                  ),
                  actions: [_buildAppBarActions()],
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    const HeroSection(),
                    FeaturesSection(
                      onKuisTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const QuizScreen()),
                      ),
                      onPetaTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      ),
                      onKatalogTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CatalogScreen()),
                      ),
                      onForumTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ForumScreen()),
                      ),
                    ),
                    LatestArticlesSection(resolveImageUrl: _resolveImageUrl),
                    const FooterSection(),
                  ]),
                ),
              ],
            ),
    );
  }
}

// --- WIDGET 1: HERO SECTION ---
class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;

    return Container(
      width: double.infinity,
      color: kBackgroundColor,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 80 : 24,
        vertical: isDesktop ? 100 : 60,
      ),
      child: Flex(
        direction: isDesktop ? Axis.horizontal : Axis.vertical,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            flex: isDesktop ? 1 : 0,
            child: Column(
              crossAxisAlignment:
                  isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Text(
                  'Menjembatani\nWarisan & Kemajuan',
                  textAlign: isDesktop ? TextAlign.left : TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: isDesktop ? 56 : 36,
                    height: 1.1,
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Platform untuk menjelajahi, belajar, dan berbagi\ntentang kekayaan budaya Indonesia',
                  textAlign: isDesktop ? TextAlign.left : TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          if (!isDesktop) const SizedBox(height: 60),
          Flexible(
            flex: isDesktop ? 1 : 0,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: isDesktop ? 450 : 300,
                    height: isDesktop ? 450 : 300,
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Image.asset(
                    'assets/images/penari.png',
                    width: isDesktop ? 500 : 320,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.person_outline,
                      size: 120,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET 2: FEATURES SECTION ---
class FeaturesSection extends StatelessWidget {
  final VoidCallback onKuisTap;
  final VoidCallback onPetaTap;
  final VoidCallback onKatalogTap;
  final VoidCallback onForumTap;

  const FeaturesSection({
    super.key,
    required this.onKuisTap,
    required this.onPetaTap,
    required this.onKatalogTap,
    required this.onForumTap,
  });

  @override
  Widget build(BuildContext context) {
    final features = [
      {'icon': Icons.book_outlined, 'title': 'Katalog', 'onTap': onKatalogTap},
      {'icon': Icons.map_outlined, 'title': 'Peta', 'onTap': onPetaTap},
      {'icon': Icons.quiz_outlined, 'title': 'Kuis', 'onTap': onKuisTap},
      {'icon': Icons.chat_bubble_outline, 'title': 'Forum', 'onTap': onForumTap},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            'Fitur Utama',
            style: GoogleFonts.merriweather(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: kDarkTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: kSecondaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 60),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: features
                .map((f) => _FeatureCard(
                      icon: f['icon'] as IconData,
                      title: f['title'] as String,
                      onTap: f['onTap'] as VoidCallback,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: kOffWhiteColor),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundColor: kCreamColor,
                child: Icon(icon, size: 30, color: kPrimaryColor),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kDarkTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET 3: LATEST ARTICLES ---
class LatestArticlesSection extends StatelessWidget {
  final String Function(String?) resolveImageUrl;
  const LatestArticlesSection({super.key, required this.resolveImageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
      color: kOffWhiteColor,
      child: Column(
        children: [
          Text(
            'Artikel Terbaru',
            style: GoogleFonts.merriweather(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: kDarkTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Temukan wawasan baru tentang kekayaan budaya nusantara.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 50),
          FutureBuilder<List<dynamic>>(
            future: ApiService.getArticles(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: kPrimaryColor));
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return Text("Belum ada artikel.",
                    style: GoogleFonts.poppins(color: Colors.grey));
              }

              return Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: snapshot.data!.take(3).map((article) {
                  final String fullImageUrl = resolveImageUrl(article['image']);
                  return _ArticleCard(
                    title: article['title'] ?? 'Tanpa Judul',
                    excerpt: article['excerpt'] ?? '...',
                    date: article['created_at'] ?? '', // Sesuaikan field DB Anda
                    imageUrl: fullImageUrl,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailScreen(
                          article: article,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 50),
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ArticleListScreen()),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              side: const BorderSide(color: kDarkTextColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Lihat Semua Artikel',
              style: GoogleFonts.poppins(
                color: kDarkTextColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final String title, excerpt, date, imageUrl;
  final VoidCallback onTap;

  const _ArticleCard({
    required this.title,
    required this.excerpt,
    required this.date,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kDarkTextColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      excerpt,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Baca Selengkapnya',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET 4: FOOTER ---
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kPrimaryColor,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      child: Column(
        children: [
          Text(
            'HeritEdge',
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Melestarikan budaya melalui teknologi.',
            style: GoogleFonts.poppins(color: Colors.white70),
          ),
          const SizedBox(height: 30),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),
          Text(
            '© ${DateTime.now().year} HeritEdge. All rights reserved.',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}