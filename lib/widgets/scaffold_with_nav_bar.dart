import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart'; // Mengimpor tema Glycobuddy Anda

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        // 1. Mencegah efek 'shifting' yang menyembunyikan ikon
        type: BottomNavigationBarType.fixed, 
        
        // 2. Mengatur warna Navbar
        backgroundColor: Colors.white, 
        selectedItemColor: AppTheme.primaryColor, // Hijau (#40BF4D) untuk tab aktif
        unselectedItemColor: Colors.black54, // Abu-abu untuk tab tidak aktif
        
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.document_scanner_outlined), 
            activeIcon: Icon(Icons.document_scanner), 
            label: 'Scanner'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events_outlined), 
            activeIcon: Icon(Icons.emoji_events), 
            label: 'Quests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined), 
            activeIcon: Icon(Icons.chat), 
            label: 'Chat'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.health_and_safety_outlined), 
            activeIcon: Icon(Icons.health_and_safety), 
            label: 'Risk'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), 
            activeIcon: Icon(Icons.person), 
            label: 'Profile'
          ),
        ],
        currentIndex: _calculateSelectedIndex(context),
        onTap: (int index) => _onItemTapped(index, context),
      ),
    );
  }

  // Fungsi untuk menentukan tab mana yang aktif berdasarkan URL saat ini
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/quests')) return 1;
    if (location.startsWith('/chat')) return 2;
    if (location.startsWith('/risk')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0; // Default ke Scanner
  }

  // Fungsi untuk berpindah halaman
  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/quests');
        break;
      case 2:
        context.go('/chat');
        break;
      case 3:
        context.go('/risk');
        break;
      case 4: 
        context.go('/profile'); 
        break;
    }
  }
}