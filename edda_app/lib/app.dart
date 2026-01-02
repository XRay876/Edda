import 'package:flutter/material.dart';
import 'package:edda_app/config/colors.dart';
import 'package:edda_app/screens/auth/signup_screen.dart';
// import 'package:edda_app/screens/home/feed_screen.dart';
// import 'package:edda_app/screens/saved/saved_articles_screen.dart';
// import 'package:edda_app/screens/profile/profile_screen.dart';
import 'package:edda_app/screens/home/home_screen.dart';
import 'package:edda_app/screens/auth/login_screen.dart';

class EddaApp extends StatelessWidget {
  const EddaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'edda',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.accentPurple,
        scaffoldBackgroundColor: AppColors.backgroundLight,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.textDark),
          bodySmall: TextStyle(color: AppColors.textDark),
        ),
        fontFamily: 'GolosText',
        // Другие настройки темы при необходимости
      ),
      initialRoute: '/signup', 
      // Считаем, что если пользователь первый раз заходит, он попадает на экран регистрации.
      // Если понадобится логика для проверки "был ли пользователь уже зарегистрирован", 
      // можно сделать условие и выбрать другой initialRoute.
      routes: {
        '/signup': (context) => const SignUpScreen(),
        '/home': (ctx) => const HomeScreen(),
        '/login': (ctx) => const LoginScreen(),
        // '/feed': (context) => const FeedScreen(),
        // '/saved': (context) => const SavedArticlesScreen(),
        // '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
