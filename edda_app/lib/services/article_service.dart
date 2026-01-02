import 'package:dio/dio.dart';
import 'package:edda_app/api/article_api.dart';
import 'package:edda_app/models/article_model.dart';

class ArticleService {
  final _api = ArticleApi();

  // -------- saved articles ----------
  Future<List<Article>> saved() async =>
      (await _api.saved()).map((json) => Article.fromJson(json)).toList();
  Future<void> save(Article a)   => _api.save(a);
  Future<void> remove(String articleId) => _api.remove(articleId);

  // -------- feed generation ----------
  Future<List<Article>> generateFeed({
    int?  limit,
    List<Article>? context,
    CancelToken?  token,
  }) =>
      _api.generateFeed(limit: limit, context: context, token: token);

  void dispose() => _api.dispose();
}
