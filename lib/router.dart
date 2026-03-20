import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/food_scanner_screen.dart';
import 'screens/quests_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/risk_assessment_screen.dart';
import 'widgets/scaffold_with_nav_bar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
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
      ],
    ),
  ],
);
