import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final List<AudioPlayer> _pool = List.generate(5, (_) => AudioPlayer());
  int _poolIndex = 0;

  SoundService() {
    for (var player in _pool) {
      player.setPlayerMode(PlayerMode.lowLatency);
    }
  }

  void playKeyClick({bool isSpace = false}) {
    try {
      final player = _pool[_poolIndex];
      _poolIndex = (_poolIndex + 1) % _pool.length;

      final assetPath = isSpace ? 'sounds/keyboard_1.wav' : 'sounds/keyboard_2.wav';
      player.stop();
      player.play(AssetSource(assetPath));
    } catch (_) {
      // Audio failures must never block typing progress.
    }
  }

  void dispose() {
    for (var player in _pool) {
      player.dispose();
    }
  }
}