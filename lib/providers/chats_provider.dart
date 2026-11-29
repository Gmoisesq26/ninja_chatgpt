import 'package:flutter/foundation.dart';
import 'package:ninja_chatgpt/models/chat_model.dart';
import 'package:ninja_chatgpt/services/api_services.dart';

class ChatsProvider with ChangeNotifier {
  final List<ChatModel> _messages = [
    ChatModel(msg: 'Hello again! How can I help you today?', chatIndex: 1),
  ];

  bool _isGenerating = false;
  String? _errorMessage;

  DateTime? _lastRequestTime;

  static const Duration _requestCooldown = Duration(seconds: 2);

  List<ChatModel> get messages => _messages;
  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  Future<void> sendMessage({
    required String text,
    required String model,
  }) async {
    final message = text.trim();

    if (message.isEmpty || _isGenerating) return;

    // Evitar solicitudes demasiado frecuentes.
    final now = DateTime.now();

    if (_lastRequestTime != null &&
        now.difference(_lastRequestTime!) < _requestCooldown) {
      return;
    }

    _lastRequestTime = now;

    _isGenerating = true;
    _errorMessage = null;

    _messages.add(ChatModel(msg: message, chatIndex: 0));

    notifyListeners();

    try {
      final response = await ApiServices.sendMessage(
        model: model,
        messages: _messages.skip(1).toList(),
      );

      _messages.add(ChatModel(msg: response, chatIndex: 1));
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }
}
