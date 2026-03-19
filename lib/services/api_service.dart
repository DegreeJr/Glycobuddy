import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // Base URL dari Endpoint FastAPI Anda
  static const String _baseUrl = 'http://76.13.20.98:7860/api';

  /// 1) Fungsi untuk Scan Makanan (/api/scan) - Menggunakan Multipart Form-Data
  Future<Map<String, dynamic>> scanFood({
    required File imageFile,
    required String ageGroup,
  }) async {
    final url = Uri.parse('$_baseUrl/scan');

    try {
      // Membuat request tipe Multipart untuk mengirim file fisik
      var request = http.MultipartRequest('POST', url);

      // Menambahkan parameter teks 'age_group'
      request.fields['age_group'] = ageGroup;

      // Menambahkan parameter file 'image'
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
        ),
      );

      // Mengirim request ke server
      var streamedResponse = await request.send();
      
      // Menerima respons dan mengubahnya menjadi format string/JSON
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Jika sukses, kembalikan data JSON
        return jsonDecode(response.body);
      } else {
        throw Exception('Gagal melakukan scan (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat menghubungi server: $e');
    }
  }

  /// 2) Fungsi untuk Chatbot (/api/chat) - Menggunakan JSON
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