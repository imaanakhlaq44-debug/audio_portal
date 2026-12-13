import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:qissora/models/story.dart';
import 'package:qissora/models/story_data.dart';
import 'package:qissora/screens/parents_dashboard_screen.dart';
import 'package:qissora/screens/series_screen.dart';
import 'package:qissora/services/premium_service.dart';
import 'package:qissora/widgets/mini_player.dart';
import 'package:qissora/widgets/paywall_sheet.dart';

import 'fake_player.dart';
import 'test_helpers.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await setUpStorage());
  tearDown(() async => tearDownStorage(dir));

  final series = StoryData.allSeries.first;
  final first = series.episodes.first;
  final second = series.episodes[1];

  group('access rules', () {
    test('every story plays in full for a free family', () {
      final free = PremiumService.forTesting();
      for (final story in StoryData.allStories) {
        expect(free.isLocked(story), isFalse, reason: story.id);
        expect(free.previewEnd(story), isNull, reason: story.id);
      }
      expect(free.adFree, isFalse, reason: 'a free family sees ads');
    });

    test('Remove ads only hides the ads; the stories were free already', () {
      final paid = PremiumService.forTesting()..isPremiumForTesting = true;
      expect(paid.adFree, isTrue);
      for (final story in StoryData.allStories) {
        expect(paid.isLocked(story), isFalse, reason: story.id);
        expect(paid.previewEnd(story), isNull, reason: story.id);
      }
    });

    test('the welcome sits outside the episodes and plays for everyone', () {
      final free = PremiumService.forTesting();
      var found = 0;
      for (final s in StoryData.allSeries) {
        expect(s.tracks, s.episodes, reason: s.id);
        // A series without a welcome recorded yet simply shows none.
        if (s.welcome case final welcome?) {
          found++;
          expect(StoryData.byId(welcome.track.id), isNull, reason: s.id);
          expect(free.isLocked(welcome.track), isFalse, reason: s.id);
        }
      }
      expect(found, greaterThan(0));
    });
  });

  group('a free listener', () {
    testWidgets('sees no locks, preview badges or Premium banner', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(420, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        hostScreen(
          SeriesScreen(series: series),
          premium: PremiumService.forTesting(),
        ),
      );
      await tester.pump();

      expect(find.text('FREE PREVIEW'), findsNothing);
      expect(find.text('Episode 1 is a free preview'), findsNothing);
      expect(find.bySemanticsLabel('Unlock with Premium'), findsNothing);
    });

    testWidgets('tapping a later episode plays it, with no paywall', (
      tester,
    ) async {
      final player = FakePlayer();
      final requests = <Story>[];
      final sub = player.paywallRequests.listen(requests.add);
      addTearDown(sub.cancel);
      await tester.pumpWidget(
        hostScreen(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => openStory(context, second),
              child: const Text('open'),
            ),
          ),
          player: player,
          premium: PremiumService.forTesting(),
          inScaffold: true,
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();

      expect(requests, isEmpty);
      expect(player.calls.first, startsWith('playStory(${second.id}'));
    });

    testWidgets('can start episode 1 too', (tester) async {
      final player = FakePlayer();
      await tester.pumpWidget(
        hostScreen(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => openStory(context, first),
              child: const Text('open'),
            ),
          ),
          player: player,
          premium: PremiumService.forTesting(),
          inScaffold: true,
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();

      expect(player.calls.first, startsWith('playStory(${first.id}'));
    });
  });

  group('paywall', () {
    Future<void> openPaywall(
      WidgetTester tester, {
      Story? story,
      PremiumService? premium,
    }) async {
      await tester.binding.setSurfaceSize(const Size(420, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        hostScreen(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showPaywall(context, story: story),
              child: const Text('paywall'),
            ),
          ),
          premium: premium ?? PremiumService.forTesting(),
          inScaffold: true,
        ),
      );
      await tester.tap(find.text('paywall'));
      await tester.pumpAndSettle();
    }

    testWidgets('offers to remove the ads, and says the stories stay free', (
      tester,
    ) async {
      await openPaywall(tester);
      expect(find.text('REMOVE ADS'), findsOneWidget);
      expect(find.text('Listen with no ads'), findsOneWidget);
      expect(find.textContaining('Every story in Qissora is free'), findsOne);
    });

    testWidgets('links the terms and privacy policy, and explains renewal', (
      tester,
    ) async {
      await openPaywall(tester);
      expect(find.text('Terms of Use'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.textContaining('renews by itself'), findsOneWidget);
      expect(find.textContaining('Google Play'), findsWidgets);
    });

    testWidgets('names the App Store on iOS, with no Google sign-in', (
      tester,
    ) async {
      PremiumService.appleForTesting = true;
      addTearDown(() => PremiumService.appleForTesting = null);
      await openPaywall(tester);
      expect(find.textContaining('the App Store'), findsWidgets);
      expect(find.textContaining('Google'), findsNothing);
    });

    testWidgets('offers the Play prices, yearly first, with its saving', (
      tester,
    ) async {
      PremiumPlan plan(String id, String price, double raw) => PremiumPlan(
        basePlanId: id,
        price: price,
        rawPrice: raw,
        currencyCode: 'PKR',
        details: ProductDetails(
          id: PremiumService.productId,
          title: 'Qissora Premium',
          description: '',
          price: price,
          rawPrice: raw,
          currencyCode: 'PKR',
        ),
      );
      final premium = PremiumService.forTesting()
        ..plansForTesting = [
          plan(PremiumService.monthlyPlanId, 'Rs 300', 300),
          plan(PremiumService.annualPlanId, 'Rs 3,000', 3000),
        ];

      await openPaywall(tester, premium: premium);

      expect(find.text('Rs 300'), findsOneWidget);
      expect(find.text('Rs 3,000'), findsOneWidget);
      expect(find.text('SAVE 17%'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Yearly')).dy,
        lessThan(tester.getTopLeft(find.text('Monthly')).dy),
      );
    });

    testWidgets('asks a grown-up before subscribing, and rejects a wrong '
        'answer', (tester) async {
      await openPaywall(tester);
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expect(find.text('Ask a grown-up'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '1');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('That is not right. Try again.'), findsOneWidget);

      // Read the question off the screen and answer it properly.
      final question = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .firstWhere((s) => s.contains('×'));
      final nums = RegExp(r'\d+').allMatches(question).toList();
      final answer =
          int.parse(nums[0].group(0)!) * int.parse(nums[1].group(0)!);
      await tester.enterText(find.byType(TextField), '$answer');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // No Google Play in tests, so the parent is told Play is unreachable.
      expect(find.text('Google Play is not available'), findsOneWidget);
    });
  });

  testWidgets('the Parents area offers Google sign-in for a new phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      hostScreen(
        const ParentsDashboardScreen(),
        premium: PremiumService.forTesting(),
      ),
    );
    await tester.pump();

    expect(find.text('Free, with ads'), findsOneWidget);
    expect(find.text('Remove ads'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('New phone? Sign in to keep it ad-free.'), findsOneWidget);
  });

  testWidgets('the Parents area has a Donate button that goes to WhatsApp', (
    tester,
  ) async {
    await tester.pumpWidget(
      hostScreen(
        const ParentsDashboardScreen(),
        premium: PremiumService.forTesting(),
      ),
    );
    await tester.pump();

    expect(find.text('Donate to Qissora'), findsOneWidget);
    expect(find.text('Donate via WhatsApp'), findsOneWidget);
  });

  testWidgets('the Parents area offers no Donate button on iOS', (
    tester,
  ) async {
    PremiumService.appleForTesting = true;
    addTearDown(() => PremiumService.appleForTesting = null);
    await tester.pumpWidget(
      hostScreen(
        const ParentsDashboardScreen(),
        premium: PremiumService.forTesting(),
      ),
    );
    await tester.pump();

    expect(find.text('Donate to Qissora'), findsNothing);
    expect(find.text('Donate via WhatsApp'), findsNothing);
  });
}
