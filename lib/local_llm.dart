import 'dart:io';
import 'package:dart_llama/dart_llama.dart';

class LocalLLM {
  static final LocalLLM _instance = LocalLLM._internal();
  factory LocalLLM() => _instance;
  LocalLLM._internal();

  bool _initialized = false;
  late LlamaModel _model;

  Future<void> _initModel() async {
    if (_initialized) return;

    final modelPath = "assets/models/phi3-mini-4k-instruct-q4.gguf";
    final file = File(modelPath);

    if (!file.existsSync()) {
      throw Exception("Model not found at $modelPath");
    }

    // ✅ dart_llama ^0.1.2 requires a LlamaConfig object
    final config = LlamaConfig(
      modelPath: file.path,
      contextSize: 512, // context window size
    );

    _model = LlamaModel(config);
    _initialized = true;
  }

  Future<String> inferTask(String message) async {
    await _initModel();

    final prompt = """
You are a task extraction AI.
If the message has a clear to-do, rewrite it as a short actionable task.
If not, reply only with "IGNORE".

Message: "$message"
Task:""";

    // ✅ dart_llama 0.1.2 uses .generate()
    final result = await _model.generate(prompt as GenerationRequest);
    return result.text.trim();
  }
}
