import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:ninja_chatgpt/constants/constants.dart';
import 'package:ninja_chatgpt/models/chat_model.dart';
import 'package:ninja_chatgpt/services/api_services.dart';
import 'package:ninja_chatgpt/services/services.dart';
import 'package:ninja_chatgpt/widgets/chat_widget.dart';

import '../services/assets_manager.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  Future<void> _initializeModel() async {
    try {
      await ApiServices.getModels();

      if (!mounted) return;

      setState(() {});

      print('Modelo listo: ${ApiServices.selectedModel}');
    } catch (error) {
      print('No se pudo seleccionar un modelo: $error');
    }
  }

  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  late TextEditingController textEditingController;

  late List<ChatModel> messages;

  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();

    textEditingController = TextEditingController();

    // Iniciar el chat sin mensajes preescritos.
    messages = [
      ChatModel(msg: 'Hello again! How can I help you today?', chatIndex: 1),
    ];
    _initializeModel();
  }

  // Enviar mensaje a Gemini.
  Future<void> _sendMessage() async {
    final text = textEditingController.text.trim();

    if (text.isEmpty || _isGenerating) return;

    bool messageAdded = false;

    try {
      // Obtener modelos si todavía no se ha seleccionado uno.
      if (ApiServices.selectedModel == null) {
        await ApiServices.getModels();
      }

      final model = ApiServices.selectedModel;

      if (model == null) {
        throw Exception('No hay un modelo seleccionado');
      }

      // Agregar mensaje del usuario.
      setState(() {
        messages.add(ChatModel(msg: text, chatIndex: 0));

        _isGenerating = true;
      });
      _scrollToBottom();

      messageAdded = true;

      textEditingController.clear();

      // Enviar historial completo a Gemini.
      final response = await ApiServices.sendMessage(
        model: model,
        messages: messages.skip(1).toList(),
      );

      if (!mounted) return;

      // Agregar respuesta de Gemini.
      setState(() {
        messages.add(ChatModel(msg: response, chatIndex: 1));
      });
    } catch (error) {
      print('Error en el chat: $error');

      if (!mounted) return;

      if (messageAdded) {
        setState(() {
          messages.add(
            ChatModel(
              msg: 'No se pudo obtener una respuesta: $error',
              chatIndex: 1,
            ),
          );
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $error')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  void dispose() {
    textEditingController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2,

        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AssetsManager.openaiLogo),
        ),

        title: const Text("Ninja Chat-Bot"),

        actions: [
          IconButton(
            onPressed: () async {
              await Services.showModalSheet(context: context);
            },
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Lista de mensajes.
            Flexible(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 10),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];

                  return ChatWidget(
                    msg: message.msg,
                    chatIndex: message.chatIndex,
                  );
                },
              ),
            ),

            // Indicador de escritura.
            if (_isGenerating) ...[
              const SpinKitThreeBounce(color: Colors.white, size: 18),
              const SizedBox(height: 15),
            ],

            // Campo para escribir mensajes.
            Material(
              color: cardcolor,

              child: Padding(
                padding: const EdgeInsets.all(8.0),

                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: const TextStyle(color: Colors.white),

                        controller: textEditingController,

                        enabled: !_isGenerating,

                        onSubmitted: (_) {
                          _sendMessage();
                        },

                        decoration: const InputDecoration.collapsed(
                          hintText: "¿How can i help you?",
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: _isGenerating ? null : _sendMessage,

                      icon: const Icon(Icons.send, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
