import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  // Default pilihan umur
  String _selectedAgeGroup = 'child_4_8';

  // Daftar umur sesuai API Anda
  final List<Map<String, String>> _ageGroups = [
    {"label": "Balita (1-3 tahun)", "value": "toddler_1_3"},
    {"label": "Anak-anak (4-8 tahun)", "value": "child_4_8"},
    {"label": "Anak-anak (9-13 tahun)", "value": "child_9_13"},
    {"label": "Remaja (14-18 tahun)", "value": "teen_14_18"},
    {"label": "Dewasa (>18 tahun)", "value": "adult"},
  ];

  bool _isLoading = false;

  Future<void> _register() async {
    setState(() => _isLoading = true);
    
    // NANTI KITA ISI LOGIC FIREBASE DI SINI
    // Untuk saat ini, pura-puranya sukses dan pindah ke halaman login
    await Future.delayed(const Duration(seconds: 1)); 
    
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registrasi Berhasil! Silakan Login.')),
    );
    Provider.of<UserProvider>(context, listen: false).setAgeGroup(_selectedAgeGroup);
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Image.asset('assets/logo.png', height: 40, fit: BoxFit.contain),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Buat Akun Glycobuddy',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            
            // DROPDOWN PILIHAN UMUR
            const Text('Pilih Rentang Usia:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedAgeGroup,
                  isExpanded: true,
                  items: _ageGroups.map((group) {
                    return DropdownMenuItem<String>(
                      value: group['value'],
                      child: Text(group['label']!),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedAgeGroup = value!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _register,
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white) 
                : const Text('Daftar'),
            ),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Sudah punya akun? Login di sini'),
            ),
          ],
        ),
      ),
    );
  }
}