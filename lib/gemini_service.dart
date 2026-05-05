import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey =
      "AIzaSyAOAMhM-CPk66CoI-1r0Y96JKCe2yYuEVc"; // 🔥 Replace with your key
  static const String _baseUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";

  Future<String> getSkincareProducts(String issue) async {
    final Uri url = Uri.parse("$_baseUrl?key=$_apiKey");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                    "Recommend 3 skincare products for $issue from guardian. Just list the product name, key ingredient, and usage. No explanations."
              }
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["candidates"][0]["content"]["parts"][0]["text"];
    } else {
      throw Exception("Failed to fetch skincare products");
    }
  }
}
