import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ninja_chatgpt/constants/api_consts.dart';
import 'package:ninja_chatgpt/models/chat_model.dart';

class ApiServices {
  static const List<String> preferredModels = [
    'models/gemini-3.5-flash-lite',
    'models/gemini-3.1-flash-lite',
    'models/gemini-3.8-flash',
    'models/gemini-3.5-flash',
    'models/gemini-3-flash',
  ];
  static String? selectedModel;

  // Obtener modelos disponibles.
  static Future<List<Map<String, dynamic>>> getModels() async {
    try {
      final uri = Uri.parse('$BASE_URL/models')
          .replace(queryParameters: {'key': API_KEY, 'pageSize': '100'});

      final response = await http.get(uri);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode != 200) {
        final message =
            jsonResponse['error']?['message'] ?? 'Error al obtener modelos';

        throw HttpException(message);
      }

      final List models = jsonResponse['models'] ?? [];

      final availableModels = models
          .where((model) {
            final methods = model['supportedGenerationMethods'] ?? [];

            return methods.contains('generateContent');
          })
          .map((model) => Map<String, dynamic>.from(model))
          .toList();

      if (availableModels.isEmpty) {
        throw Exception('No hay modelos disponibles');
      }

      // Ordenar los modelos según nuestras preferencias.
      availableModels.sort((a, b) {
        final indexA = preferredModels.indexOf(a['name']);
        final indexB = preferredModels.indexOf(b['name']);

        final priorityA = indexA == -1 ? 999 : indexA;
        final priorityB = indexB == -1 ? 999 : indexB;

        return priorityA.compareTo(priorityB);
      });

      // Conservar el modelo seleccionado si sigue disponible.
      final modelExists = availableModels.any(
        (model) => model['name'] == selectedModel,
      );

      if (!modelExists) {
        selectedModel = availableModels.first['name'];
      }

      print('Modelo seleccionado automáticamente: $selectedModel');

      return availableModels;
    } catch (error) {
      print('Error al obtener modelos: $error');
      rethrow;
    }
  }

  // Enviar mensaje y recibir respuesta de Gemini.
  static Future<String> sendMessage({
    required String model,
    required List<ChatModel> messages,
  }) async {
    try {
      final uri = Uri.parse('$BASE_URL/$model:generateContent')
          .replace(queryParameters: {'key': API_KEY});

      final contents = messages.map((message) {
        return message.toGeminiContent();
      }).toList();

      // Hasta 4 intentos: el inicial y 3 reintentos.
      for (int attempt = 0; attempt < 4; attempt++) {
        final response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {
                  'text': '''
You are Ninja Chat-Bot, a helpful and knowledgeable assistant.

Instructions:
- Give clear and accurate answers.
- Explain complex topics step by step.
- Use examples when they improve understanding.
- Avoid unnecessary repetition.
- Answer in the same language as the user.
- If you are unsure, be honest.
''',
                },
              ],
            },
            'contents': contents,
            'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 2048},
          }),
        );

        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

        if (response.statusCode == 200) {
          final candidates = jsonResponse['candidates'];

          if (candidates == null || candidates.isEmpty) {
            throw Exception('Gemini no devolvió ninguna respuesta');
          }

          final parts = candidates[0]['content']?['parts'] ?? [];

          final answer = parts
              .where((part) => part['text'] != null)
              .map((part) => part['text'].toString())
              .join('\n');

          if (answer.isEmpty) {
            throw Exception('La respuesta de Gemini está vacía');
          }

          return answer;
        }

        // Errores temporales que permiten reintentar.
        final shouldRetry = [
          408,
          429,
          500,
          502,
          503,
          504,
        ].contains(response.statusCode);

        if (shouldRetry && attempt < 3) {
          final seconds = 1 << attempt;

          print(
            'Gemini respondió ${response.statusCode}. '
            'Reintentando en $seconds segundos...',
          );

          await Future.delayed(Duration(seconds: seconds));

          continue;
        }

        final message =
            jsonResponse['error']?['message'] ??
            'Error al comunicarse con Gemini';

        throw HttpException('Error ${response.statusCode}: $message');
      }

      throw Exception('No se pudo obtener una respuesta');
    } catch (error) {
      print('Error al enviar mensaje: $error');
      rethrow;
    }
  }
}
