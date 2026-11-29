import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ninja_chatgpt/constants/constants.dart';
import 'package:ninja_chatgpt/providers/models_provider.dart';

class ModelsDropDownWidget extends StatelessWidget {
  const ModelsDropDownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final modelsProvider = context.watch<ModelsProvider>();

    // Mientras se cargan los modelos.
    if (modelsProvider.isLoading) {
      return const CircularProgressIndicator(color: Colors.white);
    }

    // Si ocurre un error.
    if (modelsProvider.errorMessage != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Error: ${modelsProvider.errorMessage}',
            style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: () {
              modelsProvider.loadModels();
            },
            child: const Text(
              'Reintentar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    }

    // Si no hay modelos disponibles.
    if (modelsProvider.models.isEmpty) {
      return const Text(
        'No hay modelos disponibles',
        style: TextStyle(color: Colors.white),
      );
    }

    return DropdownButton<String>(
      isExpanded: true,
      dropdownColor: scaffoldBackgroundColor,
      iconEnabledColor: Colors.white,
      value: modelsProvider.selectedModel,

      items: modelsProvider.models.map((model) {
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

        modelsProvider.selectModel(value);

        print('Modelo seleccionado: $value');
      },
    );
  }
}
