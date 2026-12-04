class NewsArticleModel {
  final String title;
  final String description;
  final String imageUrl;
  final String source;
  final String author;
  final String url;
  final DateTime? publishedAt;

  NewsArticleModel({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.source,
    required this.author,
    required this.url,
    required this.publishedAt,
  });

  factory NewsArticleModel.fromJson(Map<String, dynamic> json) {
    return NewsArticleModel(
      title: json['title'] ?? 'No title available',
      description: json['description'] ?? 'No description available',
      imageUrl: json['urlToImage'] ?? '',
      source: json['source']?['name'] ?? 'Unknown source',
      author: json['author'] ?? 'Unknown author',
      url: json['url'] ?? '',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? ''),
    );
  }
}
