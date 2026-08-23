import 'package:flutter/material.dart';

class TypingDisplayHorizontal extends StatefulWidget {
  final String targetText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final double fontSize;
  final double fadeWidth;

  static const Color yellowAccent = Color(0xFF547A95);
  static const Color textUntyped = Color(0xFF646669);
  static const Color textCorrect = Color(0xFFD1D0C5);
  static const Color textError = Color(0xFFCA4754);

  const TypingDisplayHorizontal({
    super.key,
    required this.targetText,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.fontSize = 36.0,
    this.fadeWidth = 60.0,
  });

  @override
  State<TypingDisplayHorizontal> createState() => _TypingDisplayHorizontalState();
}

class _TypingDisplayHorizontalState extends State<TypingDisplayHorizontal> {
  final ScrollController _scrollController = ScrollController();
  double _viewportWidth = 0;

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

  // 1. Calculate X-position of active character and center it
  void _scrollToCaret() {
    if (!mounted || _viewportWidth == 0 || !_scrollController.hasClients) return;

    final typedLength = widget.controller.text.length.clamp(0, widget.targetText.length);

    // Measure horizontal text layout without line wrapping
    final tp = TextPainter(
      text: TextSpan(
        text: widget.targetText,
        style: TextStyle(
          fontSize: widget.fontSize,
          fontFamily: 'Courier',
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    tp.layout(maxWidth: double.infinity); // Unlimited width for single-line measurement

    // Find exact X-coordinate of current cursor position
    final caretOffset = tp.getOffsetForCaret(
      TextPosition(offset: typedLength),
      Rect.zero,
    );

    // Keep active cursor centered horizontally
    final targetScroll = (caretOffset.dx - (_viewportWidth / 2))
        .clamp(0.0, _scrollController.position.maxScrollExtent);

    _scrollController.animateTo(
      targetScroll,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportWidth = constraints.maxWidth;

        return Stack(
          alignment: Alignment.center,
          children: [
            // Hidden input
            Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                autofocus: true,
                maxLines: 1,
                onChanged: widget.onChanged,
              ),
            ),
            // Masked horizontal scroll container
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.transparent,
                    Colors.black,
                    Colors.black,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.1, 0.9, 1.0], // Fade left and right 10% edges
                ).createShader(bounds);
              },
              blendMode: BlendMode.dstIn,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: _viewportWidth / 2),
                  child: RichText(
                    softWrap: false, // Prevent wrapping to new lines
                    text: TextSpan(
                      children: List.generate(widget.targetText.length, (index) {
                        final typed = widget.controller.text;
                        Color color = TypingDisplayHorizontal.textUntyped;
                        TextDecoration decoration = TextDecoration.none;

                        if (index < typed.length) {
                          color = typed[index] == widget.targetText[index]
                              ? TypingDisplayHorizontal.textCorrect
                              : TypingDisplayHorizontal.textError;
                        } else if (index == typed.length) {
                          color = TypingDisplayHorizontal.yellowAccent;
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
                            decorationColor: TypingDisplayHorizontal.yellowAccent,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}