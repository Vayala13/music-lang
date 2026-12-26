import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../models/song.dart';

const karaokeYellow = Color(0xFFFFD54A);

/// One lyric line: original, pronunciation and translation.
class LyricLineView extends StatefulWidget {
  const LyricLineView({
    super.key,
    required this.line,
    required this.isActive,
    required this.activeWord,
    required this.onTap,
    required this.onWordTap,
    this.showPronunciation = true,
    this.showTranslation = true,
  });

  final LyricLine line;
  final bool isActive;

  /// Words up to and including this one are yellow while the line is active.
  final int activeWord;
  final VoidCallback onTap;
  final ValueChanged<LyricWord> onWordTap;
  final bool showPronunciation;
  final bool showTranslation;

  @override
  State<LyricLineView> createState() => _LyricLineViewState();
}

class _LyricLineViewState extends State<LyricLineView> {
  late final List<TapGestureRecognizer> _wordTaps = [
    for (final word in widget.line.words)
      TapGestureRecognizer()..onTap = () => widget.onWordTap(word),
  ];

  @override
  void dispose() {
    for (final tap in _wordTaps) {
      tap.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 250);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: AnimatedOpacity(
          duration: duration,
          opacity: widget.isActive ? 1 : 0.45,
          child: AnimatedScale(
            duration: duration,
            scale: widget.isActive ? 1 : 0.8,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Text.rich(
                    TextSpan(children: _originalSpans()),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (widget.showPronunciation) ...[
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(children: _pronunciationSpans()),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Menlo',
                        color: Colors.white60,
                      ),
                    ),
                  ],
                  if (widget.showTranslation) ...[
                    const SizedBox(height: 6),
                    Text(
                      widget.line.translation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontStyle: FontStyle.italic,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _wordStyle(int index) =>
      widget.isActive && index <= widget.activeWord
      ? const TextStyle(color: karaokeYellow)
      : null;

  List<TextSpan> _originalSpans() {
    final spans = <TextSpan>[];
    var end = 0;
    for (final (index, word) in widget.line.words.indexed) {
      spans
        ..add(
          TextSpan(text: widget.line.original.substring(end, word.charStart)),
        )
        ..add(
          TextSpan(
            text: word.original,
            style: _wordStyle(index),
            recognizer: _wordTaps[index],
          ),
        );
      end = word.charEnd;
    }
    return spans..add(TextSpan(text: widget.line.original.substring(end)));
  }

  List<TextSpan> _pronunciationSpans() => [
    const TextSpan(text: '['),
    for (final (index, word) in widget.line.words.indexed) ...[
      if (index > 0) const TextSpan(text: ' '),
      TextSpan(text: word.pronunciation, style: _wordStyle(index)),
    ],
    const TextSpan(text: ']'),
  ];
}
