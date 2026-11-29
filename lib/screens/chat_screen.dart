import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

import 'package:ninja_chatgpt/constants/constants.dart';
import 'package:ninja_chatgpt/providers/chats_provider.dart';
import 'package:ninja_chatgpt/providers/models_provider.dart';
import 'package:ninja_chatgpt/services/services.dart';
import 'package:ninja_chatgpt/widgets/chat_widget.dart';

import '../services/assets_manager.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  late TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();

    textEditingController = TextEditingController();

    // Cargar los modelos al iniciar la aplicación.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ModelsProvider>().loadModels();
    });
  }

  // Desplazar la conversación hasta el último mensaje.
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

  // Enviar mensaje.
  Future<void> _sendMessage() async {
    final text = textEditingController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a message.')));
      return;
    }

    final chatsProvider = context.read<ChatsProvider>();
    final modelsProvider = context.read<ModelsProvider>();

    if (chatsProvider.isGenerating) return;

    final model = modelsProvider.selectedModel;

    if (model == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay un modelo disponible.')),
      );
      return;
    }

    textEditingController.clear();

    try {
      final sending = chatsProvider.sendMessage(text: text, model: model);

      _scrollToBottom();

      await sending;

      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener una respuesta: $error')),
      );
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
    final chatsProvider = context.watch<ChatsProvider>();
    final modelsProvider = context.watch<ModelsProvider>();

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AssetsManager.openaiLogo),
        ),
        title: const Text('Ninja Chat-Bot'),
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
                itemCount: chatsProvider.messages.length,
                itemBuilder: (context, index) {
                  final message = chatsProvider.messages[index];

                  return ChatWidget(
                    msg: message.msg,
                    chatIndex: message.chatIndex,
                  );
                },
              ),
            ),

            // Indicador de escritura.
            if (chatsProvider.isGenerating) ...[
              const SpinKitThreeBounce(color: Colors.white, size: 18),
              const SizedBox(height: 15),
            ],

            // Indicador de carga de modelos.
            if (modelsProvider.isLoading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Loading models...',
                  style: TextStyle(color: Colors.white70),
                ),
              ),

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
                        enabled: !chatsProvider.isGenerating,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration.collapsed(
                          hintText: 'How can I help you?',
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: chatsProvider.isGenerating
                          ? null
                          : _sendMessage,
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
