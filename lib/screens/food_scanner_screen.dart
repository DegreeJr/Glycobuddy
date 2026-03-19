import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
// 1. Ganti import ke ApiService
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class FoodScannerScreen extends StatefulWidget {
  const FoodScannerScreen({super.key});

  @override
  _FoodScannerScreenState createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  Uint8List? _image;
  File? _imageFile; // Tambahkan variabel untuk menyimpan File gambar
  Map<String, dynamic>? _analysisResult;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _image = bytes; // Untuk ditampilkan di UI
        _imageFile = File(pickedFile.path); // Untuk dikirim ke API
        _analysisResult = null; // Reset hasil sebelumnya
      });
      
      // Lakukan analisis gambar secara otomatis setelah dipilih
      _analyzeImage(_imageFile!);
    }
  }

  // 2. Ubah parameter menjadi File
  Future<void> _analyzeImage(File imageFile) async {
    setState(() {
      _isLoading = true;
    });

    // 3. Panggil ApiService dari Provider
    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      // Panggil fungsi scanFood dengan age_group default (misal: "child_4_8")
      final result = await apiService.scanFood(
        imageFile: imageFile,
        ageGroup: 'child_4_8', // Nanti bisa dibuat dinamis sesuai profil
      );
      
      setState(() {
        _analysisResult = result;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error analyzing image: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Food Scanner')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (_image != null)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(_image!),
                  ),
                ),
              const SizedBox(height: 24),
              if (_isLoading)
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryColor,
                  ),
                )
              else if (_analysisResult != null)
                _buildAnalysisResult()
              else
                _buildInitialView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialView() {
    return Column(
      children: [
        const Text(
          'Scan your food to get started!',
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Camera'),
            ),
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Gallery'),
            ),
          ],
        ),
      ],
    );
  }

  // 4. Ubah cara menampilkan data sesuai respons JSON FastAPI
  Widget _buildAnalysisResult() {
    final foodName = _analysisResult!['identified_food']?.toString() ?? 'N/A';
    final sugarContent = _analysisResult!['estimated_sugar_g']?.toString() ?? '0';
    final percentLimit = _analysisResult!['percent_of_daily_limit']?.toString() ?? '0';
    final safetyStatus = _analysisResult!['safety_status']?.toString() ?? '';
    final explanation = _analysisResult!['explanation']?.toString() ?? '';

    // Tentukan warna status berdasarkan safety_status
    final isSafe = safetyStatus.toLowerCase() == 'safe';
    final statusColor = isSafe ? Colors.green : Colors.orange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analysis Results:',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Identified Food:', style: TextStyle(fontSize: 16)),
                    Text(
                      foodName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Estimated Sugar:', style: TextStyle(fontSize: 16)),
                    Text(
                      '${sugarContent}g',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('% of Daily Limit:', style: TextStyle(fontSize: 16)),
                    Text(
                      '$percentLimit%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (safetyStatus.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(isSafe ? Icons.check_circle : Icons.warning, color: statusColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'STATUS: ${safetyStatus.toUpperCase()}',
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (explanation.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explanation:',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                explanation,
                style: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
            ],
          ),
        const SizedBox(height: 24),
        Center(
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _image = null;
                _imageFile = null;
                _analysisResult = null;
              });
            },
            child: const Text('Scan Another Food'),
          ),
        ),
      ],
    );
  }
}