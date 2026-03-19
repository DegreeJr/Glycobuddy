import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hugging_face_service.dart';
import 'services/api_service.dart'; // 1. Tambahkan import untuk ApiService baru
import 'theme/app_theme.dart';
import 'router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Replace with your actual Hugging Face API key and URL
    const String huggingFaceApiKey = 'YOUR_HUGGING_FACE_API_KEY';
    const String huggingFaceApiUrl = 'YOUR_HUGGING_FACE_API_URL';

    // 2. Ganti Provider menjadi MultiProvider
    return MultiProvider(
      providers: [
        // Provider lama untuk Hugging Face
        Provider<HuggingFaceService>(
          create: (_) => HuggingFaceService(
            apiKey: huggingFaceApiKey,
            apiUrl: huggingFaceApiUrl,
          ),
        ),
        
        // 3. Tambahkan Provider baru untuk ApiService (FastAPI)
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