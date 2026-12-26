import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_lang/data/song_repository.dart';
import 'package:music_lang/models/song.dart';
import 'package:music_lang/screens/genre_picker_screen.dart';
import 'package:music_lang/screens/language_picker_screen.dart';
import 'package:music_lang/screens/listen_only_screen.dart';
import 'package:music_lang/screens/lyric_player_screen.dart';
import 'package:music_lang/screens/song_list_screen.dart';

void main() {
  final songs = parseSongs(File(songsAssetPath).readAsStringSync());
  final screens = <String, Widget>{
    'languages': const LanguagePickerScreen(),
    'genres': GenrePickerScreen(language: Language.russian, songs: songs),
    'song list': SongListScreen(
      language: Language.russian,
      genre: Genre.rap,
      songs: [for (var i = 0; i < 5; i++) ...songs],
    ),
    'listen only': ListenOnlyScreen(
      song: songs.firstWhere((song) => song.listenOnly),
    ),
    'lyric player': LyricPlayerScreen(
      song: songs.firstWhere((song) => !song.listenOnly),
    ),
  };
  const layouts = {
    'upright': (Size(402, 874), FakeViewPadding(top: 62, bottom: 34)),
    'sideways': (
      Size(874, 402),
      FakeViewPadding(left: 62, right: 62, bottom: 20),
    ),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final MapEntry(key: layout, value: (size, padding))
        in layouts.entries) {
      testWidgets('$name stays in the safe area $layout', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size
          ..padding = padding
          ..viewPadding = padding;
        addTearDown(tester.view.reset);
        await tester.runAsync(() async {
          await tester.pumpWidget(
            MaterialApp(theme: ThemeData.dark(), home: screen),
          );
          await Future<void>.delayed(const Duration(milliseconds: 300));
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final safe = padding.left == 0
            ? Rect.fromLTRB(0, 62, size.width, size.height - 34)
            : Rect.fromLTRB(62, 0, size.width - 62, size.height - 20);
        final content = tester.getRect(find.byType(Scrollable).first);
        expect(content.left, greaterThanOrEqualTo(safe.left));
        expect(content.top, greaterThanOrEqualTo(safe.top));
        expect(content.right, lessThanOrEqualTo(safe.right));
        expect(content.bottom, lessThanOrEqualTo(safe.bottom));
        if (screen is LyricPlayerScreen) {
          for (final control in [find.byTooltip('Play'), find.byType(Slider)]) {
            final rect = tester.getRect(control);
            expect(safe.intersect(rect), rect);
          }
        }
      });
    }
  }
}
