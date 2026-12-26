import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:music_lang/main.dart';

Future<void> openApp(WidgetTester tester, {Size? size}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size ?? const Size(402, 874);
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(const MusicLangApp());
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('app starts on a dark language picker', (tester) async {
    await openApp(tester);

    final title = find.text('Choose a language');
    expect(title, findsOneWidget);
    expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
    for (final name in [
      'Russian',
      'Spanish',
      'Korean',
      'Japanese',
      'French',
      'Italian',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('4 songs'), findsOneWidget);
    expect(find.text('No songs yet'), findsNWidgets(5));
  });

  testWidgets('songs are filtered by language and genre', (tester) async {
    await openApp(tester);
    await tapText(tester, 'Russian');
    expect(find.text('1 song'), findsNWidgets(2));

    await tapText(tester, 'Folk / Traditional');
    expect(find.text('Во поле берёза стояла'), findsOneWidget);
    expect(find.text('Traditional'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Очи чёрные'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, 'Ballad');
    expect(find.text('Очи чёрные'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Во поле берёза стояла'), findsNothing);
  });

  testWidgets('an empty genre says there are no songs', (tester) async {
    await openApp(tester);
    await tapText(tester, 'Spanish');
    await tapText(tester, 'Rock');
    expect(find.textContaining('No Spanish songs in Rock yet'), findsOneWidget);
  });

  testWidgets('screens fit a small phone', (tester) async {
    await openApp(tester, size: const Size(320, 568));
    await tapText(tester, 'Russian');
    await tapText(tester, 'Pop');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
