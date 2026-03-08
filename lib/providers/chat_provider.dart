import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';

class AIModelConfig {
  final String name;
  final String modelId;
  final String apiKey;

  const AIModelConfig({
    required this.name,
    required this.modelId,
    required this.apiKey,
  });
}

class ChatProvider with ChangeNotifier {
  final AIService _aiService = AIService();
  
  final List<ChatMessage> _messages = [];
  List<ChatMessage> _memory = [];
  bool _isLoading = false;
  bool _isCancelled = false;
  bool _isDarkMode = true;
  
  List<ChatMessage> get messages => _messages;
  List<ChatMessage> get memory => _memory;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;

  void cancelGeneration() {
    if (_isLoading) {
      _isCancelled = true;
      notifyListeners();
    }
  }

  // Pre-defined model configurations
  static const AIModelConfig llamaModel = AIModelConfig(
    name: 'Llama 3.3',
    modelId: 'meta/llama-3.3-70b-instruct',
    apiKey: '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',
  );

  static const AIModelConfig kimiModel = AIModelConfig(
    name: 'Kimi (Proxy)',
    modelId: 'meta/llama-3.1-405b-instruct', // Using a powerful proxy model for Kimi on NIM
    apiKey: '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',
  );

  // Default selection
  AIModelConfig _makerConfig = kimiModel;
  AIModelConfig _checkerConfig = llamaModel;

  AIModelConfig get makerConfig => _makerConfig;
  AIModelConfig get checkerConfig => _checkerConfig;

  ChatProvider() {
    _loadPreferences();
  }

  void _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    final makerName = prefs.getString('makerName') ?? kimiModel.name;
    
    if (makerName == llamaModel.name) {
      _makerConfig = llamaModel;
      _checkerConfig = kimiModel;
    } else {
      _makerConfig = kimiModel;
      _checkerConfig = llamaModel;
    }
    
    final memoryKey = prefs.getStringList('memory');
    if (memoryKey != null) {
      _memory = memoryKey.map((e) => ChatMessage.fromJson(jsonDecode(e))).toList();
    }
    
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  void setMakerModel(AIModelConfig config) async {
    if (config.name == _makerConfig.name) return;
    
    _makerConfig = config;
    _checkerConfig = (config.name == llamaModel.name) ? kimiModel : llamaModel;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('makerName', _makerConfig.name);
    notifyListeners();
  }

  Future<void> sendMessage(String userText) async {
    if (userText.trim().isEmpty) return;

    _messages.add(ChatMessage(content: userText, role: MessageRole.user));
    _isLoading = true;
    _isCancelled = false;
    notifyListeners();

    try {
      // 1. Maker Generates
      final makerResponse = await _aiService.generateResponse(
        apiKey: _makerConfig.apiKey,
        model: _makerConfig.modelId,
        prompt: userText,
        systemInstruction: 'You are the Maker. Your identity is ${_makerConfig.name}. Generate a fast, concise, and straight-to-the-point response to the user prompt. Adopt a distinct persona fitting your name and model type, but do not include unnecessary fluff or long-winded explanations. Answer the core of the prompt directly.',
      );

      if (_isCancelled) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _messages.add(ChatMessage(content: makerResponse, role: MessageRole.maker, modelName: _makerConfig.name));
      notifyListeners();

      // 2. Checker Verifies
      final checkerPrompt = '''
The user asked: "$userText"

The Maker generated the following response:
"$makerResponse"

Please evaluate and verify the Maker's response. Point out any errors, improvements, or provide a synthesized final review.
''';

      final checkerResponse = await _aiService.generateResponse(
        apiKey: _checkerConfig.apiKey,
        model: _checkerConfig.modelId,
        prompt: checkerPrompt,
        systemInstruction: 'You are the Checker. Your identity is ${_checkerConfig.name}. Your job is to strictly review, verify, and constructively critique the Maker\'s generated response. Be analytical and helpful. Make sure your tone strongly reflects your distinct model identity. Keep your review extremely concise, short, and sweet. Bullet points are preferred. Maximum 3 sentences.',
      );

      if (_isCancelled) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _messages.add(ChatMessage(content: checkerResponse, role: MessageRole.checker, modelName: _checkerConfig.name));

    } catch (e) {
      _messages.add(ChatMessage(content: 'Error: $e', role: MessageRole.checker, modelName: 'System')); // Can be displayed as system error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearChat() {
    _messages.clear();
    notifyListeners();
  }

  void saveToMemory(ChatMessage message) async {
    if (_memory.any((m) => m.timestamp == message.timestamp)) return;
    _memory.add(message);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('memory', _memory.map((m) => jsonEncode(m.toJson())).toList());
  }

  void removeFromMemory(ChatMessage message) async {
    _memory.removeWhere((m) => m.timestamp == message.timestamp);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('memory', _memory.map((m) => jsonEncode(m.toJson())).toList());
  }
}
