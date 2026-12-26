import 'package:material_ui/material_ui.dart';

import '../models/song.dart';

Future<void> showWordSheet(BuildContext context, LyricWord word) {
  final theme = Theme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(word.original, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                '[${word.pronunciation}]',
                style: const TextStyle(
                  fontFamily: 'Menlo',
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                word.meaning,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
