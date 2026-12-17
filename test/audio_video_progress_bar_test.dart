import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ProgressBar widget exists', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProgressBar(
        progress: Duration.zero,
        total: Duration(minutes: 5),
      ),
    );

    final progressBarFinder = find.byType(ProgressBar);
    expect(progressBarFinder, findsOneWidget);
  });

  testWidgets('ProgressBar widget properties exists',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ProgressBar(
          progress: Duration.zero,
          total: const Duration(minutes: 5),
          buffered: const Duration(minutes: 1),
          onSeek: (duration) {},
          onDragStart: (ThumbDragDetails details) {},
          onDragUpdate: (ThumbDragDetails details) {},
          onDragEnd: () {},
          barHeight: 2.0,
          baseBarColor: const Color(0x00000000),
          progressBarColor: const Color(0x00000000),
          bufferedBarColor: const Color(0x00000000),
          thumbRadius: 20.0,
          barCapShape: BarCapShape.square,
          thumbColor: const Color(0x00000000),
          thumbGlowColor: const Color(0x00000000),
          thumbGlowRadius: 50.0,
          thumbCanPaintOutsideBar: false,
          timeLabelLocation: TimeLabelLocation.sides,
          timeLabelTextStyle: const TextStyle(color: Color(0x00000000)),
          timeLabelPadding: 0.0,
          thumb: const SizedBox(width: 10, height: 10),
          leftTimeLabelBuilder: (context, details) => Text(details.text),
          rightTimeLabelBuilder: (context, details) => Text(details.text),
          valueIndicatorBuilder: (context, details) => Text(details.text),
          valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
          valueIndicatorOffset: const Offset(0, -12),
          minInteractiveHeight: 48.0,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    expect(progressBar.progress, Duration.zero);
    expect(progressBar.total, const Duration(minutes: 5));
    expect(progressBar.buffered, const Duration(minutes: 1));
    expect(progressBar.onSeek, isNotNull);
    expect(progressBar.barHeight, 2.0);
    expect(progressBar.baseBarColor, const Color(0x00000000));
    expect(progressBar.progressBarColor, const Color(0x00000000));
    expect(progressBar.bufferedBarColor, const Color(0x00000000));
    expect(progressBar.thumbRadius, 20.0);
    expect(progressBar.barCapShape, BarCapShape.square);
    expect(progressBar.thumbColor, const Color(0x00000000));
    expect(progressBar.thumbGlowColor, const Color(0x00000000));
    expect(progressBar.thumbGlowRadius, 50.0);
    expect(progressBar.thumbCanPaintOutsideBar, false);
    expect(progressBar.thumb, isA<SizedBox>());
    expect(progressBar.timeLabelLocation, TimeLabelLocation.sides);
    expect(progressBar.timeLabelTextStyle,
        const TextStyle(color: Color(0x00000000)));
    expect(progressBar.timeLabelPadding, 0.0);
    expect(progressBar.leftTimeLabelBuilder, isNotNull);
    expect(progressBar.rightTimeLabelBuilder, isNotNull);
    expect(progressBar.valueIndicatorBuilder, isNotNull);
    expect(progressBar.valueIndicatorShowMode, ValueIndicatorShowMode.onActive);
    expect(progressBar.valueIndicatorOffset, const Offset(0, -12));
    expect(progressBar.minInteractiveHeight, 48.0);
  });

  testWidgets('TimeLabelLocation.below size correct',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.below,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(34.0));
  });

  testWidgets('TimeLabelLocation.above size correct',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.above,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(34.0));
  });

  testWidgets('TimeLabelLocation.sides size correct',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.sides,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(20.0));
  });

  testWidgets('TimeLabelLocation.none size correct',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.none,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(20.0));
  });

  testWidgets('ProgressBar default size is TimeLabelLocation.below',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(34.0));
  });

  testWidgets('Changing the thumb radius changes the widget size',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          thumbRadius: 30,
          timeLabelLocation: TimeLabelLocation.none,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(60.0));
  });

  testWidgets(
      'The height is the max of the font and thumb radius for TimeLabelLocation.sides',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          thumbRadius: 5,
          timeLabelLocation: TimeLabelLocation.sides,
        ),
      ),
    );

    ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
    expect(progressBar, isNotNull);

    final baseSize = tester.getSize(find.byType(ProgressBar));
    expect(baseSize.width, equals(800.0));
    expect(baseSize.height, equals(14.0));
  });

  group('timeLabelPadding -', () {
    testWidgets('Size with timeLabelPadding is correct when labels below',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration.zero,
            total: Duration(minutes: 5),
            timeLabelPadding: 10,
            timeLabelLocation: TimeLabelLocation.below,
          ),
        ),
      );

      ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
      expect(progressBar, isNotNull);

      final baseSize = tester.getSize(find.byType(ProgressBar));
      expect(baseSize.width, equals(800.0));
      expect(baseSize.height, equals(44.0));
    });

    testWidgets('Size with timeLabelPadding is correct when labels above',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration.zero,
            total: Duration(minutes: 5),
            timeLabelPadding: 10,
            timeLabelLocation: TimeLabelLocation.above,
          ),
        ),
      );

      ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
      expect(progressBar, isNotNull);

      final baseSize = tester.getSize(find.byType(ProgressBar));
      expect(baseSize.width, equals(800.0));
      expect(baseSize.height, equals(44.0));
    });

    testWidgets('Size with timeLabelPadding is correct when labels on sides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration.zero,
            total: Duration(minutes: 5),
            timeLabelPadding: 10,
            timeLabelLocation: TimeLabelLocation.sides,
          ),
        ),
      );

      ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
      expect(progressBar, isNotNull);

      final baseSize = tester.getSize(find.byType(ProgressBar));
      expect(baseSize.width, equals(800.0));
      expect(baseSize.height, equals(20.0));
    });

    testWidgets('Size with timeLabelPadding is correct when no labels',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration.zero,
            total: Duration(minutes: 5),
            timeLabelPadding: 10,
            timeLabelLocation: TimeLabelLocation.none,
          ),
        ),
      );

      ProgressBar progressBar = tester.firstWidget(find.byType(ProgressBar));
      expect(progressBar, isNotNull);

      final baseSize = tester.getSize(find.byType(ProgressBar));
      expect(baseSize.width, equals(800.0));
      expect(baseSize.height, equals(20.0));
    });
  });

  group('drag callbacks', () {
    testWidgets('methods called the right number of times',
        (WidgetTester tester) async {
      int seekCount = 0;
      int dragStartCount = 0;
      int dragUpdateCount = 0;
      int dragEndCount = 0;
      await tester.pumpWidget(
        ProgressBar(
          progress: Duration.zero,
          total: const Duration(minutes: 5),
          onSeek: (duration) {
            seekCount++;
          },
          onDragStart: (details) {
            dragStartCount++;
          },
          onDragUpdate: (details) {
            dragUpdateCount++;
          },
          onDragEnd: () {
            dragEndCount++;
          },
        ),
      );

      // drag from the middle of the widget to the far left side
      await tester.drag(find.byType(ProgressBar), const Offset(-100, 0));
      expect(seekCount, 1);
      expect(dragStartCount, 1);
      expect(dragUpdateCount, 2);
      expect(dragEndCount, 1);
    });

    testWidgets('callbacks have accurate duration values',
        (WidgetTester tester) async {
      Duration onSeekDuration = const Duration(seconds: 1);
      Duration onDragStartDuration = const Duration(seconds: 1);
      List<Duration> onDragUpdateDurations = [];
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 200,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(minutes: 5),
              onSeek: (duration) {
                onSeekDuration = duration;
              },
              onDragStart: (details) {
                onDragStartDuration = details.progress;
              },
              onDragUpdate: (details) {
                onDragUpdateDurations.add(details.progress);
              },
            ),
          ),
        ),
      );

      // drag from the middle of the widget to the far left side
      await tester.drag(find.byType(ProgressBar), const Offset(-100, 0));
      expect(onSeekDuration, Duration.zero);
      expect(onDragStartDuration, const Duration(minutes: 2, seconds: 30));
      expect(onDragUpdateDurations[0],
          const Duration(minutes: 1, seconds: 59, milliseconds: 231));
      expect(onDragUpdateDurations[1], Duration.zero);
    });

    testWidgets('callbacks have accurate position values for no side labels',
        (WidgetTester tester) async {
      ThumbDragDetails onDragStartDetails = const ThumbDragDetails();
      List<ThumbDragDetails> onDragDetails = [];
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 200,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(minutes: 5),
              onDragStart: (details) {
                onDragStartDetails = details;
              },
              onDragUpdate: (details) {
                onDragDetails.add(details);
              },
            ),
          ),
        ),
      );

      // drag from the middle of the widget to the far left side
      await tester.drag(find.byType(ProgressBar), const Offset(-100, 0));
      expect(onDragStartDetails.globalPosition, const Offset(400.0, 300.0));
      expect(onDragStartDetails.localPosition, const Offset(100.0, 17.0));
      expect(onDragDetails[0].globalPosition, const Offset(380.0, 300.0));
      expect(onDragDetails[0].localPosition, const Offset(80.0, 17.0));
      expect(onDragDetails[1].globalPosition, const Offset(300.0, 300.0));
      expect(onDragDetails[1].localPosition, const Offset(0.0, 17.0));
    });
  });

  group('ProgressBarTheme', () {
    testWidgets('applies theme values when widget properties are omitted',
        (WidgetTester tester) async {
      const baseColor = Color(0xFF112233);
      const bufferedColor = Color(0xFF223344);
      const progressColor = Color(0xFF334455);
      const thumbColor = Color(0xFF445566);
      const glowColor = Color(0xFF556677);

      await tester.pumpWidget(
        ProgressBarTheme(
          data: const ProgressBarThemeData(
            barHeight: 8.0,
            baseBarColor: baseColor,
            progressBarColor: progressColor,
            bufferedBarColor: bufferedColor,
            barCapShape: BarCapShape.square,
            thumbRadius: 20.0,
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 36.0,
            thumbCanPaintOutsideBar: false,
            timeLabelLocation: TimeLabelLocation.below,
            timeLabelTextStyle: TextStyle(fontSize: 20.0),
            timeLabelPadding: 6.0,
            valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
            valueIndicatorOffset: Offset(0, -14),
          ),
          child: Center(
            child: ProgressBar(
              progress: const Duration(minutes: 1),
              buffered: const Duration(minutes: 2),
              total: const Duration(minutes: 5),
              onSeek: (_) {},
            ),
          ),
        ),
      );

      // Height: 2 * thumbRadius (40) + textHeight (20) + timeLabelPadding (6) = 66.
      final barSize = tester.getSize(find.byType(ProgressBar));
      expect(barSize.height, 66.0);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('5:00'), findsOneWidget);

      // Verify paint properties while dragging so thumb glow is also painted.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line(
            color: baseColor,
            strokeWidth: 8.0,
          )
          ..line(
            color: bufferedColor,
            strokeWidth: 8.0,
          )
          ..line(
            color: progressColor,
            strokeWidth: 8.0,
          )
          ..circle(radius: 36.0, color: glowColor)
          ..circle(radius: 20.0, color: thumbColor),
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('widget properties override ProgressBarTheme values',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(
            barHeight: 12.0,
            progressBarColor: Color(0xFFFF0000),
            thumbRadius: 20.0,
            timeLabelLocation: TimeLabelLocation.none,
          ),
          child: Center(
            child: ProgressBar(
              progress: Duration.zero,
              total: Duration(minutes: 5),
              barHeight: 4.0,
              progressBarColor: Color(0xFF00FF00),
              thumbRadius: 12.0,
            ),
          ),
        ),
      );

      final barSize = tester.getSize(find.byType(ProgressBar));
      expect(barSize.height, 24.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..line(strokeWidth: 4.0)
          ..line(strokeWidth: 4.0)
          ..line(color: const Color(0xFF00FF00), strokeWidth: 4.0)
          ..circle(radius: 12.0, color: const Color(0xFF00FF00)),
      );
    });

    testWidgets('updates dynamically when ProgressBarTheme.data changes',
        (WidgetTester tester) async {
      const child = Center(
        child: ProgressBar(
          progress: Duration(minutes: 1),
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.none,
        ),
      );

      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(
            thumbRadius: 10.0,
            progressBarColor: Color(0xFFAA0000),
          ),
          child: child,
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 20.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFFAA0000))
          ..circle(radius: 10.0, color: const Color(0xFFAA0000)),
      );

      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(
            thumbRadius: 18.0,
            progressBarColor: Color(0xFF00AA00),
          ),
          child: child,
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 36.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFF00AA00))
          ..circle(radius: 18.0, color: const Color(0xFF00AA00)),
      );
    });

    testWidgets('ProgressBarTheme.merge merges with enclosing theme',
        (WidgetTester tester) async {
      late ProgressBarThemeData resolvedData;
      await tester.pumpWidget(
        ProgressBarTheme(
          data: const ProgressBarThemeData(
            barHeight: 10.0,
            progressBarColor: Color(0xFF123456),
            timeLabelLocation: TimeLabelLocation.none,
            timeLabelTextStyle: TextStyle(fontFamily: 'Roboto', fontSize: 12.0),
          ),
          child: ProgressBarTheme.merge(
            data: const ProgressBarThemeData(
              barHeight: 6.0,
              thumbRadius: 16.0,
              timeLabelTextStyle: TextStyle(fontSize: 18.0),
            ),
            child: Builder(
              builder: (context) {
                resolvedData = ProgressBarTheme.of(context);
                return const Center(
                  child: ProgressBar(
                    progress: Duration.zero,
                    total: Duration(minutes: 5),
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(resolvedData.barHeight, 6.0);
      expect(resolvedData.thumbRadius, 16.0);
      expect(resolvedData.progressBarColor, const Color(0xFF123456));
      expect(resolvedData.timeLabelLocation, TimeLabelLocation.none);
      expect(resolvedData.timeLabelTextStyle?.fontFamily, 'Roboto');
      expect(resolvedData.timeLabelTextStyle?.fontSize, 18.0);
      expect(tester.getSize(find.byType(ProgressBar)).height, 32.0);
    });

    testWidgets('of and maybeOf return expected values',
        (WidgetTester tester) async {
      ProgressBarThemeData? absentMaybe;
      late ProgressBarThemeData absentOf;
      ProgressBarThemeData? presentMaybe;
      late ProgressBarThemeData presentOf;

      await tester.pumpWidget(
        Builder(
          builder: (context) {
            absentMaybe = ProgressBarTheme.maybeOf(context);
            absentOf = ProgressBarTheme.of(context);
            return ProgressBarTheme(
              data: const ProgressBarThemeData(barHeight: 9.0),
              child: Builder(
                builder: (innerContext) {
                  presentMaybe = ProgressBarTheme.maybeOf(innerContext);
                  presentOf = ProgressBarTheme.of(innerContext);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      );

      expect(absentMaybe, isNull);
      expect(absentOf, const ProgressBarThemeData());
      expect(presentMaybe, const ProgressBarThemeData(barHeight: 9.0));
      expect(presentOf, const ProgressBarThemeData(barHeight: 9.0));
    });

    testWidgets('wrap captures and re-applies ProgressBarThemeData',
        (WidgetTester tester) async {
      const theme = ProgressBarTheme(
        data: ProgressBarThemeData(
          thumbRadius: 15.0,
          timeLabelLocation: TimeLabelLocation.none,
        ),
        child: SizedBox(),
      );

      await tester.pumpWidget(
        Builder(
          builder: (context) {
            return theme.wrap(
              context,
              const Center(
                child: ProgressBar(
                  progress: Duration.zero,
                  total: Duration(minutes: 5),
                ),
              ),
            );
          },
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 30.0);
    });
  });

  group('Ambient theme and color derivation', () {
    testWidgets('adopts DefaultSelectionStyle.cursorColor and derives colors',
        (WidgetTester tester) async {
      const cursorColor = Color(0xFFE91E63);
      await tester.pumpWidget(
        DefaultSelectionStyle(
          cursorColor: cursorColor,
          child: Center(
            child: ProgressBar(
              progress: const Duration(minutes: 1),
              buffered: const Duration(minutes: 2),
              total: const Duration(minutes: 5),
              timeLabelLocation: TimeLabelLocation.none,
              onSeek: (_) {},
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line(color: cursorColor.withValues(alpha: 0.24))
          ..line(color: cursorColor.withValues(alpha: 0.24))
          ..line(color: cursorColor)
          ..circle(radius: 30.0, color: cursorColor.withValues(alpha: 80 / 255))
          ..circle(radius: 10.0, color: cursorColor),
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets(
        'updates dynamically when DefaultSelectionStyle.cursorColor changes',
        (WidgetTester tester) async {
      const child = Center(
        child: ProgressBar(
          progress: Duration(minutes: 1),
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.none,
        ),
      );

      await tester.pumpWidget(
        const DefaultSelectionStyle(
          cursorColor: Color(0xFF009688),
          child: child,
        ),
      );

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFF009688))
          ..circle(color: const Color(0xFF009688)),
      );

      await tester.pumpWidget(
        const DefaultSelectionStyle(
          cursorColor: Color(0xFFFF5722),
          child: child,
        ),
      );

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFFFF5722))
          ..circle(color: const Color(0xFFFF5722)),
      );
    });

    testWidgets(
        'ProgressBarTheme and widget progressBarColor override DefaultSelectionStyle',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const DefaultSelectionStyle(
          cursorColor: Color(0xFF111111),
          child: ProgressBarTheme(
            data: ProgressBarThemeData(progressBarColor: Color(0xFF222222)),
            child: Center(
              child: ProgressBar(
                progress: Duration(minutes: 1),
                total: Duration(minutes: 5),
                timeLabelLocation: TimeLabelLocation.none,
              ),
            ),
          ),
        ),
      );

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFF222222))
          ..circle(color: const Color(0xFF222222)),
      );

      await tester.pumpWidget(
        const DefaultSelectionStyle(
          cursorColor: Color(0xFF111111),
          child: ProgressBarTheme(
            data: ProgressBarThemeData(progressBarColor: Color(0xFF222222)),
            child: Center(
              child: ProgressBar(
                progress: Duration(minutes: 1),
                total: Duration(minutes: 5),
                progressBarColor: Color(0xFF333333),
                timeLabelLocation: TimeLabelLocation.none,
              ),
            ),
          ),
        ),
      );

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line(color: const Color(0xFF333333))
          ..circle(color: const Color(0xFF333333)),
      );
    });

    testWidgets('falls back to Color(0xFF2196F3) when no color is provided',
        (WidgetTester tester) async {
      const fallback = Color(0xFF2196F3);
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            timeLabelLocation: TimeLabelLocation.none,
            onSeek: (_) {},
          ),
        ),
      );

      expect(
        find.byType(ProgressBar),
        paints
          ..line(color: fallback.withValues(alpha: 0.24))
          ..line(color: fallback.withValues(alpha: 0.24))
          ..line(color: fallback)
          ..circle(color: fallback),
      );
    });

    testWidgets(
        'derives thumbGlowColor from thumbColor independently of progressBarColor',
        (WidgetTester tester) async {
      const progressColor = Color(0xFF00BCD4);
      const thumbColor = Color(0xFF9C27B0);
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            buffered: const Duration(minutes: 2),
            total: const Duration(minutes: 5),
            progressBarColor: progressColor,
            thumbColor: thumbColor,
            timeLabelLocation: TimeLabelLocation.none,
            onSeek: (_) {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line(color: progressColor.withValues(alpha: 0.24))
          ..line(color: progressColor.withValues(alpha: 0.24))
          ..line(color: progressColor)
          ..circle(
            radius: 30.0,
            color: thumbColor.withValues(alpha: 80 / 255),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('DefaultTextStyle and MediaQuery merging', () {
    testWidgets('inherits DefaultTextStyle font size and updates dynamically',
        (WidgetTester tester) async {
      const child = Center(
        child: ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 5),
          timeLabelLocation: TimeLabelLocation.below,
        ),
      );

      await tester.pumpWidget(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 24.0),
          child: child,
        ),
      );
      // 20 (thumb diameter) + 24 (text height) = 44.
      expect(tester.getSize(find.byType(ProgressBar)).height, 44.0);

      await tester.pumpWidget(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 30.0),
          child: child,
        ),
      );
      expect(tester.getSize(find.byType(ProgressBar)).height, 50.0);
    });

    testWidgets(
        'partial timeLabelTextStyle merges with DefaultTextStyle on theme and widget',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 28.0, color: Color(0xFF123456)),
          child: ProgressBarTheme(
            data: ProgressBarThemeData(
              timeLabelTextStyle: TextStyle(fontStyle: FontStyle.italic),
            ),
            child: Center(
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(minutes: 5),
                timeLabelTextStyle: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      );

      // Inherited fontSize 28.0 is preserved across theme and widget merges:
      // 20 + 28 = 48.
      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
    });

    testWidgets('TextStyle(inherit: false) replaces DefaultTextStyle',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 30.0),
          child: Center(
            child: ProgressBar(
              progress: Duration.zero,
              total: Duration(minutes: 5),
              timeLabelTextStyle: TextStyle(inherit: false, fontSize: 10.0),
            ),
          ),
        ),
      );

      // Replaces 30.0 with 10.0: 20 + 10 = 30.
      expect(tester.getSize(find.byType(ProgressBar)).height, 30.0);
    });

    testWidgets('respects MediaQuery boldText', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(boldText: true),
          child: DefaultTextStyle(
            style: TextStyle(fontSize: 16.0),
            child: Center(
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(minutes: 5),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 36.0);
    });
  });

  group('ProgressBarThemeData unit tests and diagnostics', () {
    test('equality, hashCode, and copyWith', () {
      const data = ProgressBarThemeData(
        barHeight: 6.0,
        baseBarColor: Color(0xFF111111),
        progressBarColor: Color(0xFFFF0000),
        bufferedBarColor: Color(0xFF222222),
        barCapShape: BarCapShape.square,
        thumbRadius: 12.0,
        thumbColor: Color(0xFF333333),
        thumbGlowColor: Color(0xFF444444),
        thumbGlowRadius: 24.0,
        thumbCanPaintOutsideBar: false,
        timeLabelLocation: TimeLabelLocation.sides,
        timeLabelTextStyle: TextStyle(fontSize: 14.0),
        timeLabelPadding: 8.0,
        valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
        valueIndicatorOffset: Offset(2, -12),
        minInteractiveHeight: 48.0,
      );
      const same = ProgressBarThemeData(
        barHeight: 6.0,
        baseBarColor: Color(0xFF111111),
        progressBarColor: Color(0xFFFF0000),
        bufferedBarColor: Color(0xFF222222),
        barCapShape: BarCapShape.square,
        thumbRadius: 12.0,
        thumbColor: Color(0xFF333333),
        thumbGlowColor: Color(0xFF444444),
        thumbGlowRadius: 24.0,
        thumbCanPaintOutsideBar: false,
        timeLabelLocation: TimeLabelLocation.sides,
        timeLabelTextStyle: TextStyle(fontSize: 14.0),
        timeLabelPadding: 8.0,
        valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
        valueIndicatorOffset: Offset(2, -12),
        minInteractiveHeight: 48.0,
      );
      expect(data, same);
      expect(data.hashCode, same.hashCode);

      final updated = data.copyWith(
        barHeight: 8.0,
        thumbRadius: 14.0,
        valueIndicatorShowMode: ValueIndicatorShowMode.always,
        valueIndicatorOffset: const Offset(0, -16),
        minInteractiveHeight: 44.0,
      );
      expect(updated.barHeight, 8.0);
      expect(updated.thumbRadius, 14.0);
      expect(updated.progressBarColor, const Color(0xFFFF0000));
      expect(updated.barCapShape, BarCapShape.square);
      expect(updated.valueIndicatorShowMode, ValueIndicatorShowMode.always);
      expect(updated.valueIndicatorOffset, const Offset(0, -16));
      expect(updated.minInteractiveHeight, 44.0);
      expect(updated == data, isFalse);
      expect(data.copyWith(minInteractiveHeight: 44.0) == data, isFalse);
    });

    test('merge handles null, overrides, TextStyle merge, and inherit: false',
        () {
      const base = ProgressBarThemeData(
        barHeight: 5.0,
        progressBarColor: Color(0xFF111111),
        minInteractiveHeight: 48.0,
        timeLabelTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 12.0,
          color: Color(0xFFAAAAAA),
        ),
      );

      expect(base.merge(null), same(base));

      final merged = base.merge(
        const ProgressBarThemeData(
          barHeight: 10.0,
          thumbRadius: 15.0,
          timeLabelTextStyle: TextStyle(fontSize: 18.0),
        ),
      );
      expect(merged.barHeight, 10.0);
      expect(merged.thumbRadius, 15.0);
      expect(merged.progressBarColor, const Color(0xFF111111));
      expect(merged.minInteractiveHeight, 48.0);
      expect(merged.timeLabelTextStyle?.fontFamily, 'Roboto');
      expect(merged.timeLabelTextStyle?.fontSize, 18.0);
      expect(merged.timeLabelTextStyle?.color, const Color(0xFFAAAAAA));

      final overriddenHeight = base.merge(
        const ProgressBarThemeData(minInteractiveHeight: 32.0),
      );
      expect(overriddenHeight.minInteractiveHeight, 32.0);

      final replacedStyle = base.merge(
        const ProgressBarThemeData(
          timeLabelTextStyle: TextStyle(inherit: false, fontSize: 20.0),
        ),
      );
      expect(replacedStyle.timeLabelTextStyle?.inherit, isFalse);
      expect(replacedStyle.timeLabelTextStyle?.fontSize, 20.0);
      expect(replacedStyle.timeLabelTextStyle?.fontFamily, isNull);
    });

    test('lerp interpolates fields and handles identical and null endpoints',
        () {
      const a = ProgressBarThemeData(
        barHeight: 4.0,
        baseBarColor: Color(0xFF000000),
        progressBarColor: Color(0xFF000000),
        bufferedBarColor: Color(0xFF000000),
        barCapShape: BarCapShape.round,
        thumbRadius: 10.0,
        thumbColor: Color(0xFF000000),
        thumbGlowColor: Color(0xFF000000),
        thumbGlowRadius: 20.0,
        thumbCanPaintOutsideBar: true,
        timeLabelLocation: TimeLabelLocation.above,
        timeLabelTextStyle: TextStyle(fontSize: 10.0),
        timeLabelPadding: 0.0,
        valueIndicatorShowMode: ValueIndicatorShowMode.onDrag,
        valueIndicatorOffset: Offset(0, -10),
        minInteractiveHeight: 20.0,
      );
      const b = ProgressBarThemeData(
        barHeight: 12.0,
        baseBarColor: Color(0xFFFFFFFF),
        progressBarColor: Color(0xFFFFFFFF),
        bufferedBarColor: Color(0xFFFFFFFF),
        barCapShape: BarCapShape.square,
        thumbRadius: 20.0,
        thumbColor: Color(0xFFFFFFFF),
        thumbGlowColor: Color(0xFFFFFFFF),
        thumbGlowRadius: 40.0,
        thumbCanPaintOutsideBar: false,
        timeLabelLocation: TimeLabelLocation.sides,
        timeLabelTextStyle: TextStyle(fontSize: 20.0),
        timeLabelPadding: 10.0,
        valueIndicatorShowMode: ValueIndicatorShowMode.always,
        valueIndicatorOffset: Offset(10, -20),
        minInteractiveHeight: 60.0,
      );

      expect(ProgressBarThemeData.lerp(null, null, 0.5), isNull);
      expect(ProgressBarThemeData.lerp(a, a, 0.5), same(a));

      final atZero = ProgressBarThemeData.lerp(a, b, 0.0)!;
      expect(atZero.barHeight, 4.0);
      expect(atZero.barCapShape, BarCapShape.round);
      expect(atZero.thumbCanPaintOutsideBar, isTrue);
      expect(atZero.valueIndicatorOffset, const Offset(0, -10));
      expect(atZero.minInteractiveHeight, 20.0);

      final atQuarter = ProgressBarThemeData.lerp(a, b, 0.25)!;
      expect(atQuarter.barHeight, 6.0);
      expect(atQuarter.thumbRadius, 12.5);
      expect(atQuarter.thumbGlowRadius, 25.0);
      expect(atQuarter.timeLabelPadding, 2.5);
      expect(atQuarter.timeLabelTextStyle?.fontSize, 12.5);
      expect(atQuarter.barCapShape, BarCapShape.round);
      expect(atQuarter.timeLabelLocation, TimeLabelLocation.above);
      expect(atQuarter.valueIndicatorShowMode, ValueIndicatorShowMode.onDrag);
      expect(atQuarter.valueIndicatorOffset, const Offset(2.5, -12.5));
      expect(atQuarter.minInteractiveHeight, 30.0);

      final atHalf = ProgressBarThemeData.lerp(a, b, 0.5)!;
      expect(atHalf.barHeight, 8.0);
      expect(atHalf.barCapShape, BarCapShape.square);
      expect(atHalf.thumbCanPaintOutsideBar, isFalse);
      expect(atHalf.timeLabelLocation, TimeLabelLocation.sides);
      expect(atHalf.valueIndicatorShowMode, ValueIndicatorShowMode.always);
      expect(atHalf.valueIndicatorOffset, const Offset(5.0, -15.0));
      expect(atHalf.minInteractiveHeight, 40.0);

      final atOne = ProgressBarThemeData.lerp(a, b, 1.0)!;
      expect(atOne.barHeight, 12.0);
      expect(atOne.progressBarColor, const Color(0xFFFFFFFF));
      expect(atOne.minInteractiveHeight, 60.0);

      final fromNull = ProgressBarThemeData.lerp(null, b, 0.5)!;
      expect(fromNull.barHeight, 6.0);
      expect(fromNull.barCapShape, BarCapShape.square);
      expect(fromNull.minInteractiveHeight, 30.0);

      final toNull = ProgressBarThemeData.lerp(a, null, 0.25)!;
      expect(toNull.barHeight, 3.0);
      expect(toNull.barCapShape, BarCapShape.round);
      expect(toNull.minInteractiveHeight, 15.0);
    });

    test('debugFillProperties formats ProgressBar and ProgressBarThemeData',
        () {
      const emptyBar = ProgressBar(
        progress: Duration.zero,
        total: Duration(minutes: 5),
      );
      final emptyBuilder = DiagnosticPropertiesBuilder();
      emptyBar.debugFillProperties(emptyBuilder);
      final emptyNames = emptyBuilder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.name)
          .toList();
      expect(emptyNames, isNot(contains('buffered')));
      expect(emptyNames, isNot(contains('barHeight')));
      expect(emptyNames, isNot(contains('barCapShape')));
      expect(emptyNames, isNot(contains('timeLabelLocation')));
      expect(emptyNames, isNot(contains('thumbCanPaintOutsideBar')));
      expect(emptyNames, isNot(contains('thumb')));
      expect(emptyNames, isNot(contains('valueIndicatorShowMode')));
      expect(emptyNames, isNot(contains('valueIndicatorOffset')));
      expect(emptyNames, isNot(contains('minInteractiveHeight')));

      final styledBar = ProgressBar(
        progress: Duration.zero,
        total: const Duration(minutes: 5),
        barHeight: 6.0,
        barCapShape: BarCapShape.square,
        timeLabelLocation: TimeLabelLocation.sides,
        thumbCanPaintOutsideBar: false,
        thumb: const SizedBox(width: 10, height: 10),
        leftTimeLabelBuilder: (context, details) => Text(details.text),
        rightTimeLabelBuilder: (context, details) => Text(details.text),
        valueIndicatorBuilder: (context, details) => Text(details.text),
        valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
        valueIndicatorOffset: const Offset(0, -12),
        minInteractiveHeight: 48.0,
      );
      final styledBuilder = DiagnosticPropertiesBuilder();
      styledBar.debugFillProperties(styledBuilder);
      final styledDescription = styledBuilder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.toString())
          .join('\n');
      expect(styledDescription, contains('barCapShape: square'));
      expect(styledDescription, contains('timeLabelLocation: sides'));
      expect(styledDescription, contains('thumbCanPaintOutsideBar: false'));
      expect(styledDescription, contains('thumb: SizedBox'));
      expect(styledDescription, contains('leftTimeLabelBuilder'));
      expect(styledDescription, contains('rightTimeLabelBuilder'));
      expect(styledDescription, contains('valueIndicatorBuilder'));
      expect(styledDescription, contains('valueIndicatorShowMode: onActive'));
      expect(styledDescription,
          contains('valueIndicatorOffset: Offset(0.0, -12.0)'));
      expect(styledDescription, contains('minInteractiveHeight: 48.0'));

      const theme = ProgressBarTheme(
        data: ProgressBarThemeData(
          barHeight: 7.0,
          barCapShape: BarCapShape.round,
          valueIndicatorShowMode: ValueIndicatorShowMode.always,
          valueIndicatorOffset: Offset(0, -16),
          minInteractiveHeight: 44.0,
        ),
        child: SizedBox(),
      );
      final themeBuilder = DiagnosticPropertiesBuilder();
      theme.debugFillProperties(themeBuilder);
      final themeDescription = themeBuilder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.toString())
          .join('\n');
      expect(themeDescription, contains('barHeight: 7.0'));
      expect(themeDescription, contains('barCapShape: round'));
      expect(themeDescription, contains('valueIndicatorShowMode: always'));
      expect(themeDescription, contains('minInteractiveHeight: 44.0'));
      expect(themeDescription,
          contains('valueIndicatorOffset: Offset(0.0, -16.0)'));
      expect(themeDescription, isNot(contains('thumbRadius')));

      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final focusedBar = ProgressBar(
        progress: Duration.zero,
        total: const Duration(minutes: 5),
        focusNode: focusNode,
        autofocus: true,
      );
      final focusedBuilder = DiagnosticPropertiesBuilder();
      focusedBar.debugFillProperties(focusedBuilder);
      final focusedDescription = focusedBuilder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.toString())
          .join('\n');
      expect(focusedDescription, contains('focusNode:'));
      expect(focusedDescription, contains('autofocus'));
    });
  });

  group('thumb glow animation, hover, and focus', () {
    testWidgets(
        'animates glow radius and opacity when opening and closing on drag',
        (WidgetTester tester) async {
      const thumbColor = Color(0xFF0000FF);
      const glowColor = Color(0x800000FF);
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 40.0,
            timeLabelLocation: TimeLabelLocation.none,
            onSeek: (_) {},
          ),
        ),
      );

      // Initially no glow is painted.
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0, color: thumbColor),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pump();

      // At t = 0, the opening animation has not yet expanded the glow.
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Midpoint of the 100ms fastOutSlowIn opening animation.
      await tester.pump(const Duration(milliseconds: 50));
      final midT = Curves.fastOutSlowIn.transform(0.5);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(
            radius: 40.0 * midT,
            color: glowColor.withValues(alpha: glowColor.a * midT),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Complete the opening animation.
      await tester.pumpAndSettle();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 40.0, color: glowColor)
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Releasing animates the glow closed rather than snapping off immediately.
      await gesture.up();
      await tester.pump();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 40.0, color: glowColor)
          ..circle(radius: 10.0, color: thumbColor),
      );

      await tester.pump(const Duration(milliseconds: 50));
      final closingMidT = Curves.fastOutSlowIn.transform(0.5);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(
            radius: 40.0 * closingMidT,
            color: glowColor.withValues(alpha: glowColor.a * closingMidT),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      await tester.pumpAndSettle();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0, color: thumbColor),
      );
    });

    testWidgets(
        'hover shows click cursor and scales glow opacity to 50%, upgrading to 100% on drag',
        (WidgetTester tester) async {
      const thumbColor = Color(0xFF0000FF);
      const glowColor = Color(0x800000FF);
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: const Duration(minutes: 1),
              total: const Duration(minutes: 5),
              thumbColor: thumbColor,
              thumbGlowColor: glowColor,
              thumbGlowRadius: 30.0,
              timeLabelLocation: TimeLabelLocation.none,
              onSeek: (_) {},
            ),
          ),
        ),
      );

      final hoverGesture =
          await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(hoverGesture.removePointer);
      await hoverGesture.addPointer(location: const Offset(500, 500));
      await tester.pump();

      await hoverGesture.moveTo(tester.getCenter(find.byType(ProgressBar)));
      await tester.pumpAndSettle();

      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(
            radius: 30.0,
            color: glowColor.withValues(alpha: glowColor.a * 0.5),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Pressing while hovered upgrades glow to full opacity.
      await hoverGesture.down(tester.getCenter(find.byType(ProgressBar)));
      await tester.pumpAndSettle();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 30.0, color: glowColor)
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Releasing while still hovered returns to 50% opacity.
      await hoverGesture.up();
      await tester.pumpAndSettle();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(
            radius: 30.0,
            color: glowColor.withValues(alpha: glowColor.a * 0.5),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      // Moving mouse out fades out from 50% opacity rather than snapping to 100%.
      await hoverGesture.moveTo(const Offset(500, 500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final closingMidT = Curves.fastOutSlowIn.transform(0.5);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(
            radius: 30.0 * closingMidT,
            color: glowColor.withValues(alpha: glowColor.a * 0.5 * closingMidT),
          )
          ..circle(radius: 10.0, color: thumbColor),
      );

      await tester.pumpAndSettle();
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0, color: thumbColor),
      );
    });

    testWidgets(
        'focus opens glow at full opacity and supports arrow key seeking',
        (WidgetTester tester) async {
      const thumbColor = Color(0xFF0000FF);
      const glowColor = Color(0x800000FF);
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final sought = <Duration>[];

      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(seconds: 50),
            total: const Duration(seconds: 100),
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 30.0,
            timeLabelLocation: TimeLabelLocation.none,
            focusNode: focusNode,
            onSeek: sought.add,
          ),
        ),
      );

      focusNode.requestFocus();
      await tester.pumpAndSettle();

      expect(focusNode.hasFocus, isTrue);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 30.0, color: glowColor)
          ..circle(radius: 10.0, color: thumbColor),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(sought, <Duration>[
        const Duration(seconds: 55),
        const Duration(seconds: 60),
        const Duration(seconds: 55),
        const Duration(seconds: 50),
      ]);

      focusNode.unfocus();
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0, color: thumbColor),
      );
    });

    testWidgets('autofocus opens thumb glow on mount',
        (WidgetTester tester) async {
      const thumbColor = Color(0xFF0000FF);
      const glowColor = Color(0x800000FF);

      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 30.0,
            timeLabelLocation: TimeLabelLocation.none,
            autofocus: true,
            onSeek: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 30.0, color: glowColor)
          ..circle(radius: 10.0, color: thumbColor),
      );
    });

    testWidgets('unmounting while dragging disposes cleanly without errors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            timeLabelLocation: TimeLabelLocation.none,
            onSeek: (_) {},
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(const SizedBox());
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('Custom thumb widget', () {
    testWidgets(
        'default thumb: null paints circle with no thumb child RenderBox',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            timeLabelLocation: TimeLabelLocation.none,
            onSeek: (_) {},
          ),
        ),
      );

      final renderBar = tester.renderObject<RenderBox>(
        find.bySubtype<
            SlottedMultiChildRenderObjectWidget<Object, RenderBox>>(),
      );
      final children = <RenderObject>[];
      renderBar.visitChildren(children.add);
      expect(children, isEmpty);
      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 10.0),
      );
    });

    testWidgets('asymmetric thumb sizes widget height and ignores thumbRadius',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(
            thumbRadius: 25.0,
            thumbColor: Color(0xFFFF0000),
          ),
          child: Center(
            child: ProgressBar(
              progress: Duration.zero,
              total: Duration(minutes: 5),
              barHeight: 6.0,
              timeLabelLocation: TimeLabelLocation.none,
              thumb: SizedBox(width: 12, height: 50),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 50.0);

      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration.zero,
            total: Duration(minutes: 5),
            barHeight: 8.0,
            timeLabelLocation: TimeLabelLocation.below,
            timeLabelTextStyle: TextStyle(fontSize: 14.0),
            timeLabelPadding: 4.0,
            thumb: SizedBox(width: 32, height: 20),
          ),
        ),
      );

      // max(20, 8) + 14 + 4 = 38.
      expect(tester.getSize(find.byType(ProgressBar)).height, 38.0);
    });

    testWidgets(
        'TimeLabelLocation.sides accounts for custom thumb width when thumbCanPaintOutsideBar is true vs false',
        (WidgetTester tester) async {
      const thumbKey = Key('custom-thumb');

      Future<Duration> measureFirstTickDrag({
        required bool canPaintOutside,
      }) async {
        Duration? dragStartDuration;
        await tester.pumpWidget(
          Center(
            child: SizedBox(
              width: 300,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbCanPaintOutsideBar: canPaintOutside,
                timeLabelLocation: TimeLabelLocation.sides,
                leftTimeLabelBuilder: (_, __) => const SizedBox(width: 40),
                rightTimeLabelBuilder: (_, __) => const SizedBox(width: 40),
                thumb: const SizedBox(key: thumbKey, width: 32, height: 20),
                onDragStart: (details) => dragStartDuration = details.progress,
              ),
            ),
          ),
        );
        final barRect = tester.getRect(find.byType(ProgressBar));
        await tester.dragFrom(barRect.center, Offset.zero);
        await tester.pump();
        return dragStartDuration!;
      }

      // With symmetric left/right labels (40px each) and symmetric side gaps,
      // bar center is still at widget center -> 50s.
      expect(
        await measureFirstTickDrag(canPaintOutside: true),
        const Duration(seconds: 50),
      );

      // With left-only label (width 40) and thumb width 32:
      // canPaintOutside=true -> sideGap = 32/2 + 5 = 21 -> barDx = 61, barWidth = 239.
      // canPaintOutside=false -> sideGap = 5 -> barDx = 45, barWidth = 255.
      Duration? startTrue;
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(seconds: 100),
              barHeight: 4.0,
              thumbCanPaintOutsideBar: true,
              timeLabelLocation: TimeLabelLocation.left,
              leftTimeLabelBuilder: (_, __) => const SizedBox(width: 40),
              thumb: const SizedBox(key: thumbKey, width: 32, height: 20),
              onDragStart: (details) => startTrue = details.progress,
            ),
          ),
        ),
      );
      // Dragging at dx = 61 + 2 (barCapRadius) should map to 0s.
      final leftTopTrue = tester.getTopLeft(find.byType(ProgressBar));
      await tester.dragFrom(leftTopTrue + const Offset(63, 10), Offset.zero);
      await tester.pump();
      expect(startTrue, Duration.zero);

      Duration? startFalse;
      await tester.pumpWidget(
        Center(
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(seconds: 100),
              barHeight: 4.0,
              thumbCanPaintOutsideBar: false,
              timeLabelLocation: TimeLabelLocation.left,
              leftTimeLabelBuilder: (_, __) => const SizedBox(width: 40),
              thumb: const SizedBox(key: thumbKey, width: 32, height: 20),
              onDragStart: (details) => startFalse = details.progress,
            ),
          ),
        ),
      );
      // Dragging at dx = 45 + 2 (barCapRadius) should map to 0s.
      final leftTopFalse = tester.getTopLeft(find.byType(ProgressBar));
      await tester.dragFrom(leftTopFalse + const Offset(47, 10), Offset.zero);
      await tester.pump();
      expect(startFalse, Duration.zero);
    });

    testWidgets(
        'thumbCanPaintOutsideBar false clamps custom thumb center and handles narrow bars',
        (WidgetTester tester) async {
      const thumbKey = Key('clamped-thumb');

      await tester.pumpWidget(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: ProgressBar(
              progress: Duration.zero,
              total: Duration(seconds: 100),
              barHeight: 4.0,
              thumbCanPaintOutsideBar: false,
              timeLabelLocation: TimeLabelLocation.none,
              thumb: SizedBox(key: thumbKey, width: 32, height: 20),
            ),
          ),
        ),
      );

      expect(tester.getCenter(find.byKey(thumbKey)).dx, 16.0);

      await tester.pumpWidget(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: ProgressBar(
              progress: Duration(seconds: 100),
              total: Duration(seconds: 100),
              barHeight: 4.0,
              thumbCanPaintOutsideBar: false,
              timeLabelLocation: TimeLabelLocation.none,
              thumb: SizedBox(key: thumbKey, width: 32, height: 20),
            ),
          ),
        ),
      );

      expect(tester.getCenter(find.byKey(thumbKey)).dx, 200.0 - 16.0);

      // Narrow bar (width 20 < thumb.width 32) clamps cleanly without throwing.
      await tester.pumpWidget(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 20,
            child: ProgressBar(
              progress: Duration(seconds: 50),
              total: Duration(seconds: 100),
              barHeight: 4.0,
              thumbCanPaintOutsideBar: false,
              timeLabelLocation: TimeLabelLocation.none,
              thumb: SizedBox(key: thumbKey, width: 32, height: 20),
            ),
          ),
        ),
      );

      expect(tester.getCenter(find.byKey(thumbKey)).dx, 10.0);
    });

    testWidgets(
        'dragging moves custom thumb visually without rebuilding const thumb or relayout',
        (WidgetTester tester) async {
      const thumbKey = Key('drag-thumb');
      int thumbBuildCount = 0;
      Duration? sought;

      final cachedThumb = Builder(
        key: thumbKey,
        builder: (context) {
          thumbBuildCount++;
          return const SizedBox(width: 20, height: 20);
        },
      );

      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(seconds: 100),
              barHeight: 4.0,
              timeLabelLocation: TimeLabelLocation.none,
              thumb: cachedThumb,
              onSeek: (d) => sought = d,
            ),
          ),
        ),
      );

      expect(thumbBuildCount, 1);
      final renderBar = tester.renderObject<RenderBox>(
        find.byType(ProgressBar),
      );
      final initialCenter = tester.getCenter(find.byKey(thumbKey));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pump();
      expect(renderBar.debugNeedsLayout, isFalse);

      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(renderBar.debugNeedsLayout, isFalse);
      final movedCenter = tester.getCenter(find.byKey(thumbKey));
      expect(movedCenter.dx, greaterThan(initialCenter.dx));

      await gesture.up();
      await tester.pumpAndSettle();

      expect(sought, isNotNull);
      expect(thumbBuildCount, 1);
    });

    testWidgets('supports composited layers inside custom thumb without errors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration(seconds: 30),
            total: Duration(seconds: 100),
            timeLabelLocation: TimeLabelLocation.none,
            thumb: RepaintBoundary(
              child: Opacity(
                opacity: 0.75,
                child: SizedBox(width: 24, height: 24),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('TimeLabelLocation.left/right, builders, and formatDuration', () {
    test(
        'ProgressBar.formatDuration handles zero, minutes, hours, and negatives',
        () {
      expect(ProgressBar.formatDuration(Duration.zero), '0:00');
      expect(
        ProgressBar.formatDuration(const Duration(minutes: 3, seconds: 5)),
        '3:05',
      );
      expect(
        ProgressBar.formatDuration(const Duration(minutes: 12, seconds: 45)),
        '12:45',
      );
      expect(
        ProgressBar.formatDuration(
            const Duration(hours: 1, minutes: 5, seconds: 9)),
        '1:05:09',
      );
      expect(
        ProgressBar.formatDuration(const Duration(minutes: -3, seconds: -10)),
        '-3:10',
      );
      expect(
        ProgressBar.formatDuration(
            const Duration(hours: -1, minutes: -5, seconds: -9)),
        '-1:05:09',
      );
    });

    testWidgets(
        'TimeLabelLocation.left and right render combined label and map drag to shortened bar',
        (WidgetTester tester) async {
      Duration? soughtLeft;
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(minutes: 5),
              barHeight: 4.0,
              thumbRadius: 10.0,
              timeLabelLocation: TimeLabelLocation.left,
              onSeek: (d) => soughtLeft = d,
            ),
          ),
        ),
      );

      expect(find.text('0:00 / 5:00'), findsOneWidget);
      final leftLabelRect = tester.getRect(find.text('0:00 / 5:00'));
      expect(leftLabelRect.left, 0.0);

      // Drag to the far right edge -> 5:00.
      await tester.dragFrom(
        const Offset(200, 10),
        const Offset(100, 0),
      );
      await tester.pumpAndSettle();
      expect(soughtLeft, const Duration(minutes: 5));

      Duration? soughtRight;
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(minutes: 5),
              barHeight: 4.0,
              thumbRadius: 10.0,
              timeLabelLocation: TimeLabelLocation.right,
              onSeek: (d) => soughtRight = d,
            ),
          ),
        ),
      );

      expect(find.text('0:00 / 5:00'), findsOneWidget);
      final rightLabelRect = tester.getRect(find.text('0:00 / 5:00'));
      expect(rightLabelRect.right, 300.0);

      // Drag to the far left edge -> 0:00.
      await tester.dragFrom(
        const Offset(50, 10),
        const Offset(-50, 0),
      );
      await tester.pumpAndSettle();
      expect(soughtRight, Duration.zero);
    });

    testWidgets(
        'leftTimeLabelBuilder and rightTimeLabelBuilder respect location and update live during drag and keyboard seek',
        (WidgetTester tester) async {
      int leftCalls = 0;
      int rightCalls = 0;

      // TimeLabelLocation.left ignores rightTimeLabelBuilder.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ProgressBar(
              progress: const Duration(seconds: 3),
              total: const Duration(minutes: 3, seconds: 13),
              timeLabelLocation: TimeLabelLocation.left,
              leftTimeLabelBuilder: (context, details) {
                leftCalls++;
                expect(details.text, '0:03 / 3:13');
                expect(
                    details.remaining, const Duration(minutes: 3, seconds: 10));
                expect(details.location, TimeLabelLocation.left);
                return Text('L:${details.text}');
              },
              rightTimeLabelBuilder: (context, details) {
                rightCalls++;
                return Text('R:${details.text}');
              },
            ),
          ),
        ),
      );
      expect(find.text('L:0:03 / 3:13'), findsOneWidget);
      expect(leftCalls, 1);
      expect(rightCalls, 0);

      // TimeLabelLocation.right ignores leftTimeLabelBuilder.
      leftCalls = 0;
      rightCalls = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ProgressBar(
              progress: const Duration(seconds: 3),
              total: const Duration(minutes: 3, seconds: 13),
              timeLabelLocation: TimeLabelLocation.right,
              leftTimeLabelBuilder: (context, details) {
                leftCalls++;
                return Text('L:${details.text}');
              },
              rightTimeLabelBuilder: (context, details) {
                rightCalls++;
                return Text('R:${details.text}');
              },
            ),
          ),
        ),
      );
      expect(find.text('R:0:03 / 3:13'), findsOneWidget);
      expect(leftCalls, 0);
      expect(rightCalls, 1);

      // TimeLabelLocation.none calls neither builder.
      leftCalls = 0;
      rightCalls = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ProgressBar(
              progress: const Duration(seconds: 3),
              total: const Duration(minutes: 3, seconds: 13),
              timeLabelLocation: TimeLabelLocation.none,
              leftTimeLabelBuilder: (_, __) {
                leftCalls++;
                return const SizedBox();
              },
              rightTimeLabelBuilder: (_, __) {
                rightCalls++;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(leftCalls, 0);
      expect(rightCalls, 0);

      // Swapped + remaining time builders update live on drag and keyboard seek.
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      Duration currentProgress = Duration.zero;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: ProgressBar(
                  progress: currentProgress,
                  total: const Duration(seconds: 100),
                  barHeight: 4.0,
                  focusNode: focusNode,
                  onSeek: (d) => setState(() => currentProgress = d),
                  timeLabelLocation: TimeLabelLocation.below,
                  leftTimeLabelBuilder: (context, details) => Text(
                      'total:${ProgressBar.formatDuration(details.total)}'),
                  rightTimeLabelBuilder: (context, details) => Text(
                    'rem:-${ProgressBar.formatDuration(details.remaining)} '
                    'prog:${ProgressBar.formatDuration(details.progress)}',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('total:1:40'), findsOneWidget);
      expect(find.text('rem:-1:40 prog:0:00'), findsOneWidget);

      final gesture = await tester.startGesture(const Offset(100, 10));
      await tester.pump();
      expect(find.text('rem:-0:50 prog:0:50'), findsOneWidget);

      await gesture.up();
      await tester.pumpAndSettle();

      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(find.text('rem:-0:45 prog:0:55'), findsOneWidget);
    });

    testWidgets(
        'timeLabelTextStyle inherits in label builders without leaking into thumb or valueIndicator',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(
            initialEntries: <OverlayEntry>[
              OverlayEntry(
                builder: (context) => DefaultTextStyle(
                  style:
                      const TextStyle(fontSize: 12.0, color: Color(0xFF000000)),
                  child: ProgressBarTheme(
                    data: const ProgressBarThemeData(
                      timeLabelTextStyle: TextStyle(
                        fontSize: 22.0,
                        color: Color(0xFFAA1122),
                      ),
                    ),
                    child: Center(
                      child: ProgressBar(
                        progress: const Duration(seconds: 10),
                        total: const Duration(seconds: 100),
                        timeLabelLocation: TimeLabelLocation.below,
                        leftTimeLabelBuilder: (context, details) =>
                            Text('lbl:${details.text}'),
                        thumb: const Text('thumb'),
                        valueIndicatorShowMode: ValueIndicatorShowMode.always,
                        valueIndicatorBuilder: (context, details) =>
                            const Text('ind'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final labelContext = tester.element(find.text('lbl:0:10'));
      final thumbContext = tester.element(find.text('thumb'));
      final indicatorContext = tester.element(find.text('ind'));

      expect(DefaultTextStyle.of(labelContext).style.fontSize, 22.0);
      expect(
        DefaultTextStyle.of(labelContext).style.color,
        const Color(0xFFAA1122),
      );
      expect(DefaultTextStyle.of(thumbContext).style.fontSize, 12.0);
      expect(
        DefaultTextStyle.of(thumbContext).style.color,
        const Color(0xFF000000),
      );
      expect(DefaultTextStyle.of(indicatorContext).style.fontSize, 12.0);
    });

    testWidgets(
        'default labels deduplicate identical formatted strings during sub-second drag and keep right label unchanged',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 500,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(seconds: 5),
              barHeight: 4.0,
              timeLabelLocation: TimeLabelLocation.below,
              onSeek: (_) {},
            ),
          ),
        ),
      );

      final initialRightText = tester.widget<Text>(find.text('0:05'));
      final gesture = await tester.startGesture(const Offset(120, 10));
      await tester.pump();

      // At 118/496 of 5s (~1.189s), left label is '0:01'.
      final leftAtOneSec = tester.widget<Text>(find.text('0:01'));

      // Move by 10px (~1.290s, still '0:01').
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump();

      expect(
        identical(tester.widget<Text>(find.text('0:01')), leftAtOneSec),
        isTrue,
      );
      expect(
        identical(tester.widget<Text>(find.text('0:05')), initialRightText),
        isTrue,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('default labels respect MediaQuery textScaler',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: DefaultTextStyle(
            style: TextStyle(fontSize: 10.0),
            child: Center(
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(minutes: 5),
                thumbRadius: 5.0,
                timeLabelLocation: TimeLabelLocation.below,
              ),
            ),
          ),
        ),
      );

      // 2 * 5 (thumb diameter = 10) + 10 * 2.0 (scaled text = 20) = 30.
      expect(tester.getSize(find.byType(ProgressBar)).height, 30.0);
    });
  });

  group('Value indicator (valueIndicatorBuilder)', () {
    Widget wrapWithOverlay(Widget child) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(builder: (context) => child),
          ],
        ),
      );
    }

    testWidgets(
        'null valueIndicatorBuilder creates no OverlayPortal and sets alwaysNeedsCompositing false',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        wrapWithOverlay(
          const Center(
            child: ProgressBar(
              progress: Duration(seconds: 30),
              total: Duration(minutes: 5),
            ),
          ),
        ),
      );

      expect(find.byType(OverlayPortal), findsNothing);
      expect(tester.layers.whereType<LeaderLayer>(), isEmpty);
    });

    testWidgets(
        'ValueIndicatorShowMode.onDrag appears on drag, updates live, and fades out on release',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        wrapWithOverlay(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                timeLabelLocation: TimeLabelLocation.none,
                onSeek: (_) {},
                valueIndicatorBuilder: (context, details) {
                  return Text(
                    'VI:${details.text}:${details.isDragging}',
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('VI:'), findsNothing);

      final gesture = await tester.startGesture(const Offset(100, 10));
      await tester.pumpAndSettle();
      expect(find.text('VI:0:50:true'), findsOneWidget);

      await gesture.moveTo(const Offset(150, 10));
      await tester.pump();
      expect(find.text('VI:1:15:true'), findsOneWidget);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.textContaining('VI:'), findsNothing);
    });

    testWidgets(
        'ValueIndicatorShowMode.onActive appears on hover and keyboard focus',
        (WidgetTester tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        wrapWithOverlay(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: const Duration(seconds: 25),
                total: const Duration(seconds: 100),
                focusNode: focusNode,
                timeLabelLocation: TimeLabelLocation.none,
                onSeek: (_) {},
                valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
                valueIndicatorBuilder: (context, details) {
                  return Text(
                    'H:${details.isHovered}:F:${details.isFocused}:${details.text}',
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('H:'), findsNothing);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(500, 500));
      await tester.pump();

      await mouse.moveTo(tester.getCenter(find.byType(ProgressBar)));
      await tester.pumpAndSettle();
      expect(find.text('H:true:F:false:0:25'), findsOneWidget);

      await mouse.moveTo(const Offset(500, 500));
      await tester.pumpAndSettle();
      expect(find.textContaining('H:'), findsNothing);

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('H:false:F:true:0:25'), findsOneWidget);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(find.textContaining('H:'), findsNothing);
    });

    testWidgets(
        'ValueIndicatorShowMode.always shows immediately and updates when progress changes',
        (WidgetTester tester) async {
      final progressNotifier =
          ValueNotifier<Duration>(const Duration(seconds: 10));
      addTearDown(progressNotifier.dispose);

      await tester.pumpWidget(
        wrapWithOverlay(
          ValueListenableBuilder<Duration>(
            valueListenable: progressNotifier,
            builder: (context, progress, _) => Center(
              child: ProgressBar(
                progress: progress,
                total: const Duration(seconds: 100),
                timeLabelLocation: TimeLabelLocation.none,
                valueIndicatorShowMode: ValueIndicatorShowMode.always,
                valueIndicatorBuilder: (context, details) =>
                    Text('ALWAYS:${details.text}'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ALWAYS:0:10'), findsOneWidget);

      progressNotifier.value = const Duration(seconds: 42);
      await tester.pumpAndSettle();
      expect(find.text('ALWAYS:0:42'), findsOneWidget);
    });

    testWidgets(
        'valueIndicatorOffset positions indicator relative to top-center of default and custom thumbs',
        (WidgetTester tester) async {
      const indicatorKey = Key('indicator');
      const customThumbKey = Key('custom-thumb');
      final useCustomThumb = ValueNotifier<bool>(false);
      addTearDown(useCustomThumb.dispose);

      await tester.pumpWidget(
        wrapWithOverlay(
          ValueListenableBuilder<bool>(
            valueListenable: useCustomThumb,
            builder: (context, custom, _) => Center(
              child: SizedBox(
                width: 200,
                child: ProgressBar(
                  progress: const Duration(seconds: 50),
                  total: const Duration(seconds: 100),
                  thumbRadius: 10.0,
                  timeLabelLocation: TimeLabelLocation.none,
                  thumb: custom
                      ? const SizedBox(
                          key: customThumbKey, width: 12, height: 50)
                      : null,
                  valueIndicatorShowMode: ValueIndicatorShowMode.always,
                  valueIndicatorOffset:
                      custom ? const Offset(4, -12) : const Offset(0, -10),
                  valueIndicatorBuilder: (_, __) =>
                      const SizedBox(key: indicatorKey, width: 40, height: 20),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final barRect = tester.getRect(find.byType(ProgressBar));
      final defaultIndRect = tester.getRect(find.byKey(indicatorKey));
      expect(defaultIndRect.bottomCenter.dx, closeTo(barRect.center.dx, 0.5));
      expect(defaultIndRect.bottom, closeTo(barRect.top - 10.0, 0.5));

      useCustomThumb.value = true;
      await tester.pumpAndSettle();

      final thumbRect = tester.getRect(find.byKey(customThumbKey));
      final customIndRect = tester.getRect(find.byKey(indicatorKey));
      expect(
        customIndRect.bottomCenter.dx,
        closeTo(thumbRect.topCenter.dx + 4.0, 0.5),
      );
      expect(customIndRect.bottom, closeTo(thumbRect.top - 12.0, 0.5));
    });

    testWidgets(
        'renders safely without Overlay and indicator ignores pointer events',
        (WidgetTester tester) async {
      // Bare widget without Overlay does not throw.
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(seconds: 10),
            total: const Duration(seconds: 100),
            valueIndicatorShowMode: ValueIndicatorShowMode.always,
            valueIndicatorBuilder: (context, details) => Text(details.text),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(OverlayPortal), findsNothing);

      // Indicator overlapping the bar uses IgnorePointer and never blocks drags.
      Duration? sought;
      await tester.pumpWidget(
        wrapWithOverlay(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                timeLabelLocation: TimeLabelLocation.none,
                valueIndicatorShowMode: ValueIndicatorShowMode.always,
                valueIndicatorOffset: const Offset(0, 20),
                valueIndicatorBuilder: (_, __) =>
                    const SizedBox(width: 200, height: 40),
                onSeek: (d) => sought = d,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragFrom(const Offset(100, 10), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(sought, isNotNull);
    });

    testWidgets(
        'value indicator inherits inner DefaultTextStyle rather than root Overlay error style',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(
              fontSize: 48.0,
              decoration: TextDecoration.underline,
            ),
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => DefaultTextStyle(
                    style: const TextStyle(
                      fontSize: 14.0,
                      decoration: TextDecoration.none,
                      color: Color(0xFF112233),
                    ),
                    child: Center(
                      child: ProgressBar(
                        progress: const Duration(seconds: 15),
                        total: const Duration(seconds: 100),
                        timeLabelLocation: TimeLabelLocation.none,
                        valueIndicatorShowMode: ValueIndicatorShowMode.always,
                        valueIndicatorBuilder: (context, details) =>
                            Text('IND:${details.text}'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final indicatorContext = tester.element(find.text('IND:0:15'));
      final style = DefaultTextStyle.of(indicatorContext).style;
      expect(style.fontSize, 14.0);
      expect(style.decoration, TextDecoration.none);
      expect(style.color, const Color(0xFF112233));
    });
  });

  group('Custom thumb glow default, read-only mode, data classes, and asserts',
      () {
    testWidgets(
        'custom thumb disables glow by default (even when themed) unless thumbGlowRadius is explicitly set',
        (WidgetTester tester) async {
      const glowColor = Color(0x800000FF);

      await tester.pumpWidget(
        ProgressBarTheme(
          data: const ProgressBarThemeData(
            thumbGlowColor: glowColor,
            thumbGlowRadius: 30.0,
          ),
          child: Center(
            child: ProgressBar(
              progress: const Duration(minutes: 1),
              total: const Duration(minutes: 5),
              timeLabelLocation: TimeLabelLocation.none,
              thumb: const SizedBox(width: 20, height: 20),
              onSeek: (_) {},
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        isNot(paints..circle(color: glowColor)),
      );

      await gesture.up();
      await tester.pumpAndSettle();

      // Explicit thumbGlowRadius opts back into the glow behind custom thumb.
      await tester.pumpWidget(
        Center(
          child: ProgressBar(
            progress: const Duration(minutes: 1),
            total: const Duration(minutes: 5),
            thumbGlowColor: glowColor,
            thumbGlowRadius: 24.0,
            timeLabelLocation: TimeLabelLocation.none,
            thumb: const SizedBox(width: 20, height: 20),
            onSeek: (_) {},
          ),
        ),
      );

      final gesture2 = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..line()
          ..line()
          ..line()
          ..circle(radius: 24.0, color: glowColor),
      );

      await gesture2.up();
      await tester.pumpAndSettle();
    });

    testWidgets(
        'read-only mode disables drag, hover, focus, and semantic seek actions when all callbacks are null',
        (WidgetTester tester) async {
      const glowColor = Color(0x800000FF);
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      int backgroundTaps = 0;

      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => backgroundTaps++,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 200,
                  child: ProgressBar(
                    progress: const Duration(seconds: 20),
                    total: const Duration(seconds: 100),
                    thumbGlowColor: glowColor,
                    thumbGlowRadius: 30.0,
                    focusNode: focusNode,
                    autofocus: true,
                    timeLabelLocation: TimeLabelLocation.below,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Autofocus and explicit focus requests do not focus a read-only bar.
        expect(focusNode.hasFocus, isFalse);
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isFalse);

        // Hover does not show click cursor or glow.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: const Offset(500, 500));
        await tester.pump();
        await mouse.moveTo(tester.getCenter(find.byType(ProgressBar)));
        await tester.pumpAndSettle();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          isNot(SystemMouseCursors.click),
        );
        expect(
          find.byType(ProgressBar),
          isNot(paints..circle(radius: 30.0)),
        );

        // Dragging does not change the displayed progress label.
        await tester.drag(find.byType(ProgressBar), const Offset(80, 0));
        await tester.pumpAndSettle();
        expect(find.text('0:20'), findsOneWidget);

        // Taps pass through to parent GestureDetector.
        await tester.tap(find.byType(ProgressBar));
        await tester.pump();
        expect(backgroundTaps, 1);

        // Semantics still reports label and value, without increase/decrease actions.
        final node = tester.getSemantics(find.byType(ProgressBar));
        final data = node.getSemanticsData();
        expect(data.label, 'Progress bar');
        expect(data.value, '20%');
        expect(data.hasAction(SemanticsAction.increase), isFalse);
        expect(data.hasAction(SemanticsAction.decrease), isFalse);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets(
        'transitioning from interactive to read-only mid-drag cancels drag and restores progress',
        (WidgetTester tester) async {
      final interactiveNotifier = ValueNotifier<bool>(true);
      addTearDown(interactiveNotifier.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: interactiveNotifier,
          builder: (context, isInteractive, _) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: const Duration(seconds: 20),
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                timeLabelLocation: TimeLabelLocation.below,
                onSeek: isInteractive ? (_) {} : null,
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(const Offset(150, 10));
      await tester.pump();
      expect(find.text('1:15'), findsOneWidget);

      // Disable interactivity while dragging.
      interactiveNotifier.value = false;
      await tester.pumpAndSettle();
      expect(find.text('0:20'), findsOneWidget);

      await gesture.moveBy(const Offset(20, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('0:20'), findsOneWidget);
    });

    testWidgets('TimeLabelDetails.location reflects themed TimeLabelLocation',
        (WidgetTester tester) async {
      TimeLabelLocation? capturedLocation;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ProgressBarTheme(
            data: const ProgressBarThemeData(
              timeLabelLocation: TimeLabelLocation.right,
            ),
            child: Center(
              child: ProgressBar(
                progress: const Duration(seconds: 10),
                total: const Duration(seconds: 60),
                rightTimeLabelBuilder: (context, details) {
                  capturedLocation = details.location;
                  return Text(details.text);
                },
              ),
            ),
          ),
        ),
      );

      expect(capturedLocation, TimeLabelLocation.right);
    });

    test(
        'TimeLabelDetails, ValueIndicatorDetails, and ThumbDragDetails equality and toString',
        () {
      const t1 = TimeLabelDetails(
        progress: Duration(seconds: 10),
        total: Duration(seconds: 60),
        text: '0:10',
        location: TimeLabelLocation.below,
      );
      const t2 = TimeLabelDetails(
        progress: Duration(seconds: 10),
        total: Duration(seconds: 60),
        text: '0:10',
        location: TimeLabelLocation.below,
      );
      const t3 = TimeLabelDetails(
        progress: Duration(seconds: 10),
        total: Duration(seconds: 60),
        text: '0:10',
        location: TimeLabelLocation.left,
      );
      expect(t1, t2);
      expect(t1.hashCode, t2.hashCode);
      expect(t1, isNot(t3));
      expect(t1.remaining, const Duration(seconds: 50));
      expect(t1.toString(), contains('TimeLabelDetails'));
      expect(t1.toString(), contains('location: TimeLabelLocation.below'));

      const v1 = ValueIndicatorDetails(
        progress: Duration(seconds: 15),
        total: Duration(seconds: 60),
        text: '0:15',
        isDragging: true,
        isHovered: false,
        isFocused: false,
      );
      const v2 = ValueIndicatorDetails(
        progress: Duration(seconds: 15),
        total: Duration(seconds: 60),
        text: '0:15',
        isDragging: true,
        isHovered: false,
        isFocused: false,
      );
      const v3 = ValueIndicatorDetails(
        progress: Duration(seconds: 15),
        total: Duration(seconds: 60),
        text: '0:15',
        isDragging: false,
        isHovered: true,
        isFocused: false,
      );
      expect(v1, v2);
      expect(v1.hashCode, v2.hashCode);
      expect(v1, isNot(v3));
      expect(v1.remaining, const Duration(seconds: 45));
      expect(v1.toString(), contains('ValueIndicatorDetails'));
      expect(v1.toString(), contains('isDragging: true'));

      const d1 = ThumbDragDetails(
        progress: Duration(seconds: 30),
        globalPosition: Offset(10, 20),
        localPosition: Offset(5, 10),
      );
      const d2 = ThumbDragDetails(
        progress: Duration(seconds: 30),
        globalPosition: Offset(10, 20),
        localPosition: Offset(5, 10),
      );
      const d3 = ThumbDragDetails(
        progress: Duration(seconds: 31),
        globalPosition: Offset(10, 20),
        localPosition: Offset(5, 10),
      );
      expect(d1, d2);
      expect(d1.hashCode, d2.hashCode);
      expect(d1, isNot(d3));
      expect(d1.toString(), contains('progress: 0:00:30.000000'));
    });

    test('ProgressBar and ProgressBarThemeData assert non-negative sizes', () {
      expect(
        () => ProgressBar(
          progress: Duration.zero,
          total: const Duration(minutes: 1),
          barHeight: -1.0,
        ),
        throwsAssertionError,
      );
      expect(
        () => ProgressBar(
          progress: Duration.zero,
          total: const Duration(minutes: 1),
          thumbRadius: -1.0,
        ),
        throwsAssertionError,
      );
      expect(
        () => ProgressBar(
          progress: Duration.zero,
          total: const Duration(minutes: 1),
          thumbGlowRadius: -1.0,
        ),
        throwsAssertionError,
      );
      expect(
        () => ProgressBarThemeData(barHeight: -1.0),
        throwsAssertionError,
      );
      expect(
        () => ProgressBarThemeData(thumbRadius: -1.0),
        throwsAssertionError,
      );
      expect(
        () => ProgressBarThemeData(thumbGlowRadius: -1.0),
        throwsAssertionError,
      );

      // Zero values remain valid.
      expect(
        const ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 1),
          barHeight: 0.0,
          thumbRadius: 0.0,
          thumbGlowRadius: 0.0,
        ).thumbRadius,
        0.0,
      );
      expect(
        const ProgressBarThemeData(
          barHeight: 0.0,
          thumbRadius: 0.0,
          thumbGlowRadius: 0.0,
        ).thumbGlowRadius,
        0.0,
      );
    });
  });

  group('Expanded hit area (minInteractiveHeight)', () {
    testWidgets(
        'TimeLabelLocation.none expands height while keeping bar/thumb centered and draggable near top and bottom edges',
        (WidgetTester tester) async {
      ThumbDragDetails? startDetails;
      ThumbDragDetails? lastUpdateDetails;
      var dragEndCount = 0;
      Duration? seekDuration;

      await tester.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 204,
            child: ProgressBar(
              progress: Duration.zero,
              total: const Duration(seconds: 100),
              barHeight: 4.0,
              thumbRadius: 4.0,
              minInteractiveHeight: 48.0,
              timeLabelLocation: TimeLabelLocation.none,
              onDragStart: (d) => startDetails = d,
              onDragUpdate: (d) => lastUpdateDetails = d,
              onDragEnd: () => dragEndCount++,
              onSeek: (d) => seekDuration = d,
            ),
          ),
        ),
      );

      final barSize = tester.getSize(find.byType(ProgressBar));
      expect(barSize, const Size(204.0, 48.0));

      // Painted bar is translated to barOrigin.dy = 20.0 and centered in visualBarHeight = 8.0 (y = 24.0).
      expect(
        find.byType(ProgressBar),
        paints
          ..save()
          ..translate(x: 0.0, y: 20.0)
          ..line(
            p1: const Offset(2.0, 4.0),
            p2: const Offset(202.0, 4.0),
            strokeWidth: 4.0,
          )
          ..line()
          ..line()
          ..circle(x: 2.0, y: 4.0, radius: 4.0)
          ..restore(),
      );

      // Drag near the top edge (y = 2, 22px above bar center).
      final topDrag = await tester.startGesture(const Offset(52.0, 2.0));
      await tester.pump();
      expect(startDetails?.progress, const Duration(seconds: 25));
      await topDrag.moveTo(const Offset(102.0, 2.0));
      await tester.pump();
      expect(lastUpdateDetails?.progress, const Duration(seconds: 50));
      await topDrag.up();
      await tester.pump();
      expect(dragEndCount, 1);
      expect(seekDuration, const Duration(seconds: 50));

      // Drag near the bottom edge (y = 46, 22px below bar center).
      final bottomDrag = await tester.startGesture(const Offset(152.0, 46.0));
      await tester.pump();
      expect(startDetails?.progress, const Duration(seconds: 75));
      await bottomDrag.moveTo(const Offset(202.0, 46.0));
      await tester.pump();
      expect(lastUpdateDetails?.progress, const Duration(seconds: 100));
      await bottomDrag.up();
      await tester.pump();
      expect(dragEndCount, 2);
      expect(seekDuration, const Duration(seconds: 100));
    });

    testWidgets(
        'TimeLabelLocation.sides, left, and right expand height and center bar/labels',
        (WidgetTester tester) async {
      for (final location in const [
        TimeLabelLocation.sides,
        TimeLabelLocation.left,
        TimeLabelLocation.right,
      ]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: ProgressBar(
                  progress: const Duration(seconds: 20),
                  total: const Duration(seconds: 100),
                  barHeight: 4.0,
                  thumbRadius: 4.0,
                  minInteractiveHeight: 48.0,
                  timeLabelLocation: location,
                  leftTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('left'), width: 30, height: 12),
                  rightTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('right'), width: 30, height: 12),
                ),
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(ProgressBar)).height,
          48.0,
          reason: 'location=$location',
        );
        if (location == TimeLabelLocation.sides ||
            location == TimeLabelLocation.left) {
          // 12px tall label vertically centered in 48px -> top = 18.
          expect(
            tester.getTopLeft(find.byKey(const Key('left'))).dy,
            18.0,
            reason: 'location=$location',
          );
        }
        if (location == TimeLabelLocation.sides ||
            location == TimeLabelLocation.right) {
          expect(
            tester.getTopLeft(find.byKey(const Key('right'))).dy,
            18.0,
            reason: 'location=$location',
          );
        }
      }

      // Tall custom side label taller than minInteractiveHeight dominates height.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: ProgressBar(
                progress: const Duration(seconds: 20),
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.sides,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 60),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 20),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ProgressBar)).height, 60.0);
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 0.0);
      expect(tester.getTopLeft(find.byKey(const Key('right'))).dy, 20.0);
    });

    testWidgets(
        'TimeLabelLocation.below preserves label gap across short, matching, and tall labels',
        (WidgetTester tester) async {
      // Case 1: labelExtent == halfOverhang (16 + 4 == 20) -> desiredHeight = 48.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.below,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 16),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 16),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      // Visual bar spans y=20..28 (center 24); gap 28..32 (4px); labels 32..48.
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 32.0);
      expect(tester.getTopLeft(find.byKey(const Key('right'))).dy, 32.0);

      // Case 2: short labels (labelExtent = 10 < halfOverhang = 20) -> desiredHeight = 48.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 2.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.below,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 8),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 8),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      // Bar y=20..28 (center 24); gap 28..30 (2px); labels 30..38; extra bottom 38..48.
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 30.0);

      // Case 3: tall labels (labelExtent = 34 > halfOverhang = 20) -> desiredHeight = 62.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.below,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 30),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 30),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 62.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 32.0);
    });

    testWidgets(
        'TimeLabelLocation.above preserves label gap across short, matching, and tall labels',
        (WidgetTester tester) async {
      // Case 1: labelExtent == halfOverhang (16 + 4 == 20) -> desiredHeight = 48.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 16),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 16),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      // Labels 0..16; gap 16..20 (4px); bar 20..28 (center 24); bottom pad 28..48.
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 0.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );

      // Case 2: short labels (labelExtent = 10 < halfOverhang = 20) -> desiredHeight = 48.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 2.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 8),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 8),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      // Top pad 0..10; labels 10..18; gap 18..20 (2px); bar 20..28 (center 24).
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 10.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );

      // Case 3: tall labels (labelExtent = 34 > halfOverhang = 20) -> desiredHeight = 62.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 30),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 30),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(ProgressBar)).height, 62.0);
      // Labels 0..30; gap 30..34; bar 34..42 (center 38); bottom pad 42..62.
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 0.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 34.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
    });

    testWidgets(
        'TimeLabelLocation.below and above handle tight, super-tight, and oversized constraints cleanly',
        (WidgetTester tester) async {
      // Tight constraint (38px) with short labels (10px, padding 0), bar (8px), minInteractiveHeight (48px):
      // Both below and above center the bar symmetrically at y=19 (bar 15..23).
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              height: 38,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.below,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 10),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 10),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 15.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 23.0);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              height: 38,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 10),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 10),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 15.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 5.0);

      // Super-tight constraint (10px < neededCoreHeight 18px) -> no negative offsets.
      for (final location in const [
        TimeLabelLocation.below,
        TimeLabelLocation.above,
      ]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 204,
                height: 10,
                child: ProgressBar(
                  progress: Duration.zero,
                  total: const Duration(seconds: 100),
                  barHeight: 4.0,
                  thumbRadius: 4.0,
                  minInteractiveHeight: 48.0,
                  timeLabelLocation: location,
                  leftTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('left'), width: 30, height: 10),
                  rightTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('right'), width: 30, height: 10),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getTopLeft(find.byKey(const Key('left'))).dy,
          greaterThanOrEqualTo(0.0),
          reason: 'super-tight location=$location',
        );
      }

      // Oversized constraint (100px) with default minInteractiveHeight: null (0.0)
      // remains top-aligned for both above and below (no breaking layout shift).
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              height: 100,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 10.0,
                timeLabelPadding: 4.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 16),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 16),
              ),
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 0.0);
      // Bar spans 20..40 (barOrigin.dy = 20, local center = 10 -> global center 30).
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 10.0), p2: const Offset(202.0, 10.0)),
      );

      // Oversized constraint (100px) with minInteractiveHeight: 48 top-aligns
      // consistently for both above and below.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              height: 100,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 10),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 10),
              ),
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 10.0);
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              height: 100,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.below,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 10),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 10),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byType(ProgressBar),
        paints
          ..translate(x: 0.0, y: 20.0)
          ..line(p1: const Offset(2.0, 4.0), p2: const Offset(202.0, 4.0)),
      );
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 28.0);
    });

    testWidgets(
        'handles unequal left/right label heights and negative timeLabelPadding',
        (WidgetTester tester) async {
      // Unequal label heights (12px vs 24px) for TimeLabelLocation.above.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelPadding: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.above,
                leftTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('left'), width: 30, height: 12),
                rightTimeLabelBuilder: (_, __) =>
                    const SizedBox(key: Key('right'), width: 30, height: 24),
              ),
            ),
          ),
        ),
      );
      // labelsHeight = 24, labelExtent = 28 (> halfOverhang = 20), desiredHeight = 28 + 8 + 20 = 56.
      expect(tester.getSize(find.byType(ProgressBar)).height, 56.0);
      expect(tester.getTopLeft(find.byKey(const Key('right'))).dy, 0.0);
      // Shorter 12px left label vertically centered within 24px label band -> dy = 6.0.
      expect(tester.getTopLeft(find.byKey(const Key('left'))).dy, 6.0);

      // Moderate negative timeLabelPadding (-4) and extreme negative (-30 < -labelsHeight).
      for (final location in const [
        TimeLabelLocation.below,
        TimeLabelLocation.above,
      ]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 204,
                child: ProgressBar(
                  progress: Duration.zero,
                  total: const Duration(seconds: 100),
                  barHeight: 4.0,
                  thumbRadius: 4.0,
                  timeLabelPadding: -30.0,
                  minInteractiveHeight: 48.0,
                  timeLabelLocation: location,
                  leftTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('left'), width: 30, height: 12),
                  rightTimeLabelBuilder: (_, __) =>
                      const SizedBox(key: Key('right'), width: 30, height: 12),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(ProgressBar)).height,
          48.0,
          reason: 'extreme negative padding location=$location',
        );
      }
    });

    testWidgets(
        'non-interactive bar preserves minInteractiveHeight across interactivity toggles',
        (WidgetTester tester) async {
      final interactiveNotifier = ValueNotifier<bool>(false);
      addTearDown(interactiveNotifier.dispose);
      Duration? sought;

      await tester.pumpWidget(
        ValueListenableBuilder<bool>(
          valueListenable: interactiveNotifier,
          builder: (context, isInteractive, _) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 204,
              child: ProgressBar(
                progress: Duration.zero,
                total: const Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 48.0,
                timeLabelLocation: TimeLabelLocation.none,
                onSeek: isInteractive ? (d) => sought = d : null,
              ),
            ),
          ),
        ),
      );

      // Read-only bar preserves 48px layout height and ignores gestures.
      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      await tester.tapAt(const Offset(102.0, 4.0));
      await tester.pump();
      expect(sought, isNull);

      // Enabling interactivity causes zero layout height change and accepts taps.
      interactiveNotifier.value = true;
      await tester.pump();
      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);
      await tester.tapAt(const Offset(102.0, 4.0));
      await tester.pump();
      expect(sought, const Duration(seconds: 50));
    });

    testWidgets(
        'intrinsics and computeDryLayout match laid-out height with minInteractiveHeight',
        (WidgetTester tester) async {
      for (final location in TimeLabelLocation.values) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 240,
                child: ProgressBar(
                  progress: const Duration(seconds: 20),
                  total: const Duration(seconds: 100),
                  barHeight: 4.0,
                  thumbRadius: 4.0,
                  timeLabelPadding: 4.0,
                  minInteractiveHeight: 48.0,
                  timeLabelLocation: location,
                  leftTimeLabelBuilder: (_, __) =>
                      const SizedBox(width: 30, height: 16),
                  rightTimeLabelBuilder: (_, __) =>
                      const SizedBox(width: 30, height: 16),
                ),
              ),
            ),
          ),
        );

        final renderBox = tester.renderObject<RenderBox>(
          find.byType(ProgressBar),
        );
        final actualHeight = renderBox.size.height;
        expect(
          renderBox.getMinIntrinsicHeight(240.0),
          actualHeight,
          reason: 'minIntrinsic location=$location',
        );
        expect(
          renderBox.getMaxIntrinsicHeight(240.0),
          actualHeight,
          reason: 'maxIntrinsic location=$location',
        );
        expect(
          renderBox.getDryLayout(const BoxConstraints(maxWidth: 240.0)).height,
          actualHeight,
          reason: 'dryLayout location=$location',
        );
      }
    });

    testWidgets(
        'does not shift valueIndicatorBuilder relative to visible thumb or alter custom thumb clamping',
        (WidgetTester tester) async {
      Future<Offset> measureIndicatorDelta({
        required double? minInteractiveHeight,
      }) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 200,
                      child: ProgressBar(
                        progress: Duration.zero,
                        total: const Duration(seconds: 100),
                        barHeight: 4.0,
                        thumbCanPaintOutsideBar: false,
                        minInteractiveHeight: minInteractiveHeight,
                        timeLabelLocation: TimeLabelLocation.none,
                        thumb: const SizedBox(
                          key: Key('custom_thumb'),
                          width: 16,
                          height: 10,
                        ),
                        valueIndicatorShowMode: ValueIndicatorShowMode.always,
                        valueIndicatorOffset: const Offset(0, -8),
                        valueIndicatorBuilder: (_, __) => const SizedBox(
                          key: Key('indicator'),
                          width: 40,
                          height: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final thumbRect = tester.getRect(find.byKey(const Key('custom_thumb')));
        final indicatorRect =
            tester.getRect(find.byKey(const Key('indicator')));
        // Custom thumb horizontal clamping stays at x = 0..16 regardless of minInteractiveHeight.
        expect(thumbRect.left, 0.0);
        expect(thumbRect.size, const Size(16.0, 10.0));
        return indicatorRect.bottomCenter - thumbRect.topCenter;
      }

      final baselineDelta =
          await measureIndicatorDelta(minInteractiveHeight: null);
      final expandedDelta =
          await measureIndicatorDelta(minInteractiveHeight: 48.0);
      expect(baselineDelta, const Offset(0.0, -8.0));
      expect(expandedDelta, baselineDelta);
    });

    testWidgets(
        'ProgressBarThemeData.minInteractiveHeight propagates, overrides with 0.0, and updates dynamically',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(minInteractiveHeight: 48.0),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                timeLabelLocation: TimeLabelLocation.none,
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ProgressBar)).height, 48.0);

      // Explicit widget minInteractiveHeight: 0.0 overrides themed 48.0.
      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(minInteractiveHeight: 48.0),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 0.0,
                timeLabelLocation: TimeLabelLocation.none,
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ProgressBar)).height, 8.0);

      // Dynamic update triggers relayout cleanly.
      await tester.pumpWidget(
        const ProgressBarTheme(
          data: ProgressBarThemeData(minInteractiveHeight: 48.0),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: ProgressBar(
                progress: Duration.zero,
                total: Duration(seconds: 100),
                barHeight: 4.0,
                thumbRadius: 4.0,
                minInteractiveHeight: 56.0,
                timeLabelLocation: TimeLabelLocation.none,
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ProgressBar)).height, 56.0);
    });

    test(
        'ProgressBar and ProgressBarThemeData assert non-negative finite minInteractiveHeight',
        () {
      for (final invalid in const [-1.0, double.infinity, double.nan]) {
        expect(
          () => ProgressBar(
            progress: Duration.zero,
            total: const Duration(minutes: 1),
            minInteractiveHeight: invalid,
          ),
          throwsAssertionError,
          reason: 'ProgressBar minInteractiveHeight=$invalid',
        );
        expect(
          () => ProgressBarThemeData(minInteractiveHeight: invalid),
          throwsAssertionError,
          reason: 'ProgressBarThemeData minInteractiveHeight=$invalid',
        );
      }

      expect(
        const ProgressBar(
          progress: Duration.zero,
          total: Duration(minutes: 1),
          minInteractiveHeight: 0.0,
        ).minInteractiveHeight,
        0.0,
      );
      expect(
        const ProgressBarThemeData(
          minInteractiveHeight: 0.0,
        ).minInteractiveHeight,
        0.0,
      );
    });
  });
}
