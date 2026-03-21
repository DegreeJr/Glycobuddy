import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/food_scanner_screen.dart';
import 'screens/quests_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/risk_assessment_screen.dart';
import 'screens/login_screen.dart'; // IMPORT INI
import 'screens/register_screen.dart'; // IMPORT INI
import 'widgets/scaffold_with_nav_bar.dart';
import 'screens/profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login', // <--- UBAH initial location ke /login
  routes: [
    // --- TAMBAHAN ROUTE LOGIN & REGISTER ---
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    
    // ---------------------------------------

    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return ScaffoldWithNavBar(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const FoodScannerScreen(),
        ),
        GoRoute(
          path: '/quests',
          builder: (context, state) => const QuestsScreen(),
        ),
        GoRoute(path: '/chat', builder: (context, state) => const ChatScreen()),
        GoRoute(
          path: '/risk',
          builder: (context, state) => const RiskAssessmentScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);