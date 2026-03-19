import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
// 1. Tambahkan import ini untuk mengatur tipe file
import 'package:http_parser/http_parser.dart'; 

class ApiService {
  static const String _baseUrl = 'http://76.13.20.98:7860/api';

  /// 1) Fungsi untuk Scan Makanan (/api/scan)
  Future<Map<String, dynamic>> scanFood({
    required Uint8List imageBytes,
    required String fileName,
    required String ageGroup,
  }) async {
    final url = Uri.parse('$_baseUrl/scan');

    try {
      var request = http.MultipartRequest('POST', url);
      request.fields['age_group'] = ageGroup;

      // 2. Deteksi ekstensi file untuk memberikan label yang tepat ke server
      String ext = fileName.split('.').last.toLowerCase();
      String mimeType = 'jpeg'; // Default ke jpeg jika tidak diketahui
      if (ext == 'png') mimeType = 'png';
      if (ext == 'webp') mimeType = 'webp';
      if (ext == 'jpg') mimeType = 'jpeg';

      // 3. Masukkan gambar beserta Content-Type (MIME type)
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName.isNotEmpty ? fileName : 'food_image.jpg',
          contentType: MediaType('image', mimeType), // Ini kunci perbaikannya!
        ),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Gagal melakukan scan (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat menghubungi server: $e');
    }
  }

  /// 2) Fungsi untuk Chatbot (/api/chat)
  Future<Map<String, dynamic>> chatAi({
    required String question,
    required String ageGroup,
  }) async {
    final url = Uri.parse('$_baseUrl/chat');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'question': question,
          'age_group': ageGroup,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Gagal memuat chat (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat menghubungi server: $e');
    }
  }
}