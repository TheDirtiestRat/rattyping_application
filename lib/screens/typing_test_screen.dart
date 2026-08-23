import 'dart:async';
import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';
import '../services/sound_service.dart';
import '../widgets/header_controls.dart';
import '../widgets/results_view.dart';
import '../widgets/typing_display.dart';
import '../widgets/virtual_keyboard.dart';
import '../services/word_service.dart';

class TypingTestScreen extends StatefulWidget {
  final int initialTime;
  final String selectedCategory;
  final double maxWidth;

  const TypingTestScreen({
    super.key,
    this.initialTime = 30,
    this.selectedCategory = 'english_common',
    this.maxWidth = 1000.0,
  });

  @override
  State<TypingTestScreen> createState() => _TypingTestScreenState();
}

class _TypingTestScreenState extends State<TypingTestScreen> {
  final WordService _wordService = WordService();
  final LeaderboardService _leaderboardService = LeaderboardService();
  bool _isLoading = true;
  late String _targetText;
  String _currentAttemptAlias = '';

  final SoundService _soundService = SoundService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  int _timeLeft = 30;
  Timer? _timer;
  bool _isStarted = false;
  bool _isFinished = false;

  int _correctChars = 0;
  int _totalTypedChars = 0;
  int _lastLength = 0;

  @override
  void initState() {
    super.initState();
    _loadWordService();
    _loadLeaderboard();
  }

  Future<void> _loadWordService() async {
    await _wordService.init();
    setState(() {
      _isLoading = false;
      _resetTest();
    });
  }

  Future<void> _loadLeaderboard() async {
    await _leaderboardService.load();
    if (mounted) {
      setState(() {});
    }
  }

  void _startTimer() {
    _isStarted = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 1) {
        setState(() => _timeLeft--);
      } else {
        _finishTest();
      }
    });
  }

  Future<void> _finishTest() async {
    _timer?.cancel();
    _currentAttemptAlias = _leaderboardService.generateRandomAlias();
    final finalWpm = _wpm.round();
    await _leaderboardService.recordAttempt(finalWpm, alias: _currentAttemptAlias);
    if (!mounted) return;
    setState(() {
      _timeLeft = 0;
      _isFinished = true;
    });
  }

  void _onTyped(String value) {
    if (_isFinished) return;

    final maxLength = _targetText.length;
    if (value.length > maxLength) {
      value = value.substring(0, maxLength);
      if (_controller.text != value) {
        _controller.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
          composing: TextRange.empty,
        );
      }
    }

    if (!_isStarted && value.isNotEmpty) _startTimer();

    if (value.length > _lastLength) {
      try {
        _soundService.playKeyClick(isSpace: value.endsWith(' '));
      } catch (_) {}
    }
    _lastLength = value.length;

    int correct = 0;
    for (int i = 0; i < value.length && i < _targetText.length; i++) {
      if (value[i] == _targetText[i]) correct++;
    }

    setState(() {
      _correctChars = correct;
      _totalTypedChars = value.length;
    });

    if (value.length >= _targetText.length) _finishTest();
  }

  double get _accuracy {
    return _totalTypedChars == 0 ? 0 : (_correctChars / _totalTypedChars) * 100;
  }

  double get _wpm {
    final minutes = (widget.initialTime - _timeLeft) / 60.0;
    return minutes == 0 ? 0 : (_correctChars / 5) / minutes;
  }

  int get _completedWords {
    final words = _targetText.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final typedWords = _controller.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return typedWords.length.clamp(0, words.length);
  }

  int get _incompleteWords {
    final words = _targetText.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return (words.length - _completedWords).clamp(0, words.length);
  }

  int get _mistakes => _totalTypedChars - _correctChars;

  // Derive upcoming character to highlight on the virtual keyboard
  String? get _nextChar {
    if (_isFinished || _controller.text.length >= _targetText.length) return null;
    return _targetText[_controller.text.length];
  }

  @override
  void dispose() {
    _timer?.cancel();
    _soundService.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TypingTestScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Automatically reset test when duration or category settings change
    if (oldWidget.initialTime != widget.initialTime ||
        oldWidget.selectedCategory != widget.selectedCategory) {
      _resetTest();
    }
  }

  void _resetTest() {
    _timer?.cancel();
    setState(() {
      _targetText = _wordService.getRandomSentence(
        60,
        category: widget.selectedCategory,
      );
      _controller.clear();
      _timeLeft = widget.initialTime;
      _isStarted = false;
      _isFinished = false;
      _correctChars = 0;
      _totalTypedChars = 0;
      _lastLength = 0;
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: GestureDetector(
        onTap: () => _focusNode.requestFocus(),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HeaderControls(timeLeft: _timeLeft),
                  const SizedBox(height: 30),
                  Expanded(
                    child: Center(
                      child: _isFinished
                          ? ResultsView(
                              wpm: _wpm,
                              accuracy: _accuracy,
                              elapsedSeconds: widget.initialTime - _timeLeft,
                              completedWords: _completedWords,
                              incompleteWords: _incompleteWords,
                              mistakes: _mistakes,
                              currentPlayerName: _currentAttemptAlias,
                              leaderboard: _leaderboardService.getTopScores(),
                            )
                          : TypingDisplay(
                              targetText: _targetText,
                              controller: _controller,
                              focusNode: _focusNode,
                              onChanged: _onTyped,
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Virtual Keyboard section with next key highlight
                  if (!_isFinished) ...[
                    VirtualKeyboard(nextChar: _nextChar),
                    const SizedBox(height: 20),
                  ],
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Color(0xFF646669), size: 28),
                    onPressed: _resetTest,
                    tooltip: 'Restart Test',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}