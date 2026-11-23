import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qissora/models/series.dart';
import 'package:qissora/models/story_category.dart';
import 'package:qissora/models/story_data.dart';
import 'package:qissora/screens/bedtime_screen.dart';
import 'package:qissora/screens/home_screen.dart';
import 'package:qissora/screens/series_screen.dart';
import 'package:qissora/services/storage_service.dart';
import 'package:qissora/theme/story_window.dart';
import 'package:qissora/widgets/child_avatar.dart';

import 'fake_player.dart';
import 'test_helpers.dart';

/// Semantics merges a card's own label with the text inside it, so match
/// the start of the label rather than all of it.
Pattern startsWith(String label) => RegExp('^${RegExp.escape(label)}');

void main() {
  late Directory dir;
  late FakePlayer player;

  setUp(() async {
    dir = await setUpStorage();
    player = FakePlayer();
  });

  tearDown(() async => tearDownStorage(dir));

  Future<void> open(WidgetTester tester) async {
    // Home is a tall scroller; the default 800x600 surface cuts off most of
    // it, and an unbuilt widget cannot be found or tapped.
    await tester.binding.setSurfaceSize(const Size(420, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      hostScreen(const HomeScreen(), inScaffold: true, player: player),
    );
    await tester.pump();
  }

  Series featured([StoryLanguage language = StoryLanguage.english]) =>
      StoryData.featuredOn(DateTime.now(), language: language);

  group('top bar', () {
    testWidgets('names the child, without greeting them', (tester) async {
      await writeToStorage(tester, () => StorageService.setChildName('Zayd'));
      await open(tester);

      expect(find.text('Zayd'), findsOneWidget);
      expect(find.textContaining('Salam'), findsNothing);
    });

    testWidgets('the picture is there to be tapped', (tester) async {
      await open(tester);

      expect(find.byType(ChildAvatar), findsOneWidget);
    });

    testWidgets('language switches from here, above tonight\'s story', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('اردو'), findsOneWidget);
      expect(
        tester.getCenter(find.text('EN')).dy,
        lessThan(tester.getCenter(find.text('TONIGHT’S STORY')).dy),
      );
    });

    testWidgets('the moon opens Bedtime mode', (tester) async {
      await open(tester);

      await tester.tap(find.bySemanticsLabel('Bedtime mode'));
      await tester.pumpAndSettle();

      expect(find.byType(BedtimeScreen), findsOneWidget);
    });
  });

  group('tonight\'s story', () {
    testWidgets('shows an episode of a series from the catalogue', (
      tester,
    ) async {
      await open(tester);
      final series = featured();
      final track = resumeTrackOf(series);

      expect(find.text('TONIGHT’S STORY'), findsOneWidget);
      expect(find.text(episodeName(track.title)), findsOneWidget);
      expect(find.textContaining(series.title), findsWidgets);
    });

    testWidgets('Play starts that episode', (tester) async {
      await open(tester);
      final track = resumeTrackOf(featured());

      await tester.tap(find.text('Play'));
      await tester.pump();

      expect(
        player.calls.single,
        contains(track.id),
        reason: 'the tap must reach the player from the widget tree',
      );
    });
  });

  group('pick up where you left off', () {
    const title = 'Pick up where you left off';

    testWidgets('is hidden until there is something to resume', (tester) async {
      await open(tester);

      expect(find.text(title), findsNothing);
    });

    testWidgets('lists a part-played story with the minutes left', (
      tester,
    ) async {
      final story = StoryData.allStories.first;
      await writeToStorage(
        tester,
        () => StorageService.saveProgress(
          story.id,
          position: const Duration(minutes: 1, seconds: 5),
          duration: const Duration(minutes: 4),
        ),
      );
      await open(tester);

      expect(find.text(title), findsOneWidget);
      // 2:55 left rounds up to 3 minutes.
      expect(find.textContaining('3 min left'), findsOneWidget);
      expect(find.bySemanticsLabel(startsWith('Continue ${story.title}')), findsOneWidget);
    });

    testWidgets('ignores a story barely started', (tester) async {
      final story = StoryData.allStories.first;
      await writeToStorage(
        tester,
        () => StorageService.saveProgress(
          story.id,
          // Under the 5-second floor StoryProgress.isResumable applies.
          position: const Duration(seconds: 2),
          duration: const Duration(minutes: 4),
        ),
      );
      await open(tester);

      expect(find.text(title), findsNothing);
    });

    testWidgets('drops a story once it is finished', (tester) async {
      final story = StoryData.allStories.first;
      await writeToStorage(tester, () async {
        await StorageService.saveProgress(
          story.id,
          position: const Duration(minutes: 1),
          duration: const Duration(minutes: 4),
        );
        await StorageService.markCompleted(story.id);
      });
      await open(tester);

      expect(find.text(title), findsNothing);
    });
  });

  group('language', () {
    testWidgets('with Urdu chosen, shows only Urdu series', (tester) async {
      // Written through runAsync like every other stored setting: a Hive
      // write started from a tap inside the fake clock never completes.
      await writeToStorage(
        tester,
        () => StorageService.setLanguage(StoryLanguage.urdu),
      );
      await open(tester);

      expect(
        find.textContaining(featured(StoryLanguage.urdu).title),
        findsWidgets,
      );
      expect(find.text('انبیاء کرام کے قصے'), findsOneWidget);
      for (final series in StoryData.seriesInLanguage(StoryLanguage.english)) {
        expect(find.text(series.title), findsNothing, reason: series.title);
      }
    });
  });

  group('sections', () {
    testWidgets('values as stickers, Prophets as arch cards', (tester) async {
      await open(tester);
      final values = StoryData.seriesIn(
        StoryCategory.moral,
        language: StoryLanguage.english,
      );
      final prophets = StoryData.seriesIn(
        StoryCategory.prophets,
        language: StoryLanguage.english,
      );

      expect(find.text('Stories about…'), findsOneWidget);
      expect(find.text('Stories of the Prophets'), findsOneWidget);
      expect(find.text('${prophets.length} series'), findsOneWidget);
      // The first sticker and card are on screen without scrolling sideways.
      expect(find.bySemanticsLabel(startsWith(prophets.first.title)), findsOneWidget);
      expect(values, isNotEmpty);
    });

    testWidgets('a Prophets card opens that series', (tester) async {
      await open(tester);
      final first = StoryData.seriesIn(
        StoryCategory.prophets,
        language: StoryLanguage.english,
      ).first;

      await tester.tap(find.bySemanticsLabel(startsWith(first.title)));
      await tester.pumpAndSettle();

      expect(find.byType(SeriesScreen), findsOneWidget);
    });
  });
}
