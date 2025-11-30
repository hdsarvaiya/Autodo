import 'dart:convert';
import 'package:http/http.dart' as http;

class LocalLLM {
  static final LocalLLM _instance = LocalLLM._internal();
  factory LocalLLM() => _instance;
  LocalLLM._internal();

  // Using localhost because adb reverse tcp:11434 tcp:11434 forwards the port
  String apiUrl = "http://127.0.0.1:11434/api/generate"; 

  Future<void> setApiUrl(String url) async {
    apiUrl = url;
  }

  Future<String> inferTask(String message) async {
    print("LocalLLM: inferTask called with message: $message");
    print("LocalLLM: Using API URL: $apiUrl");
    try {
      final prompt = """
You are a task extraction AI.
If the message has a clear to-do, rewrite it as a short actionable task.
If not, reply only with "IGNORE".

Message: "$message"
Task:""";

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "model": "phi3", // Ensure this model is pulled in Ollama
          "prompt": prompt,
          "stream": false
        }),
      );

      if (response.statusCode == 200) {
        print("LocalLLM: Response: ${response.body}");
        final data = jsonDecode(response.body);
        return data['response']?.trim() ?? "IGNORE";
      } else {
        return "Error: Server returned ${response.statusCode}";
      }
    } catch (e) {
      print("LocalLLM: Error: $e");
      return "Error: Could not connect to Ollama at $apiUrl. \nDetails: $e";
    }
  }
}
