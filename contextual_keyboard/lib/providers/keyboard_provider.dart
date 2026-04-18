import 'package:flutter/material.dart';
import '../features/keyboard/models/key_model.dart';
import '../features/keyboard/layouts/qwerty_layout.dart';
import '../core/channels/keyboard_channel.dart';

enum KeyboardLayoutType { letters, numbers, symbols }

/// Manages state for the main keyboard.
class KeyboardProvider extends ChangeNotifier {
  KeyboardLayoutType _currentLayoutType = KeyboardLayoutType.letters;
  bool _isShifted = false;
  bool _isAIPanelOpen = false;
  bool _isRecording = false;

  KeyboardLayoutType get currentLayoutType => _currentLayoutType;
  bool get isShifted => _isShifted;
  bool get isAIPanelOpen => _isAIPanelOpen;
  bool get isRecording => _isRecording;

  /// Retrieves the active rows of keys.
  List<List<KeyModel>> get activeLayout {
    switch (_currentLayoutType) {
      case KeyboardLayoutType.numbers:
        return QwertyLayout.numberRows;
      case KeyboardLayoutType.symbols:
        return QwertyLayout.symbolRows;
      case KeyboardLayoutType.letters:
        return QwertyLayout.letterRows;
    }
  }

  /// Handles key taps based on key type.
  void handleKeyTap(KeyModel key) {
    switch (key.type) {
      case KeyType.letter:
      case KeyType.number:
      case KeyType.symbol:
        final value = key.getValue(_isShifted);
        KeyboardChannel.sendText(value);
        if (_isShifted) {
          _isShifted = false; // Auto un-shift after one letter
          notifyListeners();
        }
        break;
      case KeyType.space:
        KeyboardChannel.sendText(' ');
        break;
      case KeyType.backspace:
        KeyboardChannel.deleteText();
        break;
      case KeyType.enter:
        KeyboardChannel.sendEnter();
        break;
      case KeyType.shift:
        _isShifted = !_isShifted;
        if (_currentLayoutType != KeyboardLayoutType.letters) {
          _currentLayoutType = KeyboardLayoutType.letters;
        }
        notifyListeners();
        break;
      case KeyType.tab:
        _handleTabKey(key.value);
        break;
      case KeyType.voice:
        // Voice is handled via long-press in the native UI, or we can toggle it here
        break;
      case KeyType.emoji:
        // Switch to native emoji picker or custom overlay
        break;
      default:
        break;
    }
  }

  void _handleTabKey(String tabValue) {
    if (tabValue == 'AI') {
      _isAIPanelOpen = !_isAIPanelOpen;
    } else if (tabValue == 'NUMBERS') {
      _currentLayoutType = KeyboardLayoutType.numbers;
      _isAIPanelOpen = false;
    } else if (tabValue == 'SYMBOLS2') {
      _currentLayoutType = KeyboardLayoutType.symbols;
      _isAIPanelOpen = false;
    } else if (tabValue == 'LETTERS') {
      _currentLayoutType = KeyboardLayoutType.letters;
      _isAIPanelOpen = false;
    }
    notifyListeners();
  }

  void toggleAIPanel() {
    _isAIPanelOpen = !_isAIPanelOpen;
    notifyListeners();
  }

  void setRecording(bool recording) {
    if (_isRecording != recording) {
      _isRecording = recording;
      notifyListeners();
    }
  }

  /// Handles a completed swipe word prediction.
  void commitWord(String word) {
    if (word.isNotEmpty) {
      KeyboardChannel.sendText('$word ');
    }
  }
}
