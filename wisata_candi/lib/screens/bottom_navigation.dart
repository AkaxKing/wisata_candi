// FILE: lib/screens/bottom_navigation.dart
import 'package:flutter/material.dart';
import 'package:wisata_candi/screens/Home_Screen.dart';
import 'package:wisata_candi/screens/search_screen.dart';
import 'package:wisata_candi/screens/favorite_screen.dart';
import 'package:wisata_candi/screens/Profile_Screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _children = const [
    HomeScreen(),
    SearchScreen(),
    FavoriteScreen(),
    ProfileScreen(),
  ];

  Widget _animatedIcon(IconData icon, int index) {
    return AnimatedScale(
      scale: _currentIndex == index ? 1.25 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _children[_currentIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: [
          NavigationDestination(
            icon: _animatedIcon(Icons.home, 0),
            label: 'Home',
          ),
          NavigationDestination(
            icon: _animatedIcon(Icons.search, 1),
            label: 'Search',
          ),
          NavigationDestination(
            icon: _animatedIcon(Icons.favorite, 2),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: _animatedIcon(Icons.person, 3),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}