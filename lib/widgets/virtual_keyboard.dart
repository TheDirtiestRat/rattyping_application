import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VirtualKeyboard extends StatefulWidget {
  final String? nextChar;

  const VirtualKeyboard({super.key, this.nextChar});

  @override
  State<VirtualKeyboard> createState() => _VirtualKeyboardState();
}

class _VirtualKeyboardState extends State<VirtualKeyboard> {
  final Set<PhysicalKeyboardKey> _pressedKeys = {};

  static const Color keyBg = Color(0xFF2C2E31);
  static const Color keyText = Color(0xFF646669);
  static const Color activeBg = Color(0xFF547A95);
  static const Color activeText = Color(0xFF2C2E31);
  static const Color targetBorder = Color(0xFF547A95);
  static const Color targetBg = Color(0xFF383A3F);

  static final Map<String, PhysicalKeyboardKey> _charToKeyMap = {
    // Letters
    'a': PhysicalKeyboardKey.keyA,
    'b': PhysicalKeyboardKey.keyB,
    'c': PhysicalKeyboardKey.keyC,
    'd': PhysicalKeyboardKey.keyD,
    'e': PhysicalKeyboardKey.keyE,
    'f': PhysicalKeyboardKey.keyF,
    'g': PhysicalKeyboardKey.keyG,
    'h': PhysicalKeyboardKey.keyH,
    'i': PhysicalKeyboardKey.keyI,
    'j': PhysicalKeyboardKey.keyJ,
    'k': PhysicalKeyboardKey.keyK,
    'l': PhysicalKeyboardKey.keyL,
    'm': PhysicalKeyboardKey.keyM,
    'n': PhysicalKeyboardKey.keyN,
    'o': PhysicalKeyboardKey.keyO,
    'p': PhysicalKeyboardKey.keyP,
    'q': PhysicalKeyboardKey.keyQ,
    'r': PhysicalKeyboardKey.keyR,
    's': PhysicalKeyboardKey.keyS,
    't': PhysicalKeyboardKey.keyT,
    'u': PhysicalKeyboardKey.keyU,
    'v': PhysicalKeyboardKey.keyV,
    'w': PhysicalKeyboardKey.keyW,
    'x': PhysicalKeyboardKey.keyX,
    'y': PhysicalKeyboardKey.keyY,
    'z': PhysicalKeyboardKey.keyZ,

    // Digits & Shift Symbols
    '1': PhysicalKeyboardKey.digit1, '!': PhysicalKeyboardKey.digit1,
    '2': PhysicalKeyboardKey.digit2, '@': PhysicalKeyboardKey.digit2,
    '3': PhysicalKeyboardKey.digit3, '#': PhysicalKeyboardKey.digit3,
    '4': PhysicalKeyboardKey.digit4, '\$': PhysicalKeyboardKey.digit4,
    '5': PhysicalKeyboardKey.digit5, '%': PhysicalKeyboardKey.digit5,
    '6': PhysicalKeyboardKey.digit6, '^': PhysicalKeyboardKey.digit6,
    '7': PhysicalKeyboardKey.digit7, '&': PhysicalKeyboardKey.digit7,
    '8': PhysicalKeyboardKey.digit8, '*': PhysicalKeyboardKey.digit8,
    '9': PhysicalKeyboardKey.digit9, '(': PhysicalKeyboardKey.digit9,
    '0': PhysicalKeyboardKey.digit0, ')': PhysicalKeyboardKey.digit0,

    // Punctuation
    '-': PhysicalKeyboardKey.minus, '_': PhysicalKeyboardKey.minus,
    '=': PhysicalKeyboardKey.equal, '+': PhysicalKeyboardKey.equal,
    '[': PhysicalKeyboardKey.bracketLeft, '{': PhysicalKeyboardKey.bracketLeft,
    ']': PhysicalKeyboardKey.bracketRight, '}': PhysicalKeyboardKey.bracketRight,
    '\\': PhysicalKeyboardKey.backslash, '|': PhysicalKeyboardKey.backslash,
    ';': PhysicalKeyboardKey.semicolon, ':': PhysicalKeyboardKey.semicolon,
    "'": PhysicalKeyboardKey.quote, '"': PhysicalKeyboardKey.quote,
    ',': PhysicalKeyboardKey.comma, '<': PhysicalKeyboardKey.comma,
    '.': PhysicalKeyboardKey.period, '>': PhysicalKeyboardKey.period,
    '/': PhysicalKeyboardKey.slash, '?': PhysicalKeyboardKey.slash,
    '`': PhysicalKeyboardKey.backquote, '~': PhysicalKeyboardKey.backquote,
    ' ': PhysicalKeyboardKey.space,
  };

  

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  PhysicalKeyboardKey? _getPhysicalKeyForChar(String? char) {
    if (char == null || char.isEmpty) return null;
    return _charToKeyMap[char.toLowerCase()];
  }

  bool _isShiftRequired(String? char) {
    if (char == null || char.length != 1) return false;
    return RegExp(r'^[A-Z]$').hasMatch(char) ||
        '~!@#\$%^&*()_+{}|:"<>?'.contains(char);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    setState(() {
      if (event is KeyDownEvent) {
        _pressedKeys.add(event.physicalKey);
      } else if (event is KeyUpEvent) {
        _pressedKeys.remove(event.physicalKey);
      }
    });
    return false;
  }

  // Maps any character to its corresponding PhysicalKeyboardKey
  // PhysicalKeyboardKey? _getPhysicalKeyForChar(String? char) {
  //   if (char == null || char.isEmpty) return null;

  //   final c = char.toLowerCase();
  //   if (c == ' ') return PhysicalKeyboardKey.space;

  //   // Letters a-z
  //   if (RegExp(r'^[a-z]$').hasMatch(c)) {
  //     final code = c.codeUnitAt(0) - 'a'.codeUnitAt(0);
  //     return PhysicalKeyboardKey.values.firstWhere(
  //       (k) => k.debugName == 'Key ${c.toUpperCase()}',
  //       orElse: () => PhysicalKeyboardKey.keyA,
  //     );
  //   }

  //   // Numbers & Shifted Symbols
  //   switch (char) {
  //     case '1': case '!': return PhysicalKeyboardKey.digit1;
  //     case '2': case '@': return PhysicalKeyboardKey.digit2;
  //     case '3': case '#': return PhysicalKeyboardKey.digit3;
  //     case '4': case '\$': return PhysicalKeyboardKey.digit4;
  //     case '5': case '%': return PhysicalKeyboardKey.digit5;
  //     case '6': case '^': return PhysicalKeyboardKey.digit6;
  //     case '7': case '&': return PhysicalKeyboardKey.digit7;
  //     case '8': case '*': return PhysicalKeyboardKey.digit8;
  //     case '9': case '(': return PhysicalKeyboardKey.digit9;
  //     case '0': case ')': return PhysicalKeyboardKey.digit0;
  //     case '-': case '_': return PhysicalKeyboardKey.minus;
  //     case '=': case '+': return PhysicalKeyboardKey.equal;
  //     case '[': case '{': return PhysicalKeyboardKey.bracketLeft;
  //     case ']': case '}': return PhysicalKeyboardKey.bracketRight;
  //     case '\\': case '|': return PhysicalKeyboardKey.backslash;
  //     case ';': case ':': return PhysicalKeyboardKey.semicolon;
  //     case "'": case '"': return PhysicalKeyboardKey.quote;
  //     case ',': case '<': return PhysicalKeyboardKey.comma;
  //     case '.': case '>': return PhysicalKeyboardKey.period;
  //     case '/': case '?': return PhysicalKeyboardKey.slash;
  //     case '`': case '~': return PhysicalKeyboardKey.backquote;
  //     default: return null;
  //   }
  // }

  // bool _isShiftRequired(String? char) {
  //   if (char == null || char.length != 1) return false;
  //   return RegExp(r'^[A-Z]$').hasMatch(char) ||
  //       '~!@#\$%^&*()_+{}|:"<>?'.contains(char);
  // }

  @override
  Widget build(BuildContext context) {
    final targetKey = _getPhysicalKeyForChar(widget.nextChar);
    final requiresShift = _isShiftRequired(widget.nextChar);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1: Numbers & Backspace
        _buildRow([
          _KeySpec('~', PhysicalKeyboardKey.backquote),
          _KeySpec('1', PhysicalKeyboardKey.digit1),
          _KeySpec('2', PhysicalKeyboardKey.digit2),
          _KeySpec('3', PhysicalKeyboardKey.digit3),
          _KeySpec('4', PhysicalKeyboardKey.digit4),
          _KeySpec('5', PhysicalKeyboardKey.digit5),
          _KeySpec('6', PhysicalKeyboardKey.digit6),
          _KeySpec('7', PhysicalKeyboardKey.digit7),
          _KeySpec('8', PhysicalKeyboardKey.digit8),
          _KeySpec('9', PhysicalKeyboardKey.digit9),
          _KeySpec('0', PhysicalKeyboardKey.digit0),
          _KeySpec('-', PhysicalKeyboardKey.minus),
          _KeySpec('=', PhysicalKeyboardKey.equal),
          _KeySpec('backspace', PhysicalKeyboardKey.backspace, flex: 2.0),
        ], targetKey, requiresShift),
        const SizedBox(height: 6),
        // Row 2: Tab & QWERTY
        _buildRow([
          _KeySpec('tab', PhysicalKeyboardKey.tab, flex: 1.5),
          _KeySpec('Q', PhysicalKeyboardKey.keyQ),
          _KeySpec('W', PhysicalKeyboardKey.keyW),
          _KeySpec('E', PhysicalKeyboardKey.keyE),
          _KeySpec('R', PhysicalKeyboardKey.keyR),
          _KeySpec('T', PhysicalKeyboardKey.keyT),
          _KeySpec('Y', PhysicalKeyboardKey.keyY),
          _KeySpec('U', PhysicalKeyboardKey.keyU),
          _KeySpec('I', PhysicalKeyboardKey.keyI),
          _KeySpec('O', PhysicalKeyboardKey.keyO),
          _KeySpec('P', PhysicalKeyboardKey.keyP),
          _KeySpec('[', PhysicalKeyboardKey.bracketLeft),
          _KeySpec(']', PhysicalKeyboardKey.bracketRight),
          _KeySpec('\\', PhysicalKeyboardKey.backslash, flex: 1.5),
        ], targetKey, requiresShift),
        const SizedBox(height: 6),
        // Row 3: Home Row & Enter
        _buildRow([
          _KeySpec('caps', PhysicalKeyboardKey.capsLock, flex: 1.75),
          _KeySpec('A', PhysicalKeyboardKey.keyA),
          _KeySpec('S', PhysicalKeyboardKey.keyS),
          _KeySpec('D', PhysicalKeyboardKey.keyD),
          _KeySpec('F', PhysicalKeyboardKey.keyF),
          _KeySpec('G', PhysicalKeyboardKey.keyG),
          _KeySpec('H', PhysicalKeyboardKey.keyH),
          _KeySpec('J', PhysicalKeyboardKey.keyJ),
          _KeySpec('K', PhysicalKeyboardKey.keyK),
          _KeySpec('L', PhysicalKeyboardKey.keyL),
          _KeySpec(';', PhysicalKeyboardKey.semicolon),
          _KeySpec("'", PhysicalKeyboardKey.quote),
          _KeySpec('enter', {PhysicalKeyboardKey.enter, PhysicalKeyboardKey.numpadEnter}, flex: 2.25),
        ], targetKey, requiresShift),
        const SizedBox(height: 6),
        // Row 4: Shift Row
        _buildRow([
          _KeySpec('shift', PhysicalKeyboardKey.shiftLeft, flex: 2.25),
          _KeySpec('Z', PhysicalKeyboardKey.keyZ),
          _KeySpec('X', PhysicalKeyboardKey.keyX),
          _KeySpec('C', PhysicalKeyboardKey.keyC),
          _KeySpec('V', PhysicalKeyboardKey.keyV),
          _KeySpec('B', PhysicalKeyboardKey.keyB),
          _KeySpec('N', PhysicalKeyboardKey.keyN),
          _KeySpec('M', PhysicalKeyboardKey.keyM),
          _KeySpec(',', PhysicalKeyboardKey.comma),
          _KeySpec('.', PhysicalKeyboardKey.period),
          _KeySpec('/', PhysicalKeyboardKey.slash),
          _KeySpec('shift', PhysicalKeyboardKey.shiftRight, flex: 2.75),
        ], targetKey, requiresShift),
        const SizedBox(height: 6),
        // Row 5: Space & Modifiers
        _buildRow([
          _KeySpec('ctrl', PhysicalKeyboardKey.controlLeft, flex: 1.5),
          _KeySpec('alt', PhysicalKeyboardKey.altLeft, flex: 1.25),
          _KeySpec('space', PhysicalKeyboardKey.space, flex: 9.5),
          _KeySpec('alt', PhysicalKeyboardKey.altRight, flex: 1.25),
          _KeySpec('ctrl', PhysicalKeyboardKey.controlRight, flex: 1.5),
        ], targetKey, requiresShift),
      ],
    );
  }

  Widget _buildRow(List<_KeySpec> keys, PhysicalKeyboardKey? targetKey, bool requiresShift) {
    return Row(
      children: keys.map((keySpec) {
        final isPressed = keySpec.keys.any((k) => _pressedKeys.contains(k));
        final isTarget = targetKey != null && keySpec.keys.contains(targetKey);
        final isTargetShift = requiresShift &&
            keySpec.keys.any((k) => k == PhysicalKeyboardKey.shiftLeft || k == PhysicalKeyboardKey.shiftRight);

        final shouldHighlightTarget = isTarget || isTargetShift;

        return Expanded(
          flex: (keySpec.flex * 100).toInt(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 60),
              height: 44,
              decoration: BoxDecoration(
                color: isPressed
                    ? activeBg
                    : (shouldHighlightTarget ? targetBg : keyBg),
                borderRadius: BorderRadius.circular(6),
                border: shouldHighlightTarget && !isPressed
                    ? Border.all(color: targetBorder, width: 1.5)
                    : null,
              ),
              child: Center(
                child: Text(
                  keySpec.label,
                  style: TextStyle(
                    color: isPressed
                        ? activeText
                        : (shouldHighlightTarget ? targetBorder : keyText),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _KeySpec {
  final String label;
  final Set<PhysicalKeyboardKey> keys;
  final double flex;

  _KeySpec(this.label, dynamic keyOrKeys, {this.flex = 1.0})
      : keys = keyOrKeys is PhysicalKeyboardKey
            ? {keyOrKeys}
            : (keyOrKeys as Set<PhysicalKeyboardKey>);
}