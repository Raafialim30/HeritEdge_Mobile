import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert'; // Tambahkan ini untuk pengolahan Base64
import 'api_service.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<dynamic>> _catalogsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _catalogsFuture = ApiService.getCatalogs();
    });
  }

  // ===========================================================================
  // PERBAIKAN UTAMA: Fungsi Resolve Image URL & Base64
  // ===========================================================================
  Widget _buildImageWidget(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder();
    }

    // 1. Cek apakah ini Base64 (Biasanya diawali 'data:image' atau format string panjang tanpa '/')
    // Jika string sangat panjang dan tidak mengandung slash, kemungkinan besar itu Base64 mentah
    if (imagePath.startsWith('data:image') || (!imagePath.contains('/') && imagePath.length > 100)) {
      try {
        // Jika formatnya 'data:image/png;base64,xxxxx', kita ambil setelah koma
        String base64String = imagePath.contains(',') ? imagePath.split(',')[1] : imagePath;
        return Image.memory(
          base64Decode(base64String),
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      } catch (e) {
        return _buildPlaceholder();
      }
    }

    // 2. Jika ini URL atau Path File
    String fullImageUrl = '';
    if (imagePath.startsWith('http')) {
      fullImageUrl = imagePath;
    } else {
      // Bersihkan path agar tidak terjadi double slash atau duplikasi storageUrl
      String cleanPath = imagePath.replaceAll(ApiService.storageUrl, '');
      if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
      fullImageUrl = '${ApiService.storageUrl}$cleanPath';
    }

    return Image.network(
      fullImageUrl,
      width: 80,
      height: 80,
      fit: BoxFit.cover,
      cacheWidth: 250, // Optimasi RAM: decode gambar dalam ukuran kecil
      errorBuilder: (context, error, stackTrace) {
        debugPrint("Error loading image: $fullImageUrl");
        return _buildPlaceholder();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: 80,
          height: 80,
          color: Colors.grey[100],
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.grey[200],
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F3),
      appBar: AppBar(
        title: Text(
          "Katalog Budaya",
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF5D4037),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: FutureBuilder<List<dynamic>>(
          future: _catalogsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF5D4037)));
            }
            if (snapshot.hasError) return _buildErrorUI("Gagal memuat data");

            final catalogs = snapshot.data ?? [];
            if (catalogs.isEmpty) return _buildEmptyUI();

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: catalogs.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = catalogs[index];

                // REPAINTBOUNDARY: Mengoptimalkan performa rendering list
                return RepaintBoundary(
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: InkWell(
                      onTap: () => _showDetailDialog(item),
                      borderRadius: BorderRadius.circular(15),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _buildImageWidget(item['image']),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title'] ?? 'Tanpa Judul',
                                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['description'] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // --- FUNGSI DETAIL DIALOG & UI LAINNYA ---
  void _showDetailDialog(dynamic item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: _buildImageWidget(item['image']), // Menggunakan widget yang sama
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['title'] ?? '', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text(item['description'] ?? '', style: GoogleFonts.poppins(fontSize: 14, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup"))],
      ),
    );
  }

  Widget _buildEmptyUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 70, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("Belum ada katalog tersedia"),
        ],
      ),
    );
  }

  Widget _buildErrorUI(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 70, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(message),
          ElevatedButton(onPressed: _loadData, child: const Text("Coba Lagi")),
        ],
      ),
    );
  }
}