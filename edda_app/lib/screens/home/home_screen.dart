import 'package:flutter/material.dart';
import 'package:edda_app/screens/saved/saved_articles_screen.dart';
import 'package:edda_app/screens/home/feed_screen.dart';
import 'package:edda_app/screens/profile/profile_screen.dart';
import 'package:edda_app/screens/home/animated_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1; // 0 => Сохраненные, 1 => Главная, 2 => Профиль

  final List<Widget> _screens = [
    const SavedArticlesScreen(),  // вкладка 0
    const FeedScreen(),           // вкладка 1
    const ProfileScreen(),        // вкладка 2
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Здесь НЕ делаем AppBar, т.к. каждый экран может иметь свой
      body: Stack(
        children: [
          // Если нужно, сделайте общий фон здесь
          // const CustomGradientBackground(),

          // IndexedStack – чтобы сохранялось состояние экранов
          IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),

          // Анимированный bottom nav
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBottomNav(
              currentIndex: _selectedIndex,
              onItemSelected: (index) {
                setState(() => _selectedIndex = index);
              },
            ),
          ),
        ],
      ),
    );
  }
}
