import 'package:material_ui/material_ui.dart';

import '../models/song.dart';
import 'tag.dart';

class SongTags extends StatelessWidget {
  const SongTags({super.key, required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (song.difficulty case final difficulty?)
          Tag(
            label: difficulty.label,
            color: switch (difficulty) {
              Difficulty.easy => Colors.greenAccent,
              Difficulty.medium => Colors.amberAccent,
              Difficulty.hard => Colors.redAccent,
            },
          ),
        if (song.listenOnly)
          const Tag(label: 'Listen only', color: Colors.lightBlueAccent),
        if (song.explicit) const Tag(label: 'Explicit', color: Colors.white70),
      ],
    );
  }
}
