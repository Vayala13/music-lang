import 'package:material_ui/material_ui.dart';

import '../models/song.dart';

/// Shows the song's cover image, or a drawn cover if it has none.
class SongCover extends StatelessWidget {
  const SongCover({super.key, required this.song, this.size = 80});

  final Song song;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path = song.coverPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: size,
        child: path == null
            ? _DrawnCover(genre: song.genre, iconSize: size / 2)
            : Image.asset(path, fit: BoxFit.cover),
      ),
    );
  }
}

class _DrawnCover extends StatelessWidget {
  const _DrawnCover({required this.genre, required this.iconSize});

  final Genre genre;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final (colors, icon) = switch (genre) {
      Genre.folk => ([Colors.teal, Colors.green.shade900], Icons.park),
      Genre.ballad => ([Colors.purple, Colors.indigo.shade900], Icons.favorite),
      Genre.rap => ([Colors.deepOrange, Colors.brown.shade900], Icons.mic),
      _ => ([Colors.deepPurple, Colors.black], Icons.music_note),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Icon(icon, size: iconSize, color: Colors.white),
    );
  }
}
