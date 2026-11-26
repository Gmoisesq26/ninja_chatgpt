import 'package:flutter/material.dart';

import 'package:ninja_chatgpt/constants/constants.dart';
import 'package:ninja_chatgpt/services/api_services.dart';
import 'package:ninja_chatgpt/widgets/text_widget.dart';

class ModelsDropDownWidget extends StatefulWidget {
  const ModelsDropDownWidget({super.key});

  @override
  State<ModelsDropDownWidget> createState() => _ModelsDropDownWidgetState();
}

class _ModelsDropDownWidgetState extends State<ModelsDropDownWidget> {
  List<Map<String, dynamic>> models = [];

  String? currentModel;

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadModels();
  }

  Future<void> loadModels() async {
    try {
      final result = await ApiServices.getModels();

      if (!mounted) return;

      setState(() {
        models = result;
        currentModel = ApiServices.selectedModel;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const CircularProgressIndicator(color: Colors.white);
    }

    if (errorMessage != null) {
      return TextButton(
        onPressed: () {
          setState(() {
            isLoading = true;
            errorMessage = null;
          });

          loadModels();
        },
        child: const Text('Reintentar', style: TextStyle(color: Colors.white)),
      );
    }

    if (models.isEmpty) {
      return const Text(
        'No hay modelos disponibles',
        style: TextStyle(color: Colors.white),
      );
    }

    return DropdownButton<String>(
      isExpanded: true,
      dropdownColor: scaffoldBackgroundColor,
      iconEnabledColor: Colors.white,
      value: currentModel,

      items: models.map((model) {
        return DropdownMenuItem<String>(
          value: model['name'],
          child: SizedBox(
            width: 140,
            child: Text(
              model['displayName'] ?? model['name'],
              style: const TextStyle(fontSize: 11, color: Colors.white),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        );
      }).toList(),

      onChanged: (value) {
        if (value == null) return;

        setState(() {
          currentModel = value;
          ApiServices.selectedModel = value;
        });

        print('Modelo seleccionado: $value');
      },
    );
  }
}
