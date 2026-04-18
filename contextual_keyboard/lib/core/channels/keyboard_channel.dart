import 'package:flutter/services.dart';

/// Bridge between Flutter keyboard UI and native Android InputMethodService.
/// Communicates via MethodChannel to commit text, delete, and send key events.
class KeyboardChannel {
  KeyboardChannel._();

  static const _channel = MethodChannel('com.contextual.keyboard/input');

  /// Commit a string of text to the currently focused input field.
  static Future<void> sendText(String text) async {
    try {
      await _channel.invokeMethod('commitText', {'text': text});
    } on PlatformException catch (e) {
      // Silently handle — keyboard must never crash
      _log('sendText failed: ${e.message}');
    }
  }

  /// Delete [count] characters before the cursor.
  static Future<void> deleteText({int count = 1}) async {
    try {
      await _channel.invokeMethod('deleteText', {'count': count});
    } on PlatformException catch (e) {
      _log('deleteText failed: ${e.message}');
    }
  }

  /// Commit a full block of AI-generated or voice-transcribed text.
  static Future<void> commitFullText(String text) async {
    try {
      await _channel.invokeMethod('commitFullText', {'text': text});
    } on PlatformException catch (e) {
      _log('commitFullText failed: ${e.message}');
    }
  }

  /// Send an Enter key event.
  static Future<void> sendEnter() async {
    try {
      await _channel.invokeMethod('sendKeyEvent', {'keyCode': 66}); // KEYCODE_ENTER
    } on PlatformException catch (e) {
      _log('sendEnter failed: ${e.message}');
    }
  }

  /// Send a specific key event by Android keycode.
  static Future<void> sendKeyEvent(int keyCode) async {
    try {
      await _channel.invokeMethod('sendKeyEvent', {'keyCode': keyCode});
    } on PlatformException catch (e) {
      _log('sendKeyEvent failed: ${e.message}');
    }
  }

  static void _log(String message) {
    // In debug mode this goes to console; in release it's a no-op.
    assert(() {
      // ignore: avoid_print
      print('[KeyboardChannel] $message');
      return true;
    }());
  }
}
