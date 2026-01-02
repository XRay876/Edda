// environment.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Environment {
  // Подтягиваем переменную окружения BASE_URL
  // static final String baseUrl = dotenv.env['BASE_URL'] ?? 'http://localhost:8080';

  static final String authUrl  = dotenv.env['AUTH_URL']  ?? 'http://localhost:8080';
  static final String userUrl  = dotenv.env['USER_URL']  ?? 'http://localhost:8081';
  static final String feedUrl  = dotenv.env['FEED_URL']  ?? 'http://localhost:8089';
  static final String savedUrl = dotenv.env['SAVED_URL'] ?? 'http://localhost:8082';
  // Можем добавить геттеры для других переменных:
  // static final String apiKey = dotenv.env['API_KEY'] ?? '';
}
