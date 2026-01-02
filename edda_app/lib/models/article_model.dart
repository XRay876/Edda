// class Article {
//   Article({
//     required this.id,
//     required this.title,
//     required this.description,
//     required this.imageUrl,
//     this.category,
//     this.summary,
//     this.text,
//     this.videoUrl,
//   });

//   final String id;
//   final String title;
//   final String description;
//   final String imageUrl;

//   final Map<String, dynamic>? category;
//   final String? summary;
//   final String? text;
//   final String? videoUrl;

//   // analytics
//   DateTime? _startedAt;
//   int timeSpent = 0;
//   bool isShared = false;
//   bool isSaved = false;
//   bool isReadMore = false;

//   // --- helpers -------------------------------------------------------------

//   void startReading() => _startedAt = DateTime.now();

//   void stopReading() {
//     if (_startedAt == null) return;
//     timeSpent += DateTime.now().difference(_startedAt!).inSeconds;
//     _startedAt = null;
//   }

//   factory Article.fromJson(Map<String, dynamic> json) {
//     return Article(
//       id: json['id'] ?? '',
//       title: json['title'] ?? '',
//       description: json['summary'] ?? '',
//       imageUrl: json['image_url'] ?? '',
//       category: json['category'],
//       summary: json['summary'],
//       text: json['text'],
//       videoUrl: json['video_url'],
//     );
//   }
// }


/// Модель статьи с «бронежилетом» — отрабатывает даже при пустом JSON.
// class Article {
//   Article({
//     required this.id,
//     required this.title,
//     required this.description,
//     required this.imageUrl,
//     this.category,
//     this.summary,
//     this.text,
//     this.videoUrl,
//   });

//   // ---------------- primary fields ----------------
//   final String id;
//   final String title;
//   final String description;
//   final String imageUrl;

//   // --------------- optional fields ----------------
//   final Map<String, dynamic>? category;
//   final String? summary;
//   final String? text;
//   final String? videoUrl;

//   // ---------------- analytics ---------------------
//   DateTime? _startedAt;
//   int  timeSpent  = 0;
//   bool isShared   = false;
//   bool isSaved    = false;
//   bool isReadMore = false;

//   // ----------------- helpers ----------------------
//   void startReading() => _startedAt = DateTime.now();

//   void stopReading() {
//     if (_startedAt == null) return;
//     timeSpent += DateTime.now().difference(_startedAt!).inSeconds;
//     _startedAt = null;
//   }

//   // ------------------ parsing ---------------------
//   /// Безопасный парсер: вернёт работающую модель даже при полном отсутствии полей.
//   factory Article.fromJson(Map<String, dynamic>? json) {
//     // json может прилететь null ― превращаем в {}
//     final map = json ?? const <String, dynamic>{};

//     String _str(dynamic v) => (v ?? '').toString();

//     return Article(
//       id         : _str(map['id']),
//       title      : _str(map['title']),
//       description: _str(map['description'] ?? map['summary']),
//       imageUrl   : _str(map['imageUrl']    ?? map['image_url']),
//       category   : map['category'] as Map<String, dynamic>?,
//       summary    : _str(map['summary']),
//       text       : _str(map['text']),
//       videoUrl   : _str(map['videoUrl'] ?? map['video_url']),
//     );
//   }

//   // -------------- convenient getters --------------
//   /// true, если у статьи реально есть картинка
//   bool get hasImage => imageUrl.trim().isNotEmpty;

//   /// Короткое описание – не длиннее 140 симв.
//   String get shortDescription =>
//       description.length <= 140 ? description : '${description.substring(0, 137)}…';
// }


class Article {
  Article({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.category,
    this.summary,
    this.text,
    this.videoUrl,
    this.articleId,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String? articleId;
  String get articleKey => articleId ?? id; 

  final Map<String, dynamic>? category;
  final String? summary;
  final String? text;
  final String? videoUrl;

  // analytics
  DateTime? _startedAt;
  int  timeSpent = 0;
  bool isShared  = false;
  bool isSaved   = false;
  bool isReadMore = false;

  // --- helpers -------------------------------------------------------------

  void startReading() => _startedAt = DateTime.now();

  void stopReading() {
    if (_startedAt == null) return;
    timeSpent += DateTime.now().difference(_startedAt!).inSeconds;
    _startedAt = null;
  }

  // Принимаем любые варианты имён полей + защищаемся от null.
  factory Article.fromJson(Map<String, dynamic> json) {
    T _get<T>(String a, String b, [T? def]) =>
        (json[a] ?? json[b] ?? def) as T;

    return Article(
      id         : _get<String>('id', 'uuid', ''),
      title      : _get<String>('title', 'name', ''),
      description: _get<String>('description', 'summary', ''),
      imageUrl   : _get<String>('imageUrl', 'image_url', ''),
      category   : json['category'] as Map<String, dynamic>?,
      summary    : json['summary'] as String?,
      text       : json['text'] as String?,
      videoUrl   : _get<String>('videoUrl', 'video_url', ''),
      articleId : json['articleId'] as String?,
    );
  }
}
