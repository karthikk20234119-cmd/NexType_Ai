import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/widgets/pro_keyboard.dart';
import 'package:nextype/widgets/ai_action_bar.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/services/input_method_service.dart';
import 'package:nextype/theme.dart';

class SystemKeyboardPage extends StatefulWidget {
  const SystemKeyboardPage({super.key});

  @override
  State<SystemKeyboardPage> createState() => _SystemKeyboardPageState();
}

class _SystemKeyboardPageState extends State<SystemKeyboardPage> {
  final InputMethodService _inputService = InputMethodService();
  bool _isShift = false;
  bool _isNumber = false;

  void _handleKeyTap(String key) {
    // Handle special keys
    if (key == 'SPACE') {
      _inputService.commitText(' ');
    } else if (key == 'ENTER') {
      _inputService.performEditorAction(0); // 0 = IME_ACTION_UNSPECIFIED (default)
    } else {
      _inputService.commitText(key);
    }
    
    // Auto-shift logic could go here
    if (_isShift) {
       setState(() => _isShift = false);
    }
  }

  void _handleBackspace() {
    _inputService.deleteBackwards();
  }

  @override
  Widget build(BuildContext context) {
    // Use dark theme by default for keyboard to look professional
    // or load from prefs if we can init provider quickly.
    
    return Scaffold(
      backgroundColor: Colors.transparent, // Let system background show? Or opaque.
      body: Container(
        color: const Color(0xFF1E1E1E), // Dark background matching pro layout
        child: Column(
          mainAxisSize: MainAxisSize.min, // Hug content
          children: [
             // AI Bar (Simplified for system view if needed, or full)
             AIActionBar(
               onVoice: () {},
               onGrammar: () {},
               onTranslate: () {},
               onTone: () {},
               onSmartReply: () {},
             ),
             
             // The Keyboard
             ProKeyboard(
               onKeyTap: _handleKeyTap,
               onBackspace: _handleBackspace,
               onEnter: () => _inputService.performEditorAction(0),
               onToggleCase: () => setState(() => _isShift = !_isShift),
               isUppercase: _isShift,
             ),
          ],
        ),
      ),
    );
  }
}
