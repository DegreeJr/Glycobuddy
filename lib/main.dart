import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart'; // Hanya menggunakan ApiService custom
import 'theme/app_theme.dart';
import 'router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Menyediakan ApiService untuk seluruh bagian aplikasi
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        title: 'Glycobuddy',
        theme: AppTheme.theme,
      ),
    );
  }
}