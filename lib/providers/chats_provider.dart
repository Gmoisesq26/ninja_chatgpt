import 'package:flutter/foundation.dart';
import 'package:ninja_chatgpt/models/chat_model.dart';
import 'package:ninja_chatgpt/services/api_services.dart';

class ChatsProvider with ChangeNotifier {
  // Lista de mensajes de la conversación.
  final List<ChatModel> _messages = [
    ChatModel(msg: 'Hello again! How can I help you today?', chatIndex: 1),
  ];

  bool _isGenerating = false;

  String? _errorMessage;

  // Obtener información del chat.
  List<ChatModel> get messages => _messages;

  bool get isGenerating => _isGenerating;

  String? get errorMessage => _errorMessage;

  // Enviar mensaje a Gemini.
  Future<void> sendMessage({
    required String text,
    required String model,
  }) async {
    final message = text.trim();

    if (message.isEmpty || _isGenerating) return;

    _isGenerating = true;
    _errorMessage = null;

    // Agregar mensaje del usuario.
    _messages.add(ChatModel(msg: message, chatIndex: 0));

    notifyListeners();

    try {
      // Enviar el historial a Gemini.
      // Se omite el saludo inicial.
      final response = await ApiServices.sendMessage(
        model: model,
        messages: _messages.skip(1).toList(),
      );

      // Agregar respuesta de Gemini.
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
