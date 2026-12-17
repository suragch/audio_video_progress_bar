import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:audio_video_progress_bar_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'PlaygroundPage renders presets, tabs, and switches modes cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('ProgressBar Playground'), findsOneWidget);
      expect(find.text('SoundHelix Song 2'), findsOneWidget);
      expect(find.byType(ProgressBar), findsOneWidget);

      // Switch through curated presets.
      for (final label in ['Music', 'Podcast', 'Video', 'Default']) {
        await tester.tap(find.widgetWithText(ChoiceChip, label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      // Switch through control tabs.
      for (final tab in ['Labels', 'Indicator', 'Theme', 'Track & Thumb']) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      // Toggle widget bounds and dark mode.
      await tester.tap(find.byTooltip('Show widget bounds'));
      await tester.pumpAndSettle();
      expect(
        find.text('Red outline shows ProgressBar layout bounds'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Switch to dark mode'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('PlaygroundPage adapts cleanly to wide desktop viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(
      find.textContaining('Drag the thumb, hover with a mouse'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'scrubbing ProgressBar on narrow viewport does not cause vertical jump',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyApp());
      // Wait for simulated fallback to populate duration.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();

      final barFinder = find.byType(ProgressBar);
      final initialRect = tester.getRect(barFinder);

      final gesture = await tester.startGesture(initialRect.center);
      await tester.pump();
      expect(tester.getRect(barFinder).top, initialRect.top);
      expect(tester.getRect(barFinder).height, initialRect.height);

      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(tester.getRect(barFinder).top, initialRect.top);
      expect(tester.getRect(barFinder).height, initialRect.height);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(barFinder).top, initialRect.top);
    },
  );
}
