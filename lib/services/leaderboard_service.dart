import 'dart:math';

class LeaderboardEntry {
  final String name;
  final int score;

  const LeaderboardEntry({
    required this.name,
    required this.score,
  });
}

class LeaderboardService {
  static const String _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  final List<LeaderboardEntry> _entries = [];
  final Random _random = Random();

  void clear() {
    _entries.clear();
  }

  String generateRandomAlias() {
    String alias;
    do {
      final buffer = StringBuffer();
      for (int i = 0; i < 3; i++) {
        buffer.write(_letters[_random.nextInt(_letters.length)]);
      }
      alias = buffer.toString();
    } while (_entries.any((entry) => entry.name.toUpperCase() == alias.toUpperCase()));

    return alias;
  }

  Future<void> load() async {
    _entries.clear();
  }

  Future<void> recordAttempt(int score, {String? alias}) async {
    final trimmedScore = score < 0 ? 0 : score;
    String entryAlias = alias ?? generateRandomAlias();

    while (_entries.any((entry) => entry.name.toUpperCase() == entryAlias.toUpperCase())) {
      entryAlias = generateRandomAlias();
    }

    _entries.add(
      LeaderboardEntry(name: entryAlias, score: trimmedScore),
    );
    _entries.sort((a, b) => b.score.compareTo(a.score));
  }

  List<LeaderboardEntry> getTopScores({int? limit}) {
    final sorted = [..._entries]..sort((a, b) => b.score.compareTo(a.score));
    if (limit == null || limit <= 0) {
      return sorted;
    }
    return sorted.take(limit).toList();
  }
}
