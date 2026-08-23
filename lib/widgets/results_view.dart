import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';
import 'stat_card.dart';

class ResultsView extends StatelessWidget {
  final double wpm;
  final double accuracy;
  final int elapsedSeconds;
  final int completedWords;
  final int incompleteWords;
  final int mistakes;
  final String currentPlayerName;
  final List<LeaderboardEntry> leaderboard;

  const ResultsView({
    super.key,
    required this.wpm,
    required this.accuracy,
    required this.elapsedSeconds,
    required this.completedWords,
    required this.incompleteWords,
    required this.mistakes,
    this.currentPlayerName = '',
    this.leaderboard = const [],
  });

  @override
  Widget build(BuildContext context) {
    final currentScore = wpm.round();
    final rankedEntries = <LeaderboardEntry>[
      ...leaderboard,
      if (currentPlayerName.isNotEmpty)
        LeaderboardEntry(name: currentPlayerName, score: currentScore),
    ]..sort((a, b) => b.score.compareTo(a.score));

    final displayLeaderboard = rankedEntries.toList();

    if (displayLeaderboard.isEmpty) {
      displayLeaderboard.addAll([
        const LeaderboardEntry(name: 'LUK', score: 118),
        const LeaderboardEntry(name: 'RYU', score: 104),
        const LeaderboardEntry(name: 'NIA', score: 96),
        LeaderboardEntry(name: currentPlayerName.isNotEmpty ? currentPlayerName : 'XYZ', score: currentScore),
      ]);
      displayLeaderboard.sort((a, b) => b.score.compareTo(a.score));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.8,
                children: [
                  StatCard(
                    label: 'WPM',
                    value: wpm.toStringAsFixed(0),
                    isLarge: true,
                    delayMs: 50,
                  ),
                  StatCard(
                    label: 'ACC',
                    value: '${accuracy.toStringAsFixed(0)}%',
                    isLarge: true,
                    delayMs: 100,
                  ),
                  StatCard(
                    label: 'Time',
                    value: '${elapsedSeconds}s',
                    delayMs: 150,
                  ),
                  StatCard(
                    label: 'Completed',
                    value: completedWords.toString(),
                    delayMs: 200,
                  ),
                  StatCard(
                    label: 'Incomplete',
                    value: incompleteWords.toString(),
                    delayMs: 250,
                  ),
                  StatCard(
                    label: 'Mistakes',
                    value: mistakes.toString(),
                    delayMs: 300,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2E31),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOP SPEEDS',
                      style: TextStyle(
                        color: Color(0xFF646669),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...displayLeaderboard.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final isCurrent = currentPlayerName.isNotEmpty && item.name == currentPlayerName;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFF547A95).withOpacity(0.12) : Colors.white.withOpacity(0.02),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent ? const Color(0xFF547A95) : Colors.white.withOpacity(0.05),
                            width: isCurrent ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                color: Color(0xFF646669),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.name,
                                style: TextStyle(
                                  color: isCurrent ? const Color(0xFF547A95) : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${item.score} WPM',
                              style: TextStyle(
                                color: isCurrent ? const Color(0xFF547A95) : const Color(0xFFD1D0C5),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

