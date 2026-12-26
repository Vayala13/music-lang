import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_lang/data/song_repository.dart';
import 'package:music_lang/playback/lyric_sync.dart';
import 'package:music_lang/screens/listen_only_screen.dart';
import 'package:music_lang/screens/lyric_player_screen.dart';
import 'package:music_lang/widgets/lyric_line_view.dart';

void main() {
  final songs = parseSongs(File(songsAssetPath).readAsStringSync());
  final song = songs.firstWhere((song) => song.id == 'ru-folk-bereza');
  final listenOnly = songs.where((song) => song.listenOnly).toList();

  Future<void> open(WidgetTester tester, Widget screen, {Size? size}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size ?? const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: screen));
    await tester.pumpAndSettle();
  }

  LyricLineView lineAt(WidgetTester tester, int index) => tester
      .widgetList<LyricLineView>(find.byType(LyricLineView))
      .elementAt(index);

  Future<void> playFor(WidgetTester tester, int ms) async {
    for (var passed = 0; passed < ms; passed += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  List<String> yellowWords(WidgetTester tester) {
    final words = <String>[];
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.style?.color == karaokeYellow) {
          words.add(span.text!);
        }
        return true;
      });
    }
    return words;
  }

  test('cursor moves through every word in order', () {
    expect(cursorAt(song.lines, 0), (line: -1, word: -1));
    for (final (index, line) in song.lines.indexed) {
      final seen = <int>{};
      for (var ms = line.startMs; ms < line.endMs; ms += 10) {
        final cursor = cursorAt(song.lines, ms);
        expect(cursor.line, index);
        if (seen.isNotEmpty) {
          expect(cursor.word, greaterThanOrEqualTo(seen.last));
        }
        seen.add(cursor.word);
      }
      expect(seen, hasLength(line.words.length));
    }
    expect(cursorAt(song.lines, 1 << 30).line, song.lines.length - 1);
  });

  testWidgets('words turn yellow one at a time', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    expect(yellowWords(tester), isEmpty);

    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 2150);
    expect(yellowWords(tester), ['Во', 'VO']);

    await playFor(tester, 3200);
    expect(yellowWords(tester), hasLength(song.lines.first.words.length * 2));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('active line is centered', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 2000 + 3500 * 6 + 1000);
    expect(lineAt(tester, 6).isActive, isTrue);

    final viewport = tester.getCenter(find.byType(SingleChildScrollView));
    final line = tester.getCenter(find.byType(LyricLineView).at(6));
    expect(line.dy, closeTo(viewport.dy, 2));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('tapping a line jumps to it', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    for (final index in [1, 2, 1]) {
      final line = find.descendant(
        of: find.byType(LyricLineView).at(index),
        matching: find.text(song.lines[index].translation),
      );
      expect(line.hitTestable(), findsOneWidget);
      await tester.tap(line);
      await tester.pumpAndSettle();
      expect(lineAt(tester, index).isActive, isTrue);
      expect(lineAt(tester, 0).isActive, isFalse);
    }
  });

  testWidgets('playback stops at the end and can restart', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, song.lines.last.endMs + 500);
    expect(find.byTooltip('Play'), findsOneWidget);

    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 500);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(yellowWords(tester), isEmpty);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('player fits a small phone', (tester) async {
    for (final song in songs.where((song) => !song.listenOnly)) {
      await open(
        tester,
        LyricPlayerScreen(key: ValueKey(song.id), song: song),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('listen-only songs teach the title and open Spotify', (
    tester,
  ) async {
    expect(listenOnly, hasLength(2));
    for (final song in listenOnly) {
      Uri? opened;
      await open(
        tester,
        ListenOnlyScreen(
          key: ValueKey(song.id),
          song: song,
          openUrl: (url) async {
            opened = url;
            return true;
          },
        ),
      );
      await tester.tap(find.text('Open in Spotify'));
      await tester.pumpAndSettle();
      expect(opened?.host, 'open.spotify.com');
      expect(opened?.pathSegments.last, '${song.title} ${song.artist}');
      await tester.tap(find.text('Read lyrics on Genius'));
      await tester.pumpAndSettle();
      expect(opened?.host, 'genius.com');
      expect(opened?.queryParameters['q'], '${song.title} ${song.artist}');
      expect(
        find.text('Explicit'),
        song.explicit ? findsOneWidget : findsNothing,
      );

      final word = song.titleWords.last;
      await tester.tap(find.text(word.original));
      await tester.pumpAndSettle();
      expect(find.text(word.meaning), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a failed Spotify link shows a message', (tester) async {
    await open(
      tester,
      ListenOnlyScreen(song: listenOnly.first, openUrl: (_) async => false),
    );
    await tester.tap(find.text('Open in Spotify'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open Spotify.'), findsOneWidget);
  });

  int position(WidgetTester tester) =>
      tester.widget<Slider>(find.byType(Slider)).value.round();

  testWidgets('tapping a word shows it and pauses the song', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 500);
    await tester.tapOnText(find.textRange.ofSubstring('берёза').first);
    await tester.pumpAndSettle();
    expect(find.text('birch tree'), findsOneWidget);
    expect(find.text('[BEE-RYO-ZA]'), findsOneWidget);

    final paused = position(tester);
    await playFor(tester, 1000);
    expect(position(tester), paused);

    await tester.tapAt(const Offset(200, 20));
    await playFor(tester, 1000);
    expect(find.text('birch tree'), findsNothing);
    expect(position(tester), greaterThan(paused));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('toggles hide pronunciation and translation', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    final line = song.lines.first;
    final pronunciation = find.text('[${line.pronunciation}]');
    final translation = find.text(line.translation);
    Future<void> tapChip(String label) async {
      await tester.tap(find.widgetWithText(FilterChip, label));
      await tester.pumpAndSettle();
    }

    void expectShown({required bool sound, required bool meaning}) {
      expect(pronunciation, sound ? findsOneWidget : findsNothing);
      expect(translation, meaning ? findsOneWidget : findsNothing);
      expect(find.text(line.original), findsOneWidget);
    }

    expectShown(sound: true, meaning: true);
    await tapChip('Pronunciation');
    expectShown(sound: false, meaning: true);
    await tapChip('Translation');
    expectShown(sound: false, meaning: false);
    await tapChip('Self-test');
    expectShown(sound: true, meaning: true);
    await tapChip('Self-test');
    expectShown(sound: false, meaning: false);
  });

  testWidgets('0.75x plays at three quarters speed', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 4000);
    final before = position(tester);
    await tester.tap(find.text('0.75x'));
    await tester.pump();
    expect(position(tester), closeTo(before, 60));
    await playFor(tester, 4000);
    expect(position(tester) - before, closeTo(3000, 100));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('loop repeats a line until turned off', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    await tester.tap(find.text('Loop line'));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 12000);
    expect(lineAt(tester, 0).isActive, isTrue);

    await tester.tap(find.text(song.lines[1].translation));
    await playFor(tester, 9000);
    expect(lineAt(tester, 1).isActive, isTrue);

    await tester.tap(find.text('Loop line'));
    await playFor(tester, 4000);
    expect(lineAt(tester, 1).isActive, isFalse);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('the last line loops too', (tester) async {
    await open(tester, LyricPlayerScreen(song: song));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(
      song.lines.last.startMs + 100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loop line'));
    await tester.tap(find.byTooltip('Play'));
    await playFor(tester, 9000);
    expect(lineAt(tester, song.lines.length - 1).isActive, isTrue);
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('practice sentences play with yellow words', (tester) async {
    for (final song in listenOnly) {
      await open(tester, ListenOnlyScreen(key: ValueKey(song.id), song: song));
      await tester.tap(find.text('Practice 6 sentences'));
      await tester.pumpAndSettle();
      expect(find.text('Practice sentences, not the lyrics'), findsOneWidget);
      await tester.tap(find.byTooltip('Play'));
      await playFor(tester, 5900);
      expect(yellowWords(tester), hasLength(song.lesson[0].words.length * 2));
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
