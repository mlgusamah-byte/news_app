// TODO Implement this library.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

class FavoriteService {

  // Nama penyimpanan daftar berita favorit
  static const String _favoriteKey = 'favorite_articles';

  // Mengambil semua berita favorit yang tersimpan
  Future<List<Article>> getFavorites() async {

    // Mengakses penyimpanan lokal
    final prefs = await SharedPreferences.getInstance();

    // Mengambil data favorit dalam bentuk daftar String
    final favoriteData = prefs.getStringList(_favoriteKey) ?? [];

    // Mengubah setiap JSON menjadi objek Article
    return favoriteData.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;

      return Article.fromJson(json);
    }).toList();
  }

  // Memeriksa apakah berita sudah menjadi favorit
  Future<bool> isFavorite(String articleUrl) async {

    // Mengambil daftar berita favorit
    final favorites = await getFavorites();

    // Memeriksa apakah URL berita sudah tersimpan
    return favorites.any((article) => article.url == articleUrl);
  }

  // Menambahkan atau menghapus berita dari favorit
  Future<bool> toggleFavorite(Article article) async {

    // Mengakses penyimpanan lokal
    final prefs = await SharedPreferences.getInstance();

    // Mengambil data favorit yang sudah tersimpan
    final favoriteData = prefs.getStringList(_favoriteKey) ?? [];

    // Mencari berita berdasarkan URL
    final index = favoriteData.indexWhere((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;

      return json['url'] == article.url;
    });

    // Jika berita sudah ada, hapus dari favorit
    if (index != -1) {
      favoriteData.removeAt(index);

      await prefs.setStringList(_favoriteKey, favoriteData);

      // False berarti berita sudah dihapus
      return false;
    }

    // Jika belum ada, ubah berita menjadi JSON
    final articleJson = jsonEncode(article.toJson());

    // Menambahkan berita ke daftar favorit
    favoriteData.add(articleJson);

    // Menyimpan daftar favorit ke perangkat
    await prefs.setStringList(_favoriteKey, favoriteData);

    // True berarti berita berhasil ditambahkan
    return true;
  }
}
