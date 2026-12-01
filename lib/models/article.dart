
class Article {
  // Menyimpan judul berita
  final String title;

  // Menyimpan deskripsi berita
  final String description;

  // Menyimpan URL gambar berita
  final String imageUrl;

  // Menyimpan nama sumber berita
  final String sourceName;

  // Menyimpan tanggal publikasi
  final String publishedAt;

  // Menyimpan link berita asli
  final String url;

  // Constructor untuk membuat objek Article
  Article({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.sourceName,
    required this.publishedAt,
    required this.url,
  });

  // Mengubah JSON dari NewsAPI menjadi objek Article
  factory Article.fromJson(Map<String, dynamic> json) {
    final source = json['source'] as Map<String, dynamic>?;

    return Article(
      title: json['title'] ?? 'Judul tidak tersedia',
      description: json['description'] ?? '',

      // Bisa membaca format NewsAPI maupun data lokal
      imageUrl: json['urlToImage'] ?? json['imageUrl'] ?? '',

      sourceName: source?['name'] ?? json['sourceName'] ?? 'Sumber tidak diketahui',
      publishedAt: json['publishedAt'] ?? '',
      url: json['url'] ?? '',
    );
  }

  // Mengubah objek Article menjadi JSON
  // JSON ini akan digunakan untuk menyimpan berita favorit
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'sourceName': sourceName,
      'publishedAt': publishedAt,
      'url': url,
    };
  }
}
