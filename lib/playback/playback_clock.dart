import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// A part of the song to repeat.
typedef LoopRange = ({int startMs, int endMs});

/// Where a song is up to. The lyric player only knows this interface, so a
/// real audio player can replace [SilentClock] without changing it.
abstract interface class PlaybackClock {
  ValueListenable<int> get positionMs;
  ValueListenable<bool> get isPlaying;
  ValueListenable<double> get speed;
  int get durationMs;

  void play();
  void pause();
  void seek(int ms);
  void setSpeed(double value);

  /// Repeats [range] until this is called with null.
  void setLoop(LoopRange? range);
  void dispose();
}

/// Keeps time without playing any sound.
class SilentClock implements PlaybackClock {
  SilentClock({required this.durationMs}) {
    _ticker = Ticker(_onTick);
  }

  @override
  final int durationMs;

  @override
  final ValueNotifier<int> positionMs = ValueNotifier(0);

  @override
  final ValueNotifier<bool> isPlaying = ValueNotifier(false);

  @override
  final ValueNotifier<double> speed = ValueNotifier(1);

  LoopRange? _loop;
  late final Ticker _ticker;
  int _startedFromMs = 0;

  void _onTick(Duration elapsed) {
    final position =
        _startedFromMs + (elapsed.inMilliseconds * speed.value).round();
    final loop = _loop;
    if (loop != null && position >= loop.endMs) {
      seek(loop.startMs);
    } else if (position >= durationMs) {
      pause();
      positionMs.value = durationMs;
    } else {
      positionMs.value = position;
    }
  }

  @override
  void play() {
    if (_ticker.isActive) return;
    final loop = _loop;
    if (loop != null && positionMs.value >= loop.endMs) {
      positionMs.value = loop.startMs;
    } else if (positionMs.value >= durationMs) {
      positionMs.value = 0;
    }
    _startedFromMs = positionMs.value;
    _ticker.start();
    isPlaying.value = true;
  }

  @override
  void pause() {
    _ticker.stop();
    isPlaying.value = false;
  }

  @override
  void seek(int ms) {
    final wasPlaying = _ticker.isActive;
    _ticker.stop();
    positionMs.value = ms.clamp(0, durationMs);
    _startedFromMs = positionMs.value;
    if (wasPlaying) _ticker.start();
  }

  @override
  void setSpeed(double value) {
    speed.value = value;
    seek(positionMs.value);
  }

  @override
  void setLoop(LoopRange? range) => _loop = range;

  @override
  void dispose() {
    _ticker.dispose();
    positionMs.dispose();
    isPlaying.dispose();
    speed.dispose();
  }
}
