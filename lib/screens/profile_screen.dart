import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  final List<Map<String, String>> _ageGroups = const [
    {"label": "Balita (1-3 tahun)", "value": "toddler_1_3"},
    {"label": "Anak-anak (4-8 tahun)", "value": "child_4_8"},
    {"label": "Anak-anak (9-13 tahun)", "value": "child_9_13"},
    {"label": "Remaja (14-18 tahun)", "value": "teen_14_18"},
    {"label": "Dewasa (>18 tahun)", "value": "adult"},
  ];

  @override
  Widget build(BuildContext context) {
    // Membaca data umur saat ini dari Provider
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/logo.png', height: 40, fit: BoxFit.contain),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Icon(Icons.account_circle, size: 100, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Profil Saya', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          
          const Text('Pengaturan Usia:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text('Mempengaruhi batas konsumsi gula harian dari AI.', style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          
          // Dropdown untuk mengubah usia
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: userProvider.ageGroup,
                isExpanded: true,
                items: _ageGroups.map((group) {
                  return DropdownMenuItem<String>(value: group['value'], child: Text(group['label']!));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    userProvider.setAgeGroup(value);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usia berhasil diperbarui!')));
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(height: 48),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text('Logout', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }
}