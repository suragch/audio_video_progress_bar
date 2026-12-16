import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:audio_video_progress_bar_example/audio_player_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';

/// The basic usage for setting the progress bar state is like this:
///
/// ```
/// return ProgressBar(
///   progress: currentProgress,
///   buffered: currentBuffered,
///   total: totalDuration,
/// );
/// ```
///
/// This example contains some extra code to ensure that the ProgressBar works
/// under various situations. Do a search for "ProgressBar" to find it below.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeVariation>(
      valueListenable: themeNotifier,
      builder: (context, value, child) {
        return MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: value.color,
              brightness: value.brightness,
            ),
          ),
          home: const HomeWidget(),
        );
      },
    );
  }
}

class HomeWidget extends StatefulWidget {
  const HomeWidget({super.key});

  @override
  State<HomeWidget> createState() => _HomeWidgetState();
}

class _HomeWidgetState extends State<HomeWidget> {
  late AudioPlayerManager manager;

  @override
  void initState() {
    super.initState();
    manager = AudioPlayerManager();
    manager.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        manager.load();
      }
    });
  }

  @override
  void dispose() {
    manager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FullExample(audioPlayerManager: manager);
  }
}

var themeNotifier = ValueNotifier<ThemeVariation>(
  const ThemeVariation(Colors.blue, Brightness.light),
);

class ThemeVariation {
  const ThemeVariation(this.color, this.brightness);
  final Color color;
  final Brightness brightness;
}

class FullExample extends StatefulWidget {
  const FullExample({super.key, required this.audioPlayerManager});

  final AudioPlayerManager audioPlayerManager;

  @override
  State<FullExample> createState() => _FullExampleState();
}

class _FullExampleState extends State<FullExample> {
  var _isShowingWidgetOutline = false;
  var _useProgressBarTheme = false;
  TimeLabelLocation? _labelLocation;
  TimeLabelType? _labelType;
  TextStyle? _labelStyle;
  double? _thumbRadius;
  double? _labelPadding;
  double? _barHeight;
  BarCapShape? _barCapShape;
  Color? _baseBarColor;
  Color? _progressBarColor;
  Color? _bufferedBarColor;
  Color? _thumbColor;
  Color? _thumbGlowColor;
  bool? _thumbCanPaintOutsideBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    _themeButtons(),
                    _progressBarThemeButtons(),
                    _widgetSizeButtons(),
                    const SizedBox(height: 20),
                    const Text(
                      '------- Labels -------',
                      style: TextStyle(fontSize: 20),
                    ),
                    _labelLocationButtons(),
                    _labelTypeButtons(),
                    _labelSizeButtons(),
                    _paddingSizeButtons(),
                    const SizedBox(height: 20),
                    const Text(
                      '------- Bar -------',
                      style: TextStyle(fontSize: 20),
                    ),
                    _barColorButtons(),
                    _barCapShapeButtons(),
                    _barHeightButtons(),
                    _thumbSizeButtons(),
                    _thumbOutsideBarButtons(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: _widgetBorder(),
                child: ProgressBarTheme(
                  data: _useProgressBarTheme
                      ? const ProgressBarThemeData(
                          progressBarColor: Colors.teal,
                          barHeight: 12.0,
                          timeLabelLocation: TimeLabelLocation.sides,
                        )
                      : const ProgressBarThemeData(),
                  child: _progressBar(),
                ),
              ),
              const SizedBox(height: 20),
              _playButton(),
            ],
          ),
        ),
      ),
    );
  }

  Wrap _themeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('blue light'),
          onPressed: () {
            themeNotifier.value = const ThemeVariation(
              Colors.blue,
              Brightness.light,
            );
          },
        ),
        OutlinedButton(
          child: const Text('blue dark'),
          onPressed: () {
            themeNotifier.value = const ThemeVariation(
              Colors.blue,
              Brightness.dark,
            );
          },
        ),
        OutlinedButton(
          child: const Text('purple light'),
          onPressed: () {
            themeNotifier.value = const ThemeVariation(
              Colors.deepPurple,
              Brightness.light,
            );
          },
        ),
        OutlinedButton(
          child: const Text('orange dark'),
          onPressed: () {
            themeNotifier.value = const ThemeVariation(
              Colors.orange,
              Brightness.dark,
            );
          },
        ),
      ],
    );
  }

  Wrap _progressBarThemeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          onPressed: () {
            setState(() => _useProgressBarTheme = false);
          },
          child: const Text('app theme'),
        ),
        OutlinedButton(
          onPressed: () {
            setState(() => _useProgressBarTheme = true);
          },
          child: const Text('ProgressBarTheme'),
        ),
        OutlinedButton(
          onPressed: _resetWidgetOverrides,
          child: const Text('reset widget overrides'),
        ),
      ],
    );
  }

  void _resetWidgetOverrides() {
    setState(() {
      _labelLocation = null;
      _labelType = null;
      _labelStyle = null;
      _thumbRadius = null;
      _labelPadding = null;
      _barHeight = null;
      _barCapShape = null;
      _baseBarColor = null;
      _progressBarColor = null;
      _bufferedBarColor = null;
      _thumbColor = null;
      _thumbGlowColor = null;
      _thumbCanPaintOutsideBar = null;
    });
  }

  Wrap _widgetSizeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('hide widget size'),
          onPressed: () {
            setState(() => _isShowingWidgetOutline = false);
          },
        ),
        OutlinedButton(
          child: const Text('show'),
          onPressed: () {
            setState(() => _isShowingWidgetOutline = true);
          },
        ),
      ],
    );
  }

  BoxDecoration _widgetBorder() {
    return BoxDecoration(
      border: _isShowingWidgetOutline
          ? Border.all(color: Colors.red)
          : Border.all(color: Colors.transparent),
    );
  }

  Wrap _labelLocationButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('below'),
          onPressed: () {
            setState(() => _labelLocation = TimeLabelLocation.below);
          },
        ),
        OutlinedButton(
          child: const Text('above'),
          onPressed: () {
            setState(() => _labelLocation = TimeLabelLocation.above);
          },
        ),
        OutlinedButton(
          child: const Text('sides'),
          onPressed: () {
            setState(() => _labelLocation = TimeLabelLocation.sides);
          },
        ),
        OutlinedButton(
          child: const Text('none'),
          onPressed: () {
            setState(() => _labelLocation = TimeLabelLocation.none);
          },
        ),
      ],
    );
  }

  Wrap _labelTypeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('total time'),
          onPressed: () {
            setState(() => _labelType = TimeLabelType.totalTime);
          },
        ),
        OutlinedButton(
          child: const Text('remaining time'),
          onPressed: () {
            setState(() => _labelType = TimeLabelType.remainingTime);
          },
        ),
      ],
    );
  }

  Wrap _labelSizeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('standard font size'),
          onPressed: () {
            setState(() => _labelStyle = null);
          },
        ),
        OutlinedButton(
          child: const Text('large'),
          onPressed: () {
            setState(() => _labelStyle = const TextStyle(fontSize: 40));
          },
        ),
        OutlinedButton(
          child: const Text('small'),
          onPressed: () {
            setState(() => _labelStyle = const TextStyle(fontSize: 8));
          },
        ),
      ],
    );
  }

  Wrap _thumbSizeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('standard thumb radius'),
          onPressed: () {
            setState(() => _thumbRadius = null);
          },
        ),
        OutlinedButton(
          child: const Text('large'),
          onPressed: () {
            setState(() => _thumbRadius = 20);
          },
        ),
        OutlinedButton(
          child: const Text('small'),
          onPressed: () {
            setState(() => _thumbRadius = 5);
          },
        ),
      ],
    );
  }

  Wrap _paddingSizeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('standard padding'),
          onPressed: () {
            setState(() => _labelPadding = null);
          },
        ),
        OutlinedButton(
          child: const Text('10 padding'),
          onPressed: () {
            setState(() => _labelPadding = 10);
          },
        ),
        OutlinedButton(
          child: const Text('-5 padding'),
          onPressed: () {
            setState(() => _labelPadding = -5);
          },
        ),
      ],
    );
  }

  Wrap _barHeightButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('standard bar height'),
          onPressed: () {
            setState(() => _barHeight = null);
          },
        ),
        OutlinedButton(
          child: const Text('thin'),
          onPressed: () {
            setState(() => _barHeight = 1.0);
          },
        ),
        OutlinedButton(
          child: const Text('thick'),
          onPressed: () {
            setState(() => _barHeight = 20.0);
          },
        ),
      ],
    );
  }

  Wrap _barCapShapeButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('round caps'),
          onPressed: () {
            setState(() => _barCapShape = BarCapShape.round);
          },
        ),
        OutlinedButton(
          child: const Text('square'),
          onPressed: () {
            setState(() => _barCapShape = BarCapShape.square);
          },
        ),
      ],
    );
  }

  Wrap _barColorButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('theme colors'),
          onPressed: () {
            setState(() {
              _baseBarColor = null;
              _progressBarColor = null;
              _bufferedBarColor = null;
              _thumbColor = null;
              _thumbGlowColor = null;
            });
          },
        ),
        OutlinedButton(
          child: const Text('custom'),
          onPressed: () {
            setState(() {
              _baseBarColor = Colors.grey.withValues(alpha: 0.2);
              _progressBarColor = Colors.green;
              _bufferedBarColor = Colors.grey.withValues(alpha: 0.2);
              _thumbColor = Colors.purple;
              _thumbGlowColor = Colors.green.withValues(alpha: 0.3);
            });
          },
        ),
      ],
    );
  }

  Wrap _thumbOutsideBarButtons() {
    return Wrap(
      children: [
        OutlinedButton(
          child: const Text('thumb can paint outside bar'),
          onPressed: () {
            setState(() => _thumbCanPaintOutsideBar = true);
          },
        ),
        OutlinedButton(
          child: const Text('false'),
          onPressed: () {
            setState(() => _thumbCanPaintOutsideBar = false);
          },
        ),
      ],
    );
  }

  StreamBuilder<DurationState> _progressBar() {
    return StreamBuilder<DurationState>(
      stream: widget.audioPlayerManager.durationState,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;
        return ProgressBar(
          progress: progress,
          buffered: buffered,
          total: total,
          onSeek: widget.audioPlayerManager.player.seek,
          onDragUpdate: (details) {
            debugPrint('${details.timeStamp}, ${details.localPosition}');
          },
          barHeight: _barHeight,
          baseBarColor: _baseBarColor,
          progressBarColor: _progressBarColor,
          bufferedBarColor: _bufferedBarColor,
          thumbColor: _thumbColor,
          thumbGlowColor: _thumbGlowColor,
          barCapShape: _barCapShape,
          thumbRadius: _thumbRadius,
          thumbCanPaintOutsideBar: _thumbCanPaintOutsideBar,
          timeLabelLocation: _labelLocation,
          timeLabelType: _labelType,
          timeLabelTextStyle: _labelStyle,
          timeLabelPadding: _labelPadding,
        );
      },
    );
  }

  StreamBuilder<PlayerState> _playButton() {
    return StreamBuilder<PlayerState>(
      stream: widget.audioPlayerManager.player.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;
        final playing = playerState?.playing;
        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return Container(
            margin: const EdgeInsets.all(8.0),
            width: 32.0,
            height: 32.0,
            child: const CircularProgressIndicator(),
          );
        } else if (playing != true) {
          return IconButton(
            icon: const Icon(Icons.play_arrow),
            iconSize: 32.0,
            onPressed: widget.audioPlayerManager.player.play,
          );
        } else if (processingState != ProcessingState.completed) {
          return IconButton(
            icon: const Icon(Icons.pause),
            iconSize: 32.0,
            onPressed: widget.audioPlayerManager.player.pause,
          );
        } else {
          return IconButton(
            icon: const Icon(Icons.replay),
            iconSize: 32.0,
            onPressed: () =>
                widget.audioPlayerManager.player.seek(Duration.zero),
          );
        }
      },
    );
  }
}
