// lib/models/interest.dart
enum Interest {
  business,
  technology,
  news,
  sports,
  art,
  science,
  biographies,
}

/// Человеко-читаемые названия (рус.) ↔︎ enum
class InterestHelper {
  static const Map<Interest, String> _ru = {
    Interest.business     : 'Бизнес',
    Interest.technology   : 'Технологии',
    Interest.news         : 'Новости',
    Interest.sports       : 'Спорт',
    Interest.art          : 'Искусство',
    Interest.science      : 'Наука',
    Interest.biographies  : 'Биографии',
  };

  /// enum ⇒ rus
  static String toRu(Interest i) => _ru[i]!;
  /// rus ⇒ enum
  static Interest fromRu(String ru) =>
      _ru.entries.firstWhere((e) => e.value == ru).key;

  /// enum-строка, приходящая из бэка, ⇒ enum
  static Interest fromJson(String json) =>
      Interest.values.firstWhere((e) => e.name == json.toLowerCase());
  /// enum ⇒ строка для бэка
  static String toJson(Interest i) => i.name.toUpperCase();
}