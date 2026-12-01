
import 'package:flutter/material.dart';

import '../models/article.dart';
import '../services/news_service.dart';
import '../services/favorite_service.dart';

import 'article_detail_page.dart';
import 'favorite_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  // Warna utama aplikasi
  static const Color primaryColor = Color(0xFF2563EB);

  // Service untuk mengambil berita dari API
  final NewsService _newsService = NewsService();

  // Service untuk mengelola berita favorit
  final FavoriteService _favoriteService = FavoriteService();

  // Menyimpan URL berita yang sudah menjadi favorit
  Set<String> _favoriteUrls = {};

  // Controller untuk pencarian berita
  final TextEditingController _searchController =
      TextEditingController();

  // Controller untuk filter judul berita
  final TextEditingController _localFilterController =
      TextEditingController();

  // Menyimpan kata kunci filter lokal
  String _localKeyword = '';

  // Menyimpan proses pengambilan berita
  late Future<List<Article>> _newsFuture;

  // Menyimpan fungsi untuk memuat berita kembali
  late Future<List<Article>> Function() _loadNews;

  // Daftar kategori berita
  final List<Map<String, String>> _categories = [
    {'label': 'Umum', 'value': 'general'},
    {'label': 'Bisnis', 'value': 'business'},
    {'label': 'Hiburan', 'value': 'entertainment'},
    {'label': 'Kesehatan', 'value': 'health'},
    {'label': 'Sains', 'value': 'science'},
    {'label': 'Olahraga', 'value': 'sports'},
    {'label': 'Teknologi', 'value': 'technology'},
  ];

  // Kategori yang sedang dipilih
  String _selectedCategory = 'general';

  @override
  void initState() {
    super.initState();

    // Memuat berita utama saat halaman pertama kali dibuka
    _loadNews = () => _newsService.fetchTopHeadlines();
    _newsFuture = _loadNews();

    // Mengambil daftar berita favorit
    _loadFavorites();
  }

  // Mengambil daftar berita favorit dari penyimpanan lokal
  Future<void> _loadFavorites() async {
    try {
      final favorites = await _favoriteService.getFavorites();

      if (!mounted) return;

      // Menyimpan URL setiap berita favorit ke dalam Set
      setState(() {
        _favoriteUrls = favorites
            .map((article) => article.url)
            .toSet();
      });
    } catch (e) {
      debugPrint('Gagal memuat favorit: $e');
    }
  }

  // Menambahkan atau menghapus berita dari favorit
  Future<void> _toggleFavorite(Article article) async {
    if (article.url.isEmpty) return;

    try {
      final isFavorite =
          await _favoriteService.toggleFavorite(article);

      if (!mounted) return;

      // Memperbarui status bookmark
      setState(() {
        if (isFavorite) {
          _favoriteUrls.add(article.url);
        } else {
          _favoriteUrls.remove(article.url);
        }
      });

      // Menampilkan pemberitahuan
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? 'Berita ditambahkan ke favorit'
                : 'Berita dihapus dari favorit',
          ),
          duration: const Duration(seconds: 2),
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

  // Membuka halaman Favorite
  Future<void> _openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoritePage(),
      ),
    );

    if (!mounted) return;

    // Memperbarui bookmark setelah kembali dari Favorite
    await _loadFavorites();
  }

  // Membuka halaman Detail berita
  Future<void> _openArticleDetail(Article article) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailPage(
          article: article,
        ),
      ),
    );

    if (!mounted) return;

    // Memperbarui bookmark setelah kembali dari Detail
    await _loadFavorites();
  }

  // Mencari berita melalui NewsAPI
  void _searchNews() {
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      _selectCategory(_selectedCategory);
      return;
    }

    // Menutup keyboard setelah pencarian
    FocusScope.of(context).unfocus();

    setState(() {
      _loadNews = () => _newsService.searchArticles(
            query: query,
          );

      _newsFuture = _loadNews();
    });
  }

  // Memilih kategori berita
  void _selectCategory(String category) {
    FocusScope.of(context).unfocus();

    // Menghapus teks pencarian sebelumnya
    _searchController.clear();

    setState(() {
      _selectedCategory = category;

      // Mengambil berita berdasarkan kategori
      _loadNews = () => _newsService.fetchTopHeadlines(
            category: category,
          );

      _newsFuture = _loadNews();
    });
  }

  // Memfilter berita berdasarkan judul
  List<Article> _filterByTitle(
    List<Article> articles,
    String keyword,
  ) {
    if (keyword.trim().isEmpty) {
      return articles;
    }

    // Mengambil berita yang judulnya mengandung kata kunci
    return articles.where((article) {
      return article.title.toLowerCase().contains(
            keyword.trim().toLowerCase(),
          );
    }).toList();
  }

  // Memuat ulang berita
  void _retryNews() {
    setState(() {
      _newsFuture = _loadNews();
    });
  }

  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup
    _searchController.dispose();
    _localFilterController.dispose();

    super.dispose();
  }

  // Tampilan kolom pencarian
  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _searchNews(),
      decoration: InputDecoration(
        hintText: 'Cari berita...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          onPressed: _searchNews,
          icon: const Icon(Icons.arrow_forward),
          color: primaryColor,
          tooltip: 'Cari berita',
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFFE5E7EB),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // Tampilan daftar kategori
  Widget _buildCategoryList() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          final category = _categories[index];

          final isSelected =
              _selectedCategory == category['value'];

          return ChoiceChip(
            label: Text(category['label']!),
            selected: isSelected,
            onSelected: (_) {
              _selectCategory(category['value']!);
            },
            selectedColor: primaryColor,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? primaryColor
                  : const Color(0xFFE5E7EB),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
          );
        },
      ),
    );
  }

  // Tampilan filter judul berita
  Widget _buildFilterField() {
    return TextField(
      controller: _localFilterController,
      onChanged: (value) {
        setState(() {
          _localKeyword = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Filter judul berita...',
        prefixIcon: const Icon(Icons.filter_list),
        suffixIcon: IconButton(
          onPressed: () {
            _localFilterController.clear();

            setState(() {
              _localKeyword = '';
            });
          },
          icon: const Icon(Icons.close),
          tooltip: 'Hapus filter',
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE5E7EB),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryColor,
          ),
        ),
      ),
    );
  }

  // Tampilan gambar berita
  Widget _buildArticleImage(String imageUrl) {
    // Jika URL gambar kosong, tampilkan gambar pengganti
    if (imageUrl.isEmpty) {
      return _buildImagePlaceholder();
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: 190,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Jika gambar gagal dimuat, tampilkan gambar pengganti
        return _buildImagePlaceholder();
      },
    );
  }

  // Tampilan pengganti jika gambar tidak tersedia
  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 150,
      color: const Color(0xFFE9EDF5),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 45,
          color: Colors.grey,
        ),
      ),
    );
  }

  // Membuat kartu berita
  Widget _buildNewsCard(Article article) {
    // Memeriksa apakah berita sudah menjadi favorit
    final isFavorite = _favoriteUrls.contains(article.url);

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: Color(0xFFE5E7EB),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Membuka Detail ketika kartu ditekan
        onTap: () {
          _openArticleDetail(article);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar berita
            _buildArticleImage(article.imageUrl),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sumber berita dan tombol Favorite
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          article.sourceName.isEmpty
                              ? 'Sumber tidak diketahui'
                              : article.sourceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Tombol Favorite
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: article.url.isEmpty
                            ? null
                            : () {
                                _toggleFavorite(article);
                              },
                        icon: Icon(
                          isFavorite
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: isFavorite
                              ? primaryColor
                              : Colors.grey,
                        ),
                        tooltip: isFavorite
                            ? 'Hapus dari favorit'
                            : 'Simpan ke favorit',
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Judul berita
                  Text(
                    article.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      color: Color(0xFF172033),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Deskripsi berita
                  Text(
                    article.description.isEmpty
                        ? 'Deskripsi berita tidak tersedia.'
                        : article.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Color(0xFF667085),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Petunjuk untuk membuka Detail
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Baca detail',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward,
                        size: 15,
                        color: primaryColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan ketika tidak ada berita
  Widget _buildEmptyState(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.newspaper_outlined,
          size: 65,
          color: Colors.grey,
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  // Tampilan daftar berita dari API
  Widget _buildNewsList() {
    return FutureBuilder<List<Article>>(
      future: _newsFuture,
      builder: (context, snapshot) {
        // Tampilan ketika berita sedang dimuat
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: primaryColor,
            ),
          );
        }

        // Tampilan jika terjadi kesalahan
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 55,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gagal mengambil berita',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Periksa koneksi internet kamu, lalu coba lagi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _retryNews,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        // Mengambil data berita dari hasil API
        final articles = snapshot.data ?? [];

        if (articles.isEmpty) {
          return _buildEmptyState(
            'Tidak ada berita tersedia.',
          );
        }

        // Menerapkan filter berdasarkan judul
        final filteredArticles = _filterByTitle(
          articles,
          _localKeyword,
        );

        if (filteredArticles.isEmpty) {
          return _buildEmptyState(
            'Tidak ada berita yang cocok.',
          );
        }

        // Menampilkan daftar berita
        return RefreshIndicator(
          onRefresh: () async {
            _retryNews();
            await _newsFuture;
          },
          color: primaryColor,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: filteredArticles.length,
            itemBuilder: (context, index) {
              final article = filteredArticles[index];

              return _buildNewsCard(article);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      // AppBar halaman utama
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'News App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Color(0xFF172033),
          ),
        ),

        // Tombol menuju halaman Favorite
        actions: [
          IconButton(
            onPressed: _openFavorites,
            icon: const Icon(
              Icons.bookmarks_outlined,
              color: primaryColor,
            ),
            tooltip: 'Buka Berita Favorit',
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Column(
        children: [
          // Bagian pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: _buildSearchField(),
          ),

          // Bagian kategori berita
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildCategoryList(),
          ),

          // Bagian filter judul berita
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _buildFilterField(),
          ),

          // Bagian daftar berita
          Expanded(
            child: _buildNewsList(),
          ),
        ],
      ),
    );
  }
}
