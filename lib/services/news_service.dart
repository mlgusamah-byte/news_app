
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/article.dart';

class NewsService {
// Mengambil API Key dari file env.json
static const String _apiKey = String.fromEnvironment(
  'NEWS_API_KEY',
);

  // Mengambil berita utama berdasarkan kategori
  Future<List<Article>> fetchTopHeadlines({
    String category = 'general',
  }) async {
    final uri = Uri.https(
      'newsapi.org',
      '/v2/top-headlines',
      {
        'country': 'us',
        'category': category,
        'pageSize': '20',
      },
    );

    return _getArticles(uri);
  }

  // Mencari berita berdasarkan kata kunci
  Future<List<Article>> searchArticles({
    required String query,
  }) async {
    final uri = Uri.https(
      'newsapi.org',
      '/v2/everything',
      {
        'q': query,
        'pageSize': '20',
        'sortBy': 'publishedAt',
      },
    );

    return _getArticles(uri);
  }

  // Mengambil berita yang berkaitan dengan berita saat ini
  Future<List<Article>> fetchRelatedArticles({
    required Article article,
  }) async {
    // Daftar kata yang tidak terlalu penting untuk pencarian
    const stopWords = {
      'the',
      'and',
      'for',
      'with',
      'from',
      'that',
      'this',
      'after',
      'before',
      'about',
      'into',
      'over',
      'under',
      'yang',
      'dan',
      'dari',
      'untuk',
      'dengan',
    };

    // Mengambil kata penting dari judul berita
    final keywords = article.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .split(RegExp(r'\s+'))
        .where((word) {
          return word.length > 3 && !stopWords.contains(word);
        })
        .take(3)
        .toList();

    // Memeriksa apakah kata kunci tersedia
    if (keywords.isEmpty) {
      return [];
    }

    // Menggabungkan kata kunci untuk pencarian
    final query = keywords.join(' OR ');

    // Membuat URL pencarian berita terkait
    final uri = Uri.https(
      'newsapi.org',
      '/v2/everything',
      {
        'q': query,
        'pageSize': '10',
        'sortBy': 'relevancy',
      },
    );

    // Mengambil hasil pencarian dari API
    final articles = await _getArticles(uri);

    // Menghilangkan berita yang sedang dibuka
    final relatedArticles = articles.where((item) {
      return item.url != article.url &&
          item.url.isNotEmpty;
    }).take(5).toList();

    return relatedArticles;
  }

  // Mengambil dan mengubah data JSON menjadi Article
  Future<List<Article>> _getArticles(Uri uri) async {
    final response = await http.get(
      uri,
      headers: {
        'X-Api-Key': _apiKey,
      },
    );

    final data = jsonDecode(response.body)
        as Map<String, dynamic>;

    // Memeriksa apakah permintaan berhasil
    if (response.statusCode != 200 ||
        data['status'] != 'ok') {
      throw Exception(
        data['message'] ?? 'Gagal mengambil berita',
      );
    }

    // Mengambil daftar berita dari JSON
    final articlesJson =
        data['articles'] as List<dynamic>;

    // Mengubah JSON menjadi daftar Article
    return articlesJson
        .map((json) => Article.fromJson(
              json as Map<String, dynamic>,
            ))
        .toList();
  }
}
