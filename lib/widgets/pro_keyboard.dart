import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Enterprise-level keyboard widget with SwiftKey-quality layout
class ProKeyboard extends StatefulWidget {
  final ValueChanged<String> onKeyTap;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;
  final VoidCallback? onShiftLongPress;
  final bool isUppercase;
  final VoidCallback onToggleCase;

  const ProKeyboard({
    super.key,
    required this.onKeyTap,
    required this.onBackspace,
    required this.onEnter,
    this.onShiftLongPress,
    required this.isUppercase,
    required this.onToggleCase,
  });

  @override
  State<ProKeyboard> createState() => _ProKeyboardState();
}

class _ProKeyboardState extends State<ProKeyboard> {
  int _keyboardMode = 0; // 0: letters, 1: numbers, 2: symbols, 3: emojis
  OverlayEntry? _overlayEntry;
  final GlobalKey _keyboardKey = GlobalKey();

  // ... existing rows ...
  final List<String> _row1 = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
  final List<String> _row2 = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
  final List<String> _row3 = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];
  
  final List<String> _numRow1 = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
  final List<String> _numRow2 = ['@', '#', '\$', '_', '&', '-', '+', '(', ')', '/'];
  final List<String> _numRow3 = ['*', '"', "'", ':', ';', '!', '?'];
  
  final List<String> _symRow1 = ['~', '`', '|', '•', '√', 'π', '÷', '×', '¶', 'Δ'];
  final List<String> _symRow2 = ['£', '€', '¥', '¢', '^', '°', '=', '{', '}', '\\'];
  final List<String> _symRow3 = ['%', '©', '®', '™', '✓', '[', ']'];

  // Common Emojis
  final List<String> _commonEmojis = [
    '😂', '❤️', '🤣', '🔥', '😍', '🙏', '😊', '🥰', '👍', '😭',
    '🤔', '😘', '😒', '🙄', '😁', '😩', '😔', '👌', '😎', '🙌',
    '🤩', '😢', '😉', '💀', '😤', '😌', '😋', '😅', '😓', '👇',
    '💪', '🎉', '😡', '😠', '🥳', '👋', '😱', '🤗', '😐', '✨',
    '🤷', '👀', '🥺', '💯', '💩', '🤯', '🤝', '👈', '👉', '👏',
    '🌹', '💐', '🎂', '🎁', '🎈', '🏠', '🚗', '🚀', '✈️', '🌍',
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯',
    '🍎', '🍌', '🍒', '🍇', '🍉', '🍓', '🍑', '🍍', '🥭', '🥥',
  ];

  // Special characters for long-press
  final Map<String, List<String>> _longPressChars = {
    'a': ['à', 'á', 'â', 'ã', 'ä', 'å', 'æ'],
    'e': ['è', 'é', 'ê', 'ë'],
    'i': ['ì', 'í', 'î', 'ï'],
    'o': ['ò', 'ó', 'ô', 'õ', 'ö', 'ø'],
    'u': ['ù', 'ú', 'û', 'ü'],
    'n': ['ñ'],
    's': ['ß', 'š'],
    'c': ['ç', '¢'],
    'y': ['ý', 'ÿ'],
  };

  void _showKeyPreview(String key, Offset globalPosition) {
    _removeOverlay();
    
    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: globalPosition.dx - 25,
        top: globalPosition.dy - 70,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 50,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.isUppercase ? key.toUpperCase() : key,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ).animate().scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1.0, 1.0),
          duration: 100.ms,
          curve: Curves.easeOut,
        ),
      ),
    );
    
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _onKeyDown(String key, Offset globalPosition) {
    _showKeyPreview(key, globalPosition);
  }

  void _onKeyUp(String key) {
    _removeOverlay();
    HapticFeedback.selectionClick();
    widget.onKeyTap(widget.isUppercase ? key.toUpperCase() : key);
  }

  List<String> get _currentRow1 {
    if (_keyboardMode == 1) return _numRow1;
    if (_keyboardMode == 2) return _symRow1;
    return _row1;
  }

  List<String> get _currentRow2 {
    if (_keyboardMode == 1) return _numRow2;
    if (_keyboardMode == 2) return _symRow2;
    return _row2;
  }

  List<String> get _currentRow3 {
    if (_keyboardMode == 1) return _numRow3;
    if (_keyboardMode == 2) return _symRow3;
    return _row3;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_keyboardMode == 3) {
      return _buildEmojiKeyboard(context);
    }

    final scheme = Theme.of(context).colorScheme;
    final keyHeight = 54.0; // Slightly taller for better UX
    
    // Flex weights: Standard Key = 10
    // Total Row Flex = 100
    
    return Container(
      key: _keyboardKey,
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 8), // Reduced horizontal padding
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: 10 keys * 10 flex = 100
          Row(
            children: _currentRow1.map((key) => _buildKey(key, keyHeight, flex: 10)).toList(),
          ),
          const SizedBox(height: 6),
          
          // Row 2: 9 keys * 10 flex = 90. Padding 5 flex each side.
          Row(
            children: [
              if (_keyboardMode == 0) Spacer(flex: 5),
              ..._currentRow2.map((key) => _buildKey(key, keyHeight, flex: 10)),
              if (_keyboardMode == 0) Spacer(flex: 5),
            ],
          ),
          const SizedBox(height: 6),
          
          // Row 3: Shift (15) + 7 keys (70) + Backspace (15) = 100
          Row(
            children: [
              // Shift Key
              _buildSpecialKey(
                icon: widget.isUppercase ? Icons.keyboard_capslock : Icons.keyboard_arrow_up,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onToggleCase();
                },
                onLongPress: widget.onShiftLongPress,
                isActive: widget.isUppercase,
                flex: 15, // 1.5x width
                height: keyHeight,
              ),
              const SizedBox(width: 4), // Gaps handled manually if needed, or included in padding
              // Actually, better to stick to pure rows with padding inside keys
              ..._currentRow3.map((key) => _buildKey(key, keyHeight, flex: 10)),
              
              // Backspace Key
              _buildSpecialKey(
                icon: Icons.backspace_outlined,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onBackspace();
                },
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  widget.onBackspace();
                },
                flex: 15,
                height: keyHeight,
              ),
            ],
          ),
          const SizedBox(height: 6),
          
          // Row 4: 123(15) + Emoji(10) + Space(50) + Period(10) + Enter(15) = 100
          Row(
            children: [
              // Numbers/Symbols toggle
              _buildSpecialKey(
                label: _keyboardMode == 0 ? '123' : 'ABC',
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _keyboardMode = _keyboardMode == 0 ? 1 : 0;
                  });
                },
                flex: 15,
                height: keyHeight,
              ),
              
              // Emoji Key
              _buildSpecialKey(
                icon: Icons.emoji_emotions_outlined,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _keyboardMode = 3);
                },
                flex: 10,
                height: keyHeight,
              ),
              
              // Spacebar
              Expanded(
                flex: 50,
                child: _buildSpaceKey(keyHeight),
              ),
              
              // Period
              _buildCharKey('.', keyHeight, flex: 10),
              
              // Enter Key
              _buildSpecialKey(
                icon: Icons.keyboard_return,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  widget.onEnter();
                },
                isPrimary: true,
                flex: 15,
                height: keyHeight,
              ),
            ],
          ),
          
          // Symbols toggle row (when in number mode)
          if (_keyboardMode != 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildModeChip('123', _keyboardMode == 1, () {
                  setState(() => _keyboardMode = 1);
                }),
                const SizedBox(width: 12),
                _buildModeChip('#+=', _keyboardMode == 2, () {
                  setState(() => _keyboardMode = 2);
                }),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmojiKeyboard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Container(
      height: 250, // Fixed height for emoji area
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      color: scheme.surfaceContainerHighest,
      child: Column(
        children: [
          // Emoji Toolbar
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.keyboard),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _keyboardMode = 0);
                },
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.backspace_outlined),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  widget.onBackspace();
                },
              ),
            ],
          ),
          
          // Emoji Grid
          Expanded(
            child: GridView.builder(
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                childAspectRatio: 1.0,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: _commonEmojis.length,
              itemBuilder: (context, index) {
                final emoji = _commonEmojis[index];
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onKeyTap(emoji);
                  },
                  child: Center(
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ... rest of helper methods ...


  Widget _buildKey(String key, double height, {int flex = 10}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: _KeyButton(
          label: widget.isUppercase && _keyboardMode == 0 ? key.toUpperCase() : key,
          height: height,
          onTapDown: (details) => _onKeyDown(key, details.globalPosition),
          onTapUp: () => _onKeyUp(key),
          onTapCancel: _removeOverlay,
          longPressChars: _keyboardMode == 0 ? _longPressChars[key.toLowerCase()] : null,
          onLongPressChar: (char) {
            _removeOverlay();
            HapticFeedback.mediumImpact();
            widget.onKeyTap(char);
          },
        ),
      ),
    );
  }

  Widget _buildCharKey(String char, double height, {int flex = 10}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: _KeyButton(
          label: char,
          height: height,
          onTapDown: (details) => _onKeyDown(char, details.globalPosition),
          onTapUp: () {
            _removeOverlay();
            HapticFeedback.selectionClick();
            widget.onKeyTap(char);
          },
          onTapCancel: _removeOverlay,
        ),
      ),
    );
  }

  Widget _buildSpaceKey(double height) {
    final scheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onKeyTap(' ');
      },
      onDoubleTap: () {
        // Double tap space for period + space
        HapticFeedback.mediumImpact();
        widget.onKeyTap('. ');
      },
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            'space',
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey({
    IconData? icon,
    String? label,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    int flex = 15,
    required double height,
    bool isPrimary = false,
    bool isActive = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: isPrimary 
              ? scheme.primary 
              : isActive 
                  ? scheme.primaryContainer 
                  : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(8),
            child: Center(
              child: icon != null
                  ? Icon(
                      icon,
                      size: 22,
                      color: isPrimary 
                          ? scheme.onPrimary 
                          : isActive 
                              ? scheme.primary 
                              : scheme.onSurface,
                    )
                  : Text(
                      label ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isPrimary 
                            ? scheme.onPrimary 
                            : scheme.onSurface,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeChip(String label, bool isActive, VoidCallback onTap) {
    final scheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Individual key button with press animation and long-press support
class _KeyButton extends StatefulWidget {
  final String label;
  final double height;
  final void Function(TapDownDetails) onTapDown;
  final VoidCallback onTapUp;
  final VoidCallback onTapCancel;
  final List<String>? longPressChars;
  final ValueChanged<String>? onLongPressChar;

  const _KeyButton({
    required this.label,
    required this.height,
    required this.onTapDown,
    required this.onTapUp,
    required this.onTapCancel,
    this.longPressChars,
    this.onLongPressChar,
  });

  @override
  State<_KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<_KeyButton> {
  bool _isPressed = false;
  OverlayEntry? _longPressOverlay;

  void _showLongPressOptions(BuildContext context, Offset globalPosition) {
    if (widget.longPressChars == null || widget.longPressChars!.isEmpty) return;
    
    _longPressOverlay?.remove();
    
    final overlay = Overlay.of(context);
    _longPressOverlay = OverlayEntry(
      builder: (context) => _LongPressCharSelector(
        chars: widget.longPressChars!,
        position: globalPosition,
        onSelect: (char) {
          _longPressOverlay?.remove();
          _longPressOverlay = null;
          widget.onLongPressChar?.call(char);
        },
        onDismiss: () {
          _longPressOverlay?.remove();
          _longPressOverlay = null;
        },
      ),
    );
    
    overlay.insert(_longPressOverlay!);
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _longPressOverlay?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTapDown: (details) {
        setState(() => _isPressed = true);
        widget.onTapDown(details);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTapUp();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        widget.onTapCancel();
      },
      onLongPressStart: (details) {
        _showLongPressOptions(context, details.globalPosition);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        height: widget.height,
        decoration: BoxDecoration(
          color: _isPressed ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isPressed ? null : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: _isPressed ? scheme.onPrimaryContainer : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Long press character selector overlay
class _LongPressCharSelector extends StatelessWidget {
  final List<String> chars;
  final Offset position;
  final ValueChanged<String> onSelect;
  final VoidCallback onDismiss;

  const _LongPressCharSelector({
    required this.chars,
    required this.position,
    required this.onSelect,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = chars.length * 40.0;
    
    return Stack(
      children: [
        // Dismiss area
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            behavior: HitTestBehavior.opaque,
            child: Container(color: Colors.transparent),
          ),
        ),
        // Selector
        Positioned(
          left: position.dx - width / 2,
          top: position.dy - 80,
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: chars.map((char) => GestureDetector(
                  onTap: () => onSelect(char),
                  child: Container(
                    width: 40,
                    height: 50,
                    alignment: Alignment.center,
                    child: Text(
                      char,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                )).toList(),
              ),
            ).animate().scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: 150.ms,
              curve: Curves.easeOut,
            ),
          ),
        ),
      ],
    );
  }
}
