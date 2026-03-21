import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'providers/user_provider.dart'; // IMPORT PROVIDER BARU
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
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
        // TAMBAHKAN USER PROVIDER DI SINI
        ChangeNotifierProvider<UserProvider>(
          create: (_) => UserProvider(),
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