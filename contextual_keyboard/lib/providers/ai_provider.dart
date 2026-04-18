import 'package:flutter/material.dart';
import '../features/ai/ai_service.dart';

enum AIFeature { email, toneRewrite, tanglish }

/// Manages state for the AI features overlay.
class AIProvider extends ChangeNotifier {
  final AIService _aiService = AIService();

  AIFeature _selectedFeature = AIFeature.email;
  String _selectedTone = 'Professional';
  String? _result;
  bool _isLoading = false;

  AIFeature get selectedFeature => _selectedFeature;
  String get selectedTone => _selectedTone;
  String? get result => _result;
  bool get isLoading => _isLoading;

  void selectFeature(AIFeature feature) {
    _selectedFeature = feature;
    _result = null;
    notifyListeners();
  }

  void selectTone(String tone) {
    _selectedTone = tone;
    notifyListeners();
  }

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<void> generateEmail(String input) async {
    _setLoading(true);
    _result = await _aiService.generateEmail(input, _selectedTone);
    _setLoading(false);
  }

  Future<void> rewriteTone(String input) async {
    _setLoading(true);
    _result = await _aiService.rewriteTone(input, _selectedTone);
    _setLoading(false);
  }

  Future<void> tanglishToEnglish(String input) async {
    _setLoading(true);
    _result = await _aiService.tanglishToEnglish(input);
    _setLoading(false);
  }

  Future<void> requestSmartSuggestions(String contextText) async {
    // Optionally implemented for toolbar
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
