import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:marefa/student/models/news_article_model.dart';

class NewsApiService {
  static const String apiKey = 'ed70f5ffd7244041a4932332755d9f74';

  static Future<List<NewsArticleModel>> fetchNews(
    String category,
  ) async {
    final uri = Uri.https('newsapi.org', '/v2/top-headlines', {
      'country': 'us',
      'category': category,
      'pageSize': '30',
      'apiKey': apiKey,
    });

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        final List articles = data['articles'];

        return articles
            .map((article) => NewsArticleModel.fromJson(article))
            .toList();
      }

      throw Exception(data['message'] ?? 'Something went wrong');
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Failed to load news');
    }
  }
}
