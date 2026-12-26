import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/song.dart';
import '../playback/lyric_sync.dart';
import '../playback/playback_clock.dart';
import '../widgets/lyric_line_view.dart';
import '../widgets/word_sheet.dart';

class LyricPlayerScreen extends StatefulWidget {
  const LyricPlayerScreen({super.key, required this.song}) : isLesson = false;

  /// Plays the song's practice sentences instead of its lyrics.
  const LyricPlayerScreen.lesson({super.key, required this.song})
    : isLesson = true;

  final Song song;
  final bool isLesson;

  @override
  State<LyricPlayerScreen> createState() => _LyricPlayerScreenState();
}

class _LyricPlayerScreenState extends State<LyricPlayerScreen> {
  late final List<LyricLine> _lines = widget.isLesson
      ? widget.song.lesson
      : widget.song.lines;
  late final PlaybackClock _clock = SilentClock(durationMs: _lines.last.endMs);
  late final List<GlobalKey> _lineKeys = [for (final _ in _lines) GlobalKey()];
  late final AppLifecycleListener _lifecycle;
  late LyricCursor _cursor = cursorAt(_lines, 0);
  bool _showPronunciation = true;
  bool _showTranslation = true;
  bool _loopLine = false;

  bool get _selfTest => !_showPronunciation && !_showTranslation;

  @override
  void initState() {
    super.initState();
    _clock.positionMs.addListener(_followPosition);
    _lifecycle = AppLifecycleListener(onHide: _clock.pause);
    WidgetsBinding.instance.addPostFrameCallback((_) => _center(Duration.zero));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _followPosition() {
    final cursor = cursorAt(_lines, _clock.positionMs.value);
    if (cursor == _cursor) return;
    final lineChanged = cursor.line != _cursor.line;
    setState(() => _cursor = cursor);
    if (!lineChanged) return;
    if (_loopLine) _loopCurrentLine();
    _center(const Duration(milliseconds: 350));
  }

  void _center(Duration duration) {
    final index = _cursor.line < 0 ? 0 : _cursor.line;
    final lineContext = _lineKeys[index].currentContext;
    if (lineContext == null) return;
    Scrollable.ensureVisible(
      lineContext,
      alignment: 0.5,
      duration: duration,
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpTo(int index) {
    _clock.seek(_lines[index].startMs);
    _center(const Duration(milliseconds: 350));
  }

  void _loopCurrentLine() {
    final line = _lines[max(_cursor.line, 0)];
    _clock.setLoop((startMs: line.startMs, endMs: line.endMs));
  }

  void _setLoop(bool loop) {
    setState(() => _loopLine = loop);
    loop ? _loopCurrentLine() : _clock.setLoop(null);
  }

  void _show({required bool pronunciation, required bool translation}) {
    setState(() {
      _showPronunciation = pronunciation;
      _showTranslation = translation;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _center(Duration.zero);
    });
  }

  Future<void> _openWord(LyricWord word) async {
    final wasPlaying = _clock.isPlaying.value;
    _clock.pause();
    await showWordSheet(context, word);
    if (mounted && wasPlaying) _clock.play();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(widget.song.title, style: theme.textTheme.titleMedium),
            Text(
              widget.isLesson
                  ? 'Practice sentences, not the lyrics'
                  : widget.song.artist,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SafeArea(
            top: false,
            bottom: false,
            child: SizedBox(
              height: 48,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  spacing: 8,
                  children: [
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Pronunciation'),
                      selected: _showPronunciation,
                      onSelected: (show) => _show(
                        pronunciation: show,
                        translation: _showTranslation,
                      ),
                    ),
                    FilterChip(
                      label: const Text('Translation'),
                      selected: _showTranslation,
                      onSelected: (show) => _show(
                        pronunciation: _showPronunciation,
                        translation: show,
                      ),
                    ),
                    FilterChip(
                      label: const Text('Self-test'),
                      selected: _selfTest,
                      onSelected: (hide) =>
                          _show(pronunciation: !hide, translation: !hide),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: constraints.maxHeight / 2),
            child: Column(
              children: [
                for (final (index, line) in _lines.indexed)
                  LyricLineView(
                    key: _lineKeys[index],
                    line: line,
                    isActive: index == _cursor.line,
                    activeWord: _cursor.word,
                    onTap: () => _jumpTo(index),
                    onWordTap: _openWord,
                    showPronunciation: _showPronunciation,
                    showTranslation: _showTranslation,
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _PlaybackBar(
        clock: _clock,
        loopLine: _loopLine,
        onLoopChanged: _setLoop,
      ),
    );
  }
}

class _PlaybackBar extends StatelessWidget {
  const _PlaybackBar({
    required this.clock,
    required this.loopLine,
    required this.onLoopChanged,
  });

  final PlaybackClock clock;
  final bool loopLine;
  final ValueChanged<bool> onLoopChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ValueListenableBuilder(
                    valueListenable: clock.isPlaying,
                    builder: (_, isPlaying, _) => IconButton.filled(
                      tooltip: isPlaying ? 'Pause' : 'Play',
                      iconSize: 32,
                      style: IconButton.styleFrom(
                        backgroundColor: karaokeYellow,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: isPlaying ? clock.pause : clock.play,
                      icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: clock.positionMs,
                      builder: (_, position, _) => Row(
                        children: [
                          Expanded(
                            child: Slider(
                              activeColor: karaokeYellow,
                              max: clock.durationMs.toDouble(),
                              value: position.toDouble(),
                              onChanged: (value) => clock.seek(value.round()),
                            ),
                          ),
                          Text(_time(position)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  ValueListenableBuilder(
                    valueListenable: clock.speed,
                    builder: (_, speed, _) => FilterChip(
                      label: const Text('0.75x'),
                      selected: speed == 0.75,
                      onSelected: (slow) => clock.setSpeed(slow ? 0.75 : 1),
                    ),
                  ),
                  FilterChip(
                    label: const Text('Loop line'),
                    selected: loopLine,
                    onSelected: onLoopChanged,
                  ),
                  Expanded(
                    child: Text(
                      'No sound yet',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _time(int ms) {
    final seconds = ms ~/ 1000;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
