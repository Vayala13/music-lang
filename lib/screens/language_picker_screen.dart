import 'package:material_ui/material_ui.dart';

import '../data/song_repository.dart';
import '../models/song.dart';
import '../widgets/picker_card.dart';
import 'genre_picker_screen.dart';

class LanguagePickerScreen extends StatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  State<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends State<LanguagePickerScreen> {
  final Future<List<Song>> _songs = loadSongs();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a language')),
      body: SafeArea(
        child: FutureBuilder(
          future: _songs,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text('Could not load songs: ${snapshot.error}'),
              );
            }
            final songs = snapshot.data;
            if (songs == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: pickerGridDelegate,
              itemCount: Language.values.length,
              itemBuilder: (context, index) {
                final language = Language.values[index];
                final matches = [
                  for (final song in songs)
                    if (song.language == language) song,
                ];
                return PickerCard(
                  title: language.nativeName,
                  subtitle: language.label,
                  color: _color(language),
                  songCount: matches.length,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          GenrePickerScreen(language: language, songs: matches),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

Color _color(Language language) => switch (language) {
  Language.russian => Colors.lightBlueAccent,
  Language.spanish => Colors.orangeAccent,
  Language.korean => Colors.pinkAccent,
  Language.japanese => Colors.redAccent,
  Language.french => Colors.indigoAccent,
  Language.italian => Colors.greenAccent,
};
