import 'package:flutter/services.dart';

class InputMethodService {
  static const MethodChannel _channel = MethodChannel('nextype/input');

  Future<void> commitText(String text) async {
    try {
      await _channel.invokeMethod('commitText', {'text': text});
    } catch (e) {
      // Fallback for demo mode (prints to console if channel missing)
      print('[InputMethodService] Failed to commit text: $e');
    }
  }

  Future<void> deleteBackwards() async {
    try {
      await _channel.invokeMethod('deleteBackwards');
    } catch (e) {
      print('[InputMethodService] Failed to delete backwards: $e');
    }
  }

  Future<void> performEditorAction(int actionId) async {
    try {
      await _channel.invokeMethod('performEditorAction', {'actionId': actionId});
    } catch (e) {
      print('[InputMethodService] Failed to perform editor action: $e');
    }
  }

  Future<void> hideKeyboard() async {
    try {
      await _channel.invokeMethod('hideKeyboard');
    } catch (e) {
      print('[InputMethodService] Failed to hide keyboard: $e');
    }
  }
}
