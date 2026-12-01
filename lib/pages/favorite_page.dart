
import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/favorite_service.dart';
import 'article_detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  // Service untuk mengambil dan menghapus berita favorit
  final FavoriteService _favoriteService = FavoriteService();

  // Menyimpan data berita favorit yang sedang dimuat
  late Future<List<Article>> _favoritesFuture;

  @override
  void initState() {
    super.initState();

    // Mengambil berita favorit ketika halaman dibuka
    _favoritesFuture = _favoriteService.getFavorites();
  }

  // Memperbarui daftar berita favorit
  void _refreshFavorites() {
    setState(() {
      _favoritesFuture = _favoriteService.getFavorites();
    });
  }

  // Menghapus berita dari daftar favorit
  Future<void> _removeFavorite(Article article) async {
    // Menghapus berita menggunakan FavoriteService
    await _favoriteService.toggleFavorite(article);

    // Memastikan halaman masih aktif
    if (!mounted) return;

    // Memuat ulang daftar favorit
    _refreshFavorites();

    // Memberikan informasi kepada pengguna
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berita dihapus dari favorit'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar halaman Favorite
      appBar: AppBar(
        title: const Text('Berita Favorit'),
        centerTitle: true,
      ),

      // Mengambil data berita favorit
      body: FutureBuilder<List<Article>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {

          // Menampilkan loading ketika data sedang diambil
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Menampilkan pesan jika terjadi error
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal mengambil berita favorit'),

                  // Tombol untuk mencoba kembali
                  ElevatedButton(
                    onPressed: _refreshFavorites,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          // Mengambil daftar berita favorit
          final favorites = snapshot.data ?? [];

          // Menampilkan tampilan jika belum ada berita favorit
          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ikon ketika daftar favorit masih kosong
                    Icon(
                      Icons.bookmark_border,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),

                    // Judul halaman kosong
                    const Text(
                      'Belum Ada Berita Favorit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Petunjuk kepada pengguna
                    const Text(
                      'Simpan berita yang kamu sukai '
                      'dengan menekan ikon bookmark.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          // Menampilkan daftar berita favorit
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final article = favorites[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Menampilkan gambar berita
                    if (article.imageUrl.isNotEmpty)
                      Image.network(
                        article.imageUrl,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,

                        // Menampilkan ikon jika gambar gagal dimuat
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 120,
                            child: Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 40,
                              ),
                            ),
                          );
                        },
                      ),

                    // Menampilkan informasi berita
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Menampilkan sumber berita
                          Text(
                            article.sourceName,
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Menampilkan judul berita
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Menampilkan deskripsi berita
                          Text(
                            article.description.isEmpty
                                ? 'Deskripsi tidak tersedia.'
                                : article.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 8),

                          // Tombol membuka detail dan menghapus favorit
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [

                              // Membuka halaman detail berita
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) {
                                        return ArticleDetailPage(
                                          article: article,
                                        );
                                      },
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.article_outlined),
                                label: const Text('Baca'),
                              ),

                              // Menghapus berita dari favorit
                              IconButton(
                                onPressed: () {
                                  _removeFavorite(article);
                                },
                                icon: const Icon(
                                  Icons.bookmark_remove,
                                  color: Colors.red,
                                ),
                                tooltip: 'Hapus dari favorit',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
