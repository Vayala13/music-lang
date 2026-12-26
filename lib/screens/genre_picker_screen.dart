import 'package:material_ui/material_ui.dart';

import '../models/song.dart';
import '../widgets/picker_card.dart';
import 'song_list_screen.dart';

class GenrePickerScreen extends StatelessWidget {
  const GenrePickerScreen({
    super.key,
    required this.language,
    required this.songs,
  });

  final Language language;

  /// Songs in [language], across all genres.
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${language.label}: choose a genre')),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: pickerGridDelegate,
          itemCount: Genre.values.length,
          itemBuilder: (context, index) {
            final genre = Genre.values[index];
            final matches = [
              for (final song in songs)
                if (song.genre == genre) song,
            ];
            final (icon, color) = _look(genre);
            return PickerCard(
              title: genre.label,
              icon: icon,
              color: color,
              songCount: matches.length,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SongListScreen(
                    language: language,
                    genre: genre,
                    songs: matches,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

(IconData, Color) _look(Genre genre) => switch (genre) {
  Genre.pop => (Icons.star_outline, Colors.pinkAccent),
  Genre.rap => (Icons.mic_none, Colors.orangeAccent),
  Genre.rock => (Icons.bolt, Colors.redAccent),
  Genre.folk => (Icons.park_outlined, Colors.greenAccent),
  Genre.ballad => (Icons.favorite_outline, Colors.purpleAccent),
};
