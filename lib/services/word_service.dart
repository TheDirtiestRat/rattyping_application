import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class WordService {
  Map<String, List<String>> _wordPools = {};
  bool _isLoaded = false;

  // Fallback words if JSON fails to load
  static const List<String> _fallbackWords = [
    'the', 'quick', 'brown', 'fox', 'jumps', 'over', 'lazy', 'dog',
    'flutter', 'desktop', 'keyboard', 'typing', 'speed', 'accuracy'
  ];

  // Load word sets from assets
  Future<void> init() async {
    if (_isLoaded) return;
    try {
      final String jsonString = await rootBundle.loadString('assets/data/words.json');
      final Map<String, dynamic> decoded = jsonDecode(jsonString);

      _wordPools = decoded.map(
        (key, value) => MapEntry(key, List<String>.from(value)),
      );
      _isLoaded = true;
    } catch (e) {
      _wordPools = {'english_common': _fallbackWords};
    }
  }

  // Generate dynamic sentence with N random words from a given category
  String getRandomSentence(int wordCount, {String category = 'english_common'}) {
    final pool = _wordPools[category] ?? _fallbackWords;
    final Random random = Random();
    
    final List<String> selected = List.generate(
      wordCount,
      (_) => pool[random.nextInt(pool.length)],
    );

    return selected.join(' ');
  }

  List<String> get categories => _wordPools.keys.toList();
}