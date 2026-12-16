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
      ProgressBar(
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
        timeLabelType: TimeLabelType.remainingTime,
        timeLabelTextStyle: const TextStyle(color: Color(0x00000000)),
        timeLabelPadding: 0.0,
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
    expect(progressBar.timeLabelLocation, TimeLabelLocation.sides);
    expect(progressBar.timeLabelType, TimeLabelType.remainingTime);
    expect(progressBar.timeLabelTextStyle,
        const TextStyle(color: Color(0x00000000)));
    expect(progressBar.timeLabelPadding, 0.0);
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
                onDragStartDuration = details.timeStamp;
              },
              onDragUpdate: (details) {
                onDragUpdateDurations.add(details.timeStamp);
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
        const ProgressBarTheme(
          data: ProgressBarThemeData(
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
            timeLabelType: TimeLabelType.remainingTime,
            timeLabelTextStyle: TextStyle(fontSize: 20.0),
            timeLabelPadding: 6.0,
          ),
          child: Center(
            child: ProgressBar(
              progress: Duration(minutes: 1),
              buffered: Duration(minutes: 2),
              total: Duration(minutes: 5),
            ),
          ),
        ),
      );

      // Height: 2 * thumbRadius (40) + textHeight (20) + timeLabelPadding (6) = 66.
      final barSize = tester.getSize(find.byType(ProgressBar));
      expect(barSize.height, 66.0);

      // Verify paint properties while dragging so thumb glow is also painted.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ProgressBar)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byType(ProgressBar),
        paints
          ..paragraph()
          ..paragraph()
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
        const DefaultSelectionStyle(
          cursorColor: cursorColor,
          child: Center(
            child: ProgressBar(
              progress: Duration(minutes: 1),
              buffered: Duration(minutes: 2),
              total: Duration(minutes: 5),
              timeLabelLocation: TimeLabelLocation.none,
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
        const Center(
          child: ProgressBar(
            progress: Duration(minutes: 1),
            total: Duration(minutes: 5),
            timeLabelLocation: TimeLabelLocation.none,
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
        const Center(
          child: ProgressBar(
            progress: Duration(minutes: 1),
            buffered: Duration(minutes: 2),
            total: Duration(minutes: 5),
            progressBarColor: progressColor,
            thumbColor: thumbColor,
            timeLabelLocation: TimeLabelLocation.none,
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
        timeLabelType: TimeLabelType.remainingTime,
        timeLabelTextStyle: TextStyle(fontSize: 14.0),
        timeLabelPadding: 8.0,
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
        timeLabelType: TimeLabelType.remainingTime,
        timeLabelTextStyle: TextStyle(fontSize: 14.0),
        timeLabelPadding: 8.0,
      );
      expect(data, same);
      expect(data.hashCode, same.hashCode);

      final updated = data.copyWith(barHeight: 8.0, thumbRadius: 14.0);
      expect(updated.barHeight, 8.0);
      expect(updated.thumbRadius, 14.0);
      expect(updated.progressBarColor, const Color(0xFFFF0000));
      expect(updated.barCapShape, BarCapShape.square);
      expect(updated == data, isFalse);
    });

    test('merge handles null, overrides, TextStyle merge, and inherit: false',
        () {
      const base = ProgressBarThemeData(
        barHeight: 5.0,
        progressBarColor: Color(0xFF111111),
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
      expect(merged.timeLabelTextStyle?.fontFamily, 'Roboto');
      expect(merged.timeLabelTextStyle?.fontSize, 18.0);
      expect(merged.timeLabelTextStyle?.color, const Color(0xFFAAAAAA));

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
        timeLabelType: TimeLabelType.totalTime,
        timeLabelTextStyle: TextStyle(fontSize: 10.0),
        timeLabelPadding: 0.0,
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
        timeLabelType: TimeLabelType.remainingTime,
        timeLabelTextStyle: TextStyle(fontSize: 20.0),
        timeLabelPadding: 10.0,
      );

      expect(ProgressBarThemeData.lerp(null, null, 0.5), isNull);
      expect(ProgressBarThemeData.lerp(a, a, 0.5), same(a));

      final atZero = ProgressBarThemeData.lerp(a, b, 0.0)!;
      expect(atZero.barHeight, 4.0);
      expect(atZero.barCapShape, BarCapShape.round);
      expect(atZero.thumbCanPaintOutsideBar, isTrue);

      final atQuarter = ProgressBarThemeData.lerp(a, b, 0.25)!;
      expect(atQuarter.barHeight, 6.0);
      expect(atQuarter.thumbRadius, 12.5);
      expect(atQuarter.thumbGlowRadius, 25.0);
      expect(atQuarter.timeLabelPadding, 2.5);
      expect(atQuarter.timeLabelTextStyle?.fontSize, 12.5);
      expect(atQuarter.barCapShape, BarCapShape.round);
      expect(atQuarter.timeLabelLocation, TimeLabelLocation.above);

      final atHalf = ProgressBarThemeData.lerp(a, b, 0.5)!;
      expect(atHalf.barHeight, 8.0);
      expect(atHalf.barCapShape, BarCapShape.square);
      expect(atHalf.thumbCanPaintOutsideBar, isFalse);
      expect(atHalf.timeLabelLocation, TimeLabelLocation.sides);
      expect(atHalf.timeLabelType, TimeLabelType.remainingTime);

      final atOne = ProgressBarThemeData.lerp(a, b, 1.0)!;
      expect(atOne.barHeight, 12.0);
      expect(atOne.progressBarColor, const Color(0xFFFFFFFF));

      final fromNull = ProgressBarThemeData.lerp(null, b, 0.5)!;
      expect(fromNull.barHeight, 6.0);
      expect(fromNull.barCapShape, BarCapShape.square);

      final toNull = ProgressBarThemeData.lerp(a, null, 0.25)!;
      expect(toNull.barHeight, 3.0);
      expect(toNull.barCapShape, BarCapShape.round);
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
      expect(emptyNames, isNot(contains('barHeight')));
      expect(emptyNames, isNot(contains('barCapShape')));
      expect(emptyNames, isNot(contains('timeLabelLocation')));
      expect(emptyNames, isNot(contains('timeLabelType')));
      expect(emptyNames, isNot(contains('thumbCanPaintOutsideBar')));

      const styledBar = ProgressBar(
        progress: Duration.zero,
        total: Duration(minutes: 5),
        barHeight: 6.0,
        barCapShape: BarCapShape.square,
        timeLabelLocation: TimeLabelLocation.sides,
        timeLabelType: TimeLabelType.remainingTime,
        thumbCanPaintOutsideBar: false,
      );
      final styledBuilder = DiagnosticPropertiesBuilder();
      styledBar.debugFillProperties(styledBuilder);
      final styledDescription = styledBuilder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.toString())
          .join('\n');
      expect(styledDescription, contains('barCapShape: square'));
      expect(styledDescription, contains('timeLabelLocation: sides'));
      expect(styledDescription, contains('timeLabelType: remainingTime'));
      expect(styledDescription, contains('thumbCanPaintOutsideBar: false'));

      const theme = ProgressBarTheme(
        data: ProgressBarThemeData(
          barHeight: 7.0,
          barCapShape: BarCapShape.round,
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
    testWidgets('animates glow radius and opacity when opening and closing on drag',
        (WidgetTester tester) async {
      const thumbColor = Color(0xFF0000FF);
      const glowColor = Color(0x800000FF);
      await tester.pumpWidget(
        const Center(
          child: ProgressBar(
            progress: Duration(minutes: 1),
            total: Duration(minutes: 5),
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 40.0,
            timeLabelLocation: TimeLabelLocation.none,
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
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: ProgressBar(
              progress: Duration(minutes: 1),
              total: Duration(minutes: 5),
              thumbColor: thumbColor,
              thumbGlowColor: glowColor,
              thumbGlowRadius: 30.0,
              timeLabelLocation: TimeLabelLocation.none,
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

    testWidgets('focus opens glow at full opacity and supports arrow key seeking',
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
        const Center(
          child: ProgressBar(
            progress: Duration(minutes: 1),
            total: Duration(minutes: 5),
            thumbColor: thumbColor,
            thumbGlowColor: glowColor,
            thumbGlowRadius: 30.0,
            timeLabelLocation: TimeLabelLocation.none,
            autofocus: true,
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
        const Center(
          child: ProgressBar(
            progress: Duration(minutes: 1),
            total: Duration(minutes: 5),
            timeLabelLocation: TimeLabelLocation.none,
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
}
