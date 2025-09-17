import 'dart:convert';
import 'package:http/http.dart' as http;

class BotService {
  final String token;
  BotService({required this.token});

  Future<String> sendToHF(String message) async {
    final url = Uri.parse(
        'https://api-inference.huggingface.co/models/microsoft/DialoGPT-medium');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: json.encode({'inputs': message}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty && data[0]['generated_text'] != null) {
          return data[0]['generated_text'];
        } else if (data is Map && data['generated_text'] != null) {
          return data['generated_text'];
        } else {
          return 'لم يتم الحصول على رد صالح';
        }
      } else {
        return 'خطأ في الاتصال: ${response.statusCode}';
      }
    } catch (e) {
      return 'حدث خطأ: $e';
    }
  }
}
