import 'package:flutter/material.dart';
import '../theme/app_theme.dart'; // Tambahan import untuk membaca warna AppTheme

class RiskAssessmentScreen extends StatelessWidget {
  const RiskAssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // INI BAGIAN YANG DIPERBAIKI (Menggunakan Logo)
        title: Image.asset(
          'assets/logo.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: const Center(child: Text('AI Risk Assessment Quiz')),
    );
  }
}