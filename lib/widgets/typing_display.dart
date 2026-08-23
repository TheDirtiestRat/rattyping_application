import 'package:flutter/material.dart';
import 'gradient_fade_scroll.dart';

class TypingDisplay extends StatefulWidget {
  final String targetText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final double fontSize;
  final double maxHeight; // Height limit for visible typing box

  static const Color yellowAccent = Color(0xFF547A95);
  static const Color textUntyped = Color(0xFF646669);
  static const Color textCorrect = Color(0xFFD1D0C5);
  static const Color textError = Color(0xFFCA4754);

  const TypingDisplay({
    super.key,
    required this.targetText,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.fontSize = 34.0,
    this.maxHeight = 160.0, // Fits roughly 3 lines at 34px
  });

  @override
  State<TypingDisplay> createState() => _TypingDisplayState();
}

class _TypingDisplayState extends State<TypingDisplay> {
  final ScrollController _scrollController = ScrollController();
  double _lastMaxWidth = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_scrollToCaret);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_scrollToCaret);
    _scrollController.dispose();
    super.dispose();
  }

  // 1. Calculate active character Y-offset and scroll smoothly
  void _scrollToCaret() {
    if (!mounted || _lastMaxWidth == 0 || !_scrollController.hasClients) return;

    final typedLength = widget.controller.text.length.clamp(0, widget.targetText.length);

    // Measure paragraph layout to get exact position of active character
    final tp = TextPainter(
      text: TextSpan(
        text: widget.targetText,
        style: TextStyle(
          fontSize: widget.fontSize,
          fontFamily: 'Courier',
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    tp.layout(maxWidth: _lastMaxWidth);

    // Get Y coordinates for current typed position
    final caretOffset = tp.getOffsetForCaret(
      TextPosition(offset: typedLength),
      Rect.zero,
    );

    // Center active line in visible viewport
    final targetScroll = (caretOffset.dy - (widget.maxHeight / 3))
        .clamp(0.0, _scrollController.position.maxScrollExtent);

    _scrollController.animateTo(
      targetScroll,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _lastMaxWidth = constraints.maxWidth;

        return Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                autofocus: true,
                maxLines: null,
                onChanged: widget.onChanged,
              ),
            ),
            // 2. Bound visible area and enable scroll
            // 
            SizedBox(
              height: widget.maxHeight,
              child: GradientFadeScrollView(
                fadeDepth: 0.2, // 20% fade depth
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const NeverScrollableScrollPhysics(),
                  child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: List.generate(widget.targetText.length, (index) {
                      final typed = widget.controller.text;
                      Color color = TypingDisplay.textUntyped;
                      TextDecoration decoration = TextDecoration.none;

                      if (index < typed.length) {
                        color = typed[index] == widget.targetText[index]
                            ? TypingDisplay.textCorrect
                            : TypingDisplay.textError;
                      } else if (index == typed.length) {
                        color = TypingDisplay.yellowAccent;
                        decoration = TextDecoration.underline;
                      }

                      return TextSpan(
                        text: widget.targetText[index],
                        style: TextStyle(
                          color: color,
                          fontSize: widget.fontSize,
                          fontFamily: 'Courier',
                          fontWeight: FontWeight.w500,
                          decoration: decoration,
                          decorationColor: TypingDisplay.yellowAccent,
                        ),
                      );
                    }),
                  ),
                ),
                ),
                // controller: _scrollController,
                // physics: const NeverScrollableScrollPhysics(), // Managed via auto-scroll
                
              ),
            ),
          ],
        );
      },
    );
  }
}