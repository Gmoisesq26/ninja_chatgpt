class ChatModel {
  final String msg;
  final int chatIndex;

  const ChatModel({required this.msg, required this.chatIndex});

  // Convertir el mensaje al formato que utiliza Gemini.
  Map<String, dynamic> toGeminiContent() {
    return {
      'role': chatIndex == 0 ? 'user' : 'model',
      'parts': [
        {'text': msg},
      ],
    };
  }
}
