import 'package:flutter/foundation.dart';
import 'package:ninja_chatgpt/services/api_services.dart';

class ModelsProvider with ChangeNotifier {
  List<Map<String, dynamic>> _models = [];

  String? _selectedModel;

  bool _isLoading = false;

  String? _errorMessage;

  // Obtener información de los modelos.
  List<Map<String, dynamic>> get models => _models;

  String? get selectedModel => _selectedModel;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Cargar modelos disponibles al iniciar.
  Future<void> loadModels() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _models = await ApiServices.getModels();
      _selectedModel = ApiServices.selectedModel;
    } catch (error) {
      _errorMessage = error.toString();
      debugPrint('Error loading models: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Seleccionar otro modelo.
  void selectModel(String model) {
    _selectedModel = model;

    ApiServices.selectedModel = model;

    notifyListeners();
  }
}
