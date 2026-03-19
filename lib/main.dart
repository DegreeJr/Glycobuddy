import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hugging_face_service.dart';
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

    return Provider<HuggingFaceService>(
      create: (_) => HuggingFaceService(
        apiKey: huggingFaceApiKey,
        apiUrl: huggingFaceApiUrl,
      ),
      child: MaterialApp.router(
        routerConfig: router,
        title: 'Glycobuddy',
        theme: AppTheme.theme,
      ),
    );
  }
}
