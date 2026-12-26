import 'package:material_ui/material_ui.dart';

import '../models/song.dart';
import '../widgets/song_cover.dart';
import '../widgets/song_tags.dart';
import 'listen_only_screen.dart';
import 'lyric_player_screen.dart';

class SongListScreen extends StatelessWidget {
  const SongListScreen({
    super.key,
    required this.language,
    required this.genre,
    required this.songs,
  });

  final Language language;
  final Genre genre;

  /// Songs that match both [language] and [genre].
  final List<Song> songs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${language.label} · ${genre.label}')),
      body: SafeArea(
        child: songs.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No ${language.label} songs in ${genre.label} yet.\n'
                    'Go back and try another genre.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: songs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) => _SongTile(song: songs[index]),
              ),
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  const _SongTile({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => song.listenOnly
                ? ListenOnlyScreen(song: song)
                : LyricPlayerScreen(song: song),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SongCover(song: song),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(song.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      song.artist,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SongTags(song: song),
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
