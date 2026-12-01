
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/favorite_service.dart';
import '../services/news_service.dart';

class ArticleDetailPage extends StatefulWidget {
  // Menerima data berita dari NewsPage
  final Article article;

  const ArticleDetailPage({
    super.key,
    required this.article,
  });

  @override
  State<ArticleDetailPage> createState() =>
      _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  // Service untuk mengelola berita favorit
  final FavoriteService _favoriteService = FavoriteService();

  // Service untuk mengambil berita terkait
  final NewsService _newsService = NewsService();

  // Menyimpan status Favorite
  bool _isFavorite = false;

  // Menandakan proses pemuatan Favorite
  bool _isLoadingFavorite = true;

  // Menyimpan data berita terkait
  late Future<List<Article>> _relatedFuture;

  @override
  void initState() {
    super.initState();

    // Memeriksa apakah berita sudah menjadi Favorite
    _loadFavoriteStatus();

    // Mengambil berita terkait
    _loadRelatedNews();
  }

  // Mengambil berita terkait dari NewsService
  void _loadRelatedNews() {
    _relatedFuture = _newsService.fetchRelatedArticles(
      article: widget.article,
    );
  }

  // Memuat ulang berita terkait
  void _retryRelatedNews() {
    setState(() {
      _loadRelatedNews();
    });
  }

  // Mengambil status Favorite dari penyimpanan
  Future<void> _loadFavoriteStatus() async {
    try {
      final favorites = await _favoriteService.getFavorites();

      if (!mounted) return;

      setState(() {
        _isFavorite = favorites.any(
          (article) => article.url == widget.article.url,
        );

        _isLoadingFavorite = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingFavorite = false;
      });
    }
  }

  // Menambahkan atau menghapus berita dari Favorite
  Future<void> _toggleFavorite() async {
    if (widget.article.url.isEmpty) return;

    try {
      final result = await _favoriteService.toggleFavorite(
        widget.article,
      );

      if (!mounted) return;

      setState(() {
        _isFavorite = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result
                ? 'Berita ditambahkan ke favorit'
                : 'Berita dihapus dari favorit',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui berita favorit'),
        ),
      );
    }
  }

  // Membagikan berita
  Future<void> _shareArticle() async {
    final article = widget.article;

    final shareText = '''
${article.title}

${article.description.isEmpty ? 'Deskripsi tidak tersedia.' : article.description}

Baca berita selengkapnya:
${article.url}
''';

    try {
      await SharePlus.instance.share(
        ShareParams(
          title: 'Bagikan Berita',
          text: shareText,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membagikan berita'),
        ),
      );
    }
  }

  // Membuka artikel asli melalui browser
  Future<void> _readFullArticle() async {
    final url = widget.article.url;

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link berita tidak tersedia'),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link berita tidak valid'),
        ),
      );
      return;
    }

    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka artikel'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat membuka artikel'),
        ),
      );
    }
  }

  // Mengubah tanggal menjadi format yang lebih mudah dibaca
  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) {
      return 'Tanggal tidak tersedia';
    }

    final localDate = parsedDate.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $hour:$minute';
  }

  // Menampilkan daftar berita terkait
  Widget _buildRelatedNews() {
    return FutureBuilder<List<Article>>(
      future: _relatedFuture,
      builder: (context, snapshot) {
        // Saat berita sedang dimuat
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Jika terjadi kesalahan
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text(
                'Gagal memuat berita terkait.',
                style: TextStyle(color: Colors.grey),
              ),
              TextButton.icon(
                onPressed: _retryRelatedNews,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          );
        }

        final relatedArticles = snapshot.data ?? [];

        // Jika tidak ada berita terkait
        if (relatedArticles.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Belum ada berita terkait.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        // Menampilkan daftar berita
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: relatedArticles.length,
          separatorBuilder: (context, index) {
            return const Divider(height: 20);
          },
          itemBuilder: (context, index) {
            final relatedArticle = relatedArticles[index];

            return ListTile(
              contentPadding: EdgeInsets.zero,

              // Gambar berita
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: relatedArticle.imageUrl.isNotEmpty
                    ? Image.network(
                        relatedArticle.imageUrl,
                        width: 90,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 90,
                            height: 70,
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.broken_image,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 90,
                        height: 70,
                        color: Colors.grey.shade200,
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                        ),
                      ),
              ),

              // Judul dan sumber berita
              title: Text(
                relatedArticle.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  relatedArticle.sourceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),

              trailing: const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),

              // Membuka Detail berita yang dipilih
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return ArticleDetailPage(
                        article: relatedArticle,
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _shareArticle,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Bagikan berita',
          ),

          IconButton(
            onPressed: _isLoadingFavorite
                ? null
                : _toggleFavorite,
            icon: Icon(
              _isFavorite
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: _isFavorite ? Colors.orange : null,
            ),
            tooltip: _isFavorite
                ? 'Hapus dari favorit'
                : 'Simpan ke favorit',
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar berita
            if (article.imageUrl.isNotEmpty)
              Image.network(
                article.imageUrl,
                width: double.infinity,
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 220,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(
                        Icons.broken_image,
                        size: 60,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
              )
            else
              Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported,
                    size: 60,
                    color: Colors.grey,
                  ),
                ),
              ),

            // Informasi berita
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama sumber berita
                  Text(
                    article.sourceName,
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Judul berita
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tanggal publikasi
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatDate(article.publishedAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Ringkasan berita
                  const Text(
                    'Ringkasan Berita',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    article.description.isEmpty
                        ? 'Deskripsi berita tidak tersedia.'
                        : article.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.8,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Bagian berita terkait
                  const Divider(),
                  const SizedBox(height: 16),

                  const Text(
                    'Berita Terkait',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Menampilkan berita terkait
                  _buildRelatedNews(),

                  const SizedBox(height: 28),

                  // Tombol membaca artikel asli
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _readFullArticle,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Baca Selengkapnya'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Tombol membagikan berita
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _shareArticle,
                      icon: const Icon(Icons.share),
                      label: const Text('Bagikan Berita'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
