import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/song.dart';
import '../widgets/song_cover.dart';
import '../widgets/song_tags.dart';
import '../widgets/word_sheet.dart';
import 'lyric_player_screen.dart';

Uri spotifySearchUrl(Song song) => Uri(
  scheme: 'https',
  host: 'open.spotify.com',
  pathSegments: ['search', '${song.title} ${song.artist}'],
);

Uri geniusSearchUrl(Song song) =>
    Uri.https('genius.com', '/search', {'q': '${song.title} ${song.artist}'});

Future<bool> _openOutsideApp(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

class ListenOnlyScreen extends StatelessWidget {
  const ListenOnlyScreen({
    super.key,
    required this.song,
    this.openUrl = _openOutsideApp,
  });

  final Song song;
  final Future<bool> Function(Uri url) openUrl;

  Future<void> _open(BuildContext context, String site, Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await openUrl(url);
    } on Exception catch (error) {
      debugPrint('Could not open $site: $error');
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open $site.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Center(child: SongCover(song: song, size: 180)),
            const SizedBox(height: 24),
            Text(
              song.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              song.artist,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
            Center(child: SongTags(song: song)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  _open(context, 'Spotify', spotifySearchUrl(song)),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open in Spotify'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _open(context, 'Genius', geniusSearchUrl(song)),
              icon: const Icon(Icons.menu_book),
              label: const Text('Read lyrics on Genius'),
            ),
            if (song.lesson.isNotEmpty) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LyricPlayerScreen.lesson(song: song),
                  ),
                ),
                icon: const Icon(Icons.school),
                label: Text('Practice ${song.lesson.length} sentences'),
              ),
            ],
            const SizedBox(height: 32),
            Text('Learn the title', style: theme.textTheme.titleMedium),
            if (song.titleTranslation case final translation?) ...[
              const SizedBox(height: 4),
              Text(
                translation,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
            const SizedBox(height: 12),
            for (final word in song.titleWords)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  title: Text(word.original),
                  subtitle: Text('[${word.pronunciation}]'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showWordSheet(context, word),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'The lyrics are copyrighted, so they are not shown here.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
