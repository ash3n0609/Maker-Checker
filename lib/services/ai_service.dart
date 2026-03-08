import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _baseUrl = 'https://integrate.api.nvidia.com/v1/chat/completions';

  Future<String> generateResponse({
    required String apiKey,
    required String model,
    required String prompt,
    String? systemInstruction,
  }) async {
    final headers = {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final messages = [];
    if (systemInstruction != null && systemInstruction.isNotEmpty) {
      messages.add({
        'role': 'system',
        'content': systemInstruction,
      });
    }
    messages.add({
      'role': 'user',
      'content': prompt,
    });

    final body = jsonEncode({
      'model': model,
      'messages': messages,
      'temperature': 0.7,
      'max_tokens': 1024,
      'stream': false,
    });

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Failed to generate response: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error calling AI service: $e');
    }
  }
}
