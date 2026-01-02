import 'package:flutter/material.dart';
import 'app.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Здесь можно проинициализировать все необходимые сервисы, например, базу данных, Firebase и т.д.

  await dotenv.load(fileName: "assets/env/.env");

  runApp(const EddaApp());
}
