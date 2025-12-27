import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';

// --- HALAMAN DAFTAR ARTIKEL ---
class ArticleListScreen extends StatelessWidget {
  const ArticleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Artikel & Berita", style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF5D4037),
        elevation: 0.5,
      ),
      backgroundColor: Colors.white,
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getArticles(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5D4037)));
          }
          
          final articles = snapshot.data ?? [];
          
          if (articles.isEmpty) {
            return const Center(child: Text("Belum ada artikel."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            separatorBuilder: (ctx, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final article = articles[index];
              
              // Menggunakan logika resolve URL yang konsisten dengan API Service
              String imageUrl = article['image'] ?? '';
              if (!imageUrl.startsWith('http') && imageUrl.isNotEmpty) {
                final String baseUrlRoot = ApiService.baseUrl.replaceAll('/api', '');
                imageUrl = '$baseUrlRoot/static/$imageUrl';
              }

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: article))
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.shade200, blurRadius: 6, offset: const Offset(0, 3))
                    ],
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            height: 180, 
                            color: Colors.grey.shade200, 
                            child: const Icon(Icons.broken_image, color: Colors.grey)
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article['title'] ?? 'Tanpa Judul',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF5D4037)),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              article['excerpt'] ?? (article['content'] ?? ''),
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- [BARU] HALAMAN DETAIL ARTIKEL ---
class ArticleDetailScreen extends StatelessWidget {
  final Map<String, dynamic> article;
  const ArticleDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    String imageUrl = article['image'] ?? '';
    if (!imageUrl.startsWith('http') && imageUrl.isNotEmpty) {
      final String baseUrlRoot = ApiService.baseUrl.replaceAll('/api', '');
      imageUrl = '$baseUrlRoot/static/$imageUrl';
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: const Color(0xFF5D4037)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              imageUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 250, color: Colors.grey[200], child: const Icon(Icons.image)),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article['title'] ?? '',
                    style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF5D4037)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article['date'] ?? '',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                  ),
                  const Divider(height: 30),
                  Text(
                    article['content'] ?? '',
                    style: GoogleFonts.poppins(fontSize: 15, height: 1.8, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}