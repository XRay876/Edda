import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:edda_app/environment.dart';
import 'package:edda_app/models/article_model.dart';
import 'package:edda_app/api/api_client.dart';
import 'package:edda_app/services/auth_service.dart';

class ArticleApi {
  ArticleApi()
      : _feedDio = Dio(BaseOptions(
          baseUrl: '${Environment.feedUrl}/api/v1',   
          headers: {'Content-Type': 'application/json'},
        ));


  // ------------- saved articles (Spring user-service @8081) ---------------
  final _savedClient = ApiClient.saved;

  Future<List<dynamic>> saved() async {
    final raw = jsonDecode((await _savedClient.get('/saved')).body);
    return (raw['items'] as List);             
  }

  // Future<void> save(String id, String t, String img) async =>
  //     _savedClient.post('/saved', {
  //       'articleId': id,
  //       'title'    : t,
  //       'imageUrl' : img,
  //     });
  Future<void> save(Article a) => _savedClient.post('/saved', {
      'articleId': a.articleKey,
      'title'    : a.title,
      'imageUrl' : a.imageUrl,
});

  Future<void> remove(String id) async =>
      _savedClient.delete('/saved/$id');

  // ------------- feed generation (feed micro-service @8089) ---------------
  final Dio _feedDio;
  final _auth = AuthService();

  // Future<List<Article>> generateFeed({
  //   required int  limit,
  //   List<Article>? context,
  //   CancelToken?  token,
  // }) async {
  //   final jwt = await _auth.token();
  //   if (jwt == null) throw Exception('No JWT');

  //   final res = await _feedDio.post<List<dynamic>>(
  //     '/generate-feed',
  //     queryParameters: {'limit': limit},
  //     data: (context ?? [])
  //         .map((a) => {
  //               'id'        : a.id,
  //               'time_spent': a.timeSpent,
  //               'is_saved'  : a.isSaved,
  //               'is_shared' : a.isShared,
  //               'is_more'   : a.isReadMore,
  //             })
  //         .toList(),
  //     options: Options(headers: {'Authorization': 'Bearer $jwt'}),
  //     cancelToken: token,
  //   );

  //   return res.data!
  //       .cast<Map<String, dynamic>>()
  //       .map(Article.fromJson)
  //       .toList();
  // }

  // Future<List<Article>> generateFeed({
  //   int?              limit,          
  //   List<Article>?    context,
  //   CancelToken?      token,
  // }) async {
  //   final jwt = await _auth.token();
  //   if (jwt == null) throw Exception('No JWT');

  //   // final res = await _feedDio.post<List<dynamic>>(
  //   //   '/generate-feed',
  //   //   // передаём параметры только если заданы
  //   //   queryParameters: limit == null ? null : {'limit': limit},
  //   //   data: (context ?? []).map((a) => {
  //   //     'id'        : a.id,
  //   //     'time_spent': a.timeSpent,
  //   //     'is_saved'  : a.isSaved,
  //   //     'is_shared' : a.isShared,
  //   //     'is_more'   : a.isReadMore,
  //   //   }).toList(),
  //   //   options: Options(headers: {'Authorization': 'Bearer $jwt'}),
  //   //   cancelToken: token,
  //   // );

  //   final res = await _feedDio.get<List<dynamic>>(
  //     '/generate-feed',
  //     // передаём параметры только если заданы
  //     queryParameters: limit == null ? null : {'limit': limit},
  //     options: Options(headers: {'Authorization': 'Bearer $jwt'}),
  //     cancelToken: token,
  //   );

  //   return res.data!
  //           .cast<Map<String, dynamic>>()
  //           .map(Article.fromJson)
  //           .toList();
  // }

  // -------- feed generation --------------------------------------------------
Future<List<Article>> generateFeed({
    int?           limit,
    List<Article>? context,
    CancelToken?   token,
  }) async {
    final jwt = await _auth.token();
    if (jwt == null) throw Exception('No JWT');

    final res = await _feedDio.get<dynamic>(
      '/generate-feed',
      queryParameters:
          limit == null ? null : <String, dynamic>{'limit': limit},
      options: Options(
        headers: {'Authorization': 'Bearer $jwt'},
        responseType: ResponseType.json,
      ),
      cancelToken: token,
    );

    dynamic raw = res.data;

    // 1) Пришёл сразу массив
    if (raw is List) {
      return raw.cast<Map<String, dynamic>>().map(Article.fromJson).toList();
    }

    // 2) Пришёл объект-обёртка
    if (raw is Map<String, dynamic>) {
      // 2-a) Внутри есть один из стандартных ключей-контейнеров
      const candidates = ['data', 'items', 'feed', 'results', 'articles'];
      for (final key in candidates) {
        if (raw[key] is List) {
          return (raw[key] as List)
              .cast<Map<String, dynamic>>()
              .map(Article.fromJson)
              .toList();
        }
      }

      // 2-b) Значения самого словаря – статьи, ключи – id
      final values = raw.values;
      final allMaps = values.whereType<Map<String, dynamic>>().toList();
      if (allMaps.isNotEmpty && allMaps.length == values.length) {
        return allMaps.map(Article.fromJson).toList();
      }
    }

    // 3) Иначе – формат неизвестен
    throw StateError(
      'Неподдерживаемый формат ответа: ожидался массив или объект-контейнер, '
      'но получено ${raw.runtimeType}',
    );
  }


  void dispose() => _feedDio.close(force: true);
}
