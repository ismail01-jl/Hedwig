import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

class LlamaService {
  static Future<String> sendMessage(String message) async {
    final response = await http.post(
      Uri.parse(Env.baseUrl),
      headers: {
        "Authorization": "Bearer ${Env.apiKey}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "model": Env.model,
        "messages": [
          {"role": "user", "content": message} // ⚡ string obligatoire
        ]
      }),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 &&
        data['choices'] != null &&
        data['choices'].isNotEmpty) {
      return data['choices'][0]['message']['content'];
    } else {
      return "Erreur API : vérifie ta clé ou modèle";
    }
  }
}