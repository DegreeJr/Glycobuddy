import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class HuggingFaceService {
  final String apiKey;
  final String apiUrl;

  HuggingFaceService({required this.apiKey, required this.apiUrl});

  Future<Map<String, dynamic>> analyzeImage(Uint8List imageBytes) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(apiUrl))
        ..headers['Authorization'] = 'Bearer $apiKey'
        ..files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: 'food_image.jpg',
          ),
        );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        return json.decode(responseBody);
      } else {
        throw Exception('Failed to analyze image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to Hugging Face service: $e');
    }
  }
}
