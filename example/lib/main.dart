import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:audio_video_progress_bar_example/audio_player_manager.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Color _seedColor = Colors.blue;
  Brightness _brightness = Brightness.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ProgressBar Playground',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: _brightness,
        ),
      ),
      home: PlaygroundPage(
        seedColor: _seedColor,
        brightness: _brightness,
        onSeedColorChanged: (color) => setState(() => _seedColor = color),
        onBrightnessChanged: (brightness) =>
            setState(() => _brightness = brightness),
      ),
    );
  }
}

enum _ShowcasePreset {
  defaults('Default'),
  music('Music'),
  podcast('Podcast'),
  video('Video');

  const _ShowcasePreset(this.label);
  final String label;
}

enum _LabelMode {
  defaultLabels('Default'),
  remainingTime('Remaining'),
  customFormat('Custom');

  const _LabelMode(this.label);
  final String label;
}

enum _ThumbPreset {
  defaultCircle('Default'),
  borderedCircle('Bordered'),
  verticalPlayhead('Playhead'),
  iconBadge('Icon');

  const _ThumbPreset(this.label);
  final String label;
}

enum _ValueIndicatorContent {
  off('Off'),
  timePill('Time Pill'),
  verseLabel('Verse Label');

  const _ValueIndicatorContent(this.label);
  final String label;
}

class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({
    super.key,
    required this.seedColor,
    required this.brightness,
    required this.onSeedColorChanged,
    required this.onBrightnessChanged,
  });

  final Color seedColor;
  final Brightness brightness;
  final ValueChanged<Color> onSeedColorChanged;
  final ValueChanged<Brightness> onBrightnessChanged;

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  late final AudioPlayerManager _manager;

  _ShowcasePreset? _activePreset = _ShowcasePreset.defaults;
  bool _isShowingWidgetOutline = false;
  bool _useProgressBarTheme = false;

  // Track & Thumb
  double? _barHeight;
  BarCapShape? _barCapShape;
  double? _thumbRadius;
  double? _thumbGlowRadius;
  bool? _thumbCanPaintOutsideBar;
  _ThumbPreset _thumbPreset = _ThumbPreset.defaultCircle;

  // Labels
  TimeLabelLocation? _labelLocation;
  _LabelMode _labelMode = _LabelMode.defaultLabels;
  double? _labelFontSize;
  double? _labelPadding;

  // Value Indicator
  _ValueIndicatorContent _indicatorContent = _ValueIndicatorContent.off;
  ValueIndicatorShowMode? _indicatorShowMode;
  double? _indicatorOffsetDx;
  double? _indicatorOffsetDy;

  // Colors
  bool _useCustomColors = false;
  Color _customProgressColor = Colors.teal;
  Color _customThumbColor = Colors.deepOrange;

  // Scrubbing telemetry (kept in a ValueNotifier so dragging never rebuilds
  // or relayouts the surrounding card).
  final ValueNotifier<Duration?> _scrubDurationNotifier =
      ValueNotifier<Duration?>(null);

  static const _seedPalette = <Color>[
    Colors.blue,
    Colors.deepPurple,
    Colors.teal,
    Colors.orange,
    Colors.pink,
    Colors.indigo,
  ];

  static const _accentPalette = <Color>[
    Colors.teal,
    Colors.deepOrange,
    Colors.indigo,
    Colors.pink,
    Colors.green,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    _manager = AudioPlayerManager();
    _manager.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _manager.load();
      }
    });
  }

  @override
  void dispose() {
    _scrubDurationNotifier.dispose();
    _manager.dispose();
    super.dispose();
  }

  void _applyPreset(_ShowcasePreset preset) {
    setState(() {
      _activePreset = preset;
      _useProgressBarTheme = false;
      _useCustomColors = false;
      _barHeight = null;
      _barCapShape = null;
      _thumbRadius = null;
      _thumbGlowRadius = null;
      _thumbCanPaintOutsideBar = null;
      _thumbPreset = _ThumbPreset.defaultCircle;
      _labelLocation = null;
      _labelMode = _LabelMode.defaultLabels;
      _labelFontSize = null;
      _labelPadding = null;
      _indicatorContent = _ValueIndicatorContent.off;
      _indicatorShowMode = null;
      _indicatorOffsetDx = null;
      _indicatorOffsetDy = null;

      switch (preset) {
        case _ShowcasePreset.defaults:
          break;
        case _ShowcasePreset.music:
          _labelLocation = TimeLabelLocation.below;
          _labelMode = _LabelMode.remainingTime;
          _barHeight = 4.0;
          _thumbRadius = 7.0;
          _thumbGlowRadius = 20.0;
          _indicatorContent = _ValueIndicatorContent.timePill;
          _indicatorShowMode = ValueIndicatorShowMode.onDrag;
        case _ShowcasePreset.podcast:
          _labelLocation = TimeLabelLocation.sides;
          _barHeight = 6.0;
          _thumbPreset = _ThumbPreset.iconBadge;
          _indicatorContent = _ValueIndicatorContent.verseLabel;
          _indicatorShowMode = ValueIndicatorShowMode.onActive;
        case _ShowcasePreset.video:
          _labelLocation = TimeLabelLocation.right;
          _labelMode = _LabelMode.customFormat;
          _barCapShape = BarCapShape.square;
          _barHeight = 6.0;
          _thumbPreset = _ThumbPreset.verticalPlayhead;
          _thumbCanPaintOutsideBar = false;
          _indicatorContent = _ValueIndicatorContent.timePill;
          _indicatorShowMode = ValueIndicatorShowMode.onDrag;
          _indicatorOffsetDy = -12.0;
      }
    });
  }

  void _mutate(VoidCallback update) {
    setState(() {
      _activePreset = null;
      update();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.brightness == Brightness.dark;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ProgressBar Playground'),
          actions: [
            IconButton(
              tooltip: _isShowingWidgetOutline
                  ? 'Hide widget bounds'
                  : 'Show widget bounds',
              isSelected: _isShowingWidgetOutline,
              icon: const Icon(Icons.crop_free),
              selectedIcon: Icon(
                Icons.crop_free,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () {
                setState(
                  () => _isShowingWidgetOutline = !_isShowingWidgetOutline,
                );
              },
            ),
            IconButton(
              tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                widget.onBrightnessChanged(
                  isDark ? Brightness.light : Brightness.dark,
                );
              },
            ),
            TextButton.icon(
              onPressed: () => _applyPreset(_ShowcasePreset.defaults),
              icon: const Icon(Icons.restart_alt, size: 18),
              label: const Text('Reset'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildPlayerPreviewCard(context),
                                const SizedBox(height: 16),
                                _buildTipsCard(context),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 6,
                      child: _buildControlsPane(context),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _buildPlayerPreviewCard(context),
                  ),
                  Expanded(
                    child: _buildControlsPane(context),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerPreviewCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.outlined(
      clipBehavior: Clip.none,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: StreamBuilder<DemoPlaybackState>(
          stream: _manager.playbackState,
          builder: (context, playbackSnapshot) {
            final playback = playbackSnapshot.data ??
                const DemoPlaybackState(
                  playing: false,
                  isLoading: true,
                  isCompleted: false,
                  isSimulated: false,
                );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.graphic_eq,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SoundHelix Song 2',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            playback.isSimulated
                                ? 'Simulated Demo Track'
                                : 'Network Audio Stream',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder<Duration?>(
                      valueListenable: _scrubDurationNotifier,
                      builder: (context, scrubDuration, _) {
                        final isDragging = scrubDuration != null;
                        final statusLabel = isDragging
                            ? 'Seek ${ProgressBar.formatDuration(scrubDuration)}'
                            : playback.isLoading
                                ? 'Loading...'
                                : playback.playing
                                    ? 'Playing'
                                    : playback.isCompleted
                                        ? 'Completed'
                                        : 'Paused';
                        return ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 84),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDragging
                                  ? colorScheme.primaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusLabel,
                              maxLines: 1,
                              softWrap: false,
                              style: textTheme.labelMedium?.copyWith(
                                color: isDragging
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                // Extra top room keeps floating value indicators clear of header.
                const SizedBox(height: 28),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _isShowingWidgetOutline
                          ? colorScheme.error
                          : Colors.transparent,
                    ),
                  ),
                  child: ProgressBarTheme(
                    data: _useProgressBarTheme
                        ? const ProgressBarThemeData(
                            progressBarColor: Colors.teal,
                            barHeight: 10.0,
                            timeLabelLocation: TimeLabelLocation.sides,
                          )
                        : const ProgressBarThemeData(),
                    child: _buildProgressBar(),
                  ),
                ),
                if (_isShowingWidgetOutline) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Red outline shows ProgressBar layout bounds',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _buildTransportControls(context, playback),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTransportControls(
    BuildContext context,
    DemoPlaybackState playback,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Rewind 10s',
          icon: const Icon(Icons.replay_10),
          onPressed: () => _manager.seekBy(const Duration(seconds: -10)),
        ),
        const SizedBox(width: 12),
        if (playback.isLoading)
          const SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          )
        else
          IconButton.filled(
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            tooltip: playback.playing
                ? 'Pause'
                : playback.isCompleted
                    ? 'Replay'
                    : 'Play',
            icon: Icon(
              playback.playing
                  ? Icons.pause
                  : playback.isCompleted
                      ? Icons.replay
                      : Icons.play_arrow,
            ),
            onPressed: () {
              if (playback.playing) {
                _manager.pause();
              } else if (playback.isCompleted) {
                _manager.seek(Duration.zero);
                _manager.play();
              } else {
                _manager.play();
              }
            },
          ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Forward 10s',
          icon: const Icon(Icons.forward_10),
          onPressed: () => _manager.seekBy(const Duration(seconds: 10)),
        ),
      ],
    );
  }

  Widget _buildTipsCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card.filled(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              Icons.tips_and_updates_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Drag the thumb, hover with a mouse, or focus the bar and press Arrow keys to seek by 5%.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsPane(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildPresetStrip(context),
        const TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: 'Track & Thumb'),
            Tab(text: 'Labels'),
            Tab(text: 'Indicator'),
            Tab(text: 'Theme'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _buildTrackAndThumbTab(context),
              _buildLabelsTab(context),
              _buildIndicatorTab(context),
              _buildThemeTab(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPresetStrip(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Center(
            child: Text(
              'Presets',
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          for (final preset in _ShowcasePreset.values) ...[
            ChoiceChip(
              label: Text(preset.label),
              selected: _activePreset == preset,
              onSelected: (_) => _applyPreset(preset),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackAndThumbTab(BuildContext context) {
    final isCustomThumb = _thumbPreset != _ThumbPreset.defaultCircle;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'Track Geometry',
          children: [
            _NullableSliderRow(
              label: 'Bar height',
              value: _barHeight,
              fallbackValue: 5.0,
              min: 1.0,
              max: 24.0,
              divisions: 23,
              unit: 'px',
              onChanged: (v) => _mutate(() => _barHeight = v),
              onReset: () => _mutate(() => _barHeight = null),
            ),
            const SizedBox(height: 12),
            _SettingRowLabel(
              label: 'Bar cap shape',
              trailing: _barCapShape == null ? 'Auto (Round)' : null,
            ),
            const SizedBox(height: 8),
            SegmentedButton<BarCapShape>(
              segments: const [
                ButtonSegment(
                  value: BarCapShape.round,
                  label: Text('Round'),
                  icon: Icon(Icons.rounded_corner, size: 18),
                ),
                ButtonSegment(
                  value: BarCapShape.square,
                  label: Text('Square'),
                  icon: Icon(Icons.crop_square, size: 18),
                ),
              ],
              selected: {_barCapShape ?? BarCapShape.round},
              onSelectionChanged: (selection) {
                _mutate(() => _barCapShape = selection.first);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Thumb',
          children: [
            const _SettingRowLabel(label: 'Thumb widget'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _ThumbPreset.values)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: _thumbPreset == preset,
                    onSelected: (_) => _mutate(() => _thumbPreset = preset),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _NullableSliderRow(
              label: 'Thumb radius',
              subtitle: isCustomThumb
                  ? 'Ignored while a custom thumb widget is active'
                  : null,
              enabled: !isCustomThumb,
              value: _thumbRadius,
              fallbackValue: 10.0,
              min: 4.0,
              max: 24.0,
              divisions: 20,
              unit: 'px',
              onChanged: (v) => _mutate(() => _thumbRadius = v),
              onReset: () => _mutate(() => _thumbRadius = null),
            ),
            const SizedBox(height: 12),
            _NullableSliderRow(
              label: 'Thumb glow radius',
              subtitle: isCustomThumb
                  ? 'Defaults to 0 for custom thumbs; drag to add a glow'
                  : 'Set to 0 to hide the hover/drag glow',
              value: _thumbGlowRadius,
              fallbackValue: isCustomThumb ? 0.0 : 30.0,
              min: 0.0,
              max: 44.0,
              divisions: 22,
              unit: 'px',
              onChanged: (v) => _mutate(() => _thumbGlowRadius = v),
              onReset: () => _mutate(() => _thumbGlowRadius = null),
            ),
            const Divider(height: 24),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Thumb can paint outside bar'),
              subtitle: const Text(
                'When off, thumb center is clamped inside bar bounds',
              ),
              value: _thumbCanPaintOutsideBar ?? true,
              onChanged: (value) {
                _mutate(() => _thumbCanPaintOutsideBar = value);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLabelsTab(BuildContext context) {
    final location = _labelLocation ??
        (_useProgressBarTheme
            ? TimeLabelLocation.sides
            : TimeLabelLocation.below);
    final labelsVisible = location != TimeLabelLocation.none;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'Label Location',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in TimeLabelLocation.values)
                  ChoiceChip(
                    label: Text(_formatLocationName(item)),
                    selected: _labelLocation == item ||
                        (_labelLocation == null && location == item),
                    onSelected: (_) => _mutate(() => _labelLocation = item),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Label Builders',
          children: [
            SegmentedButton<_LabelMode>(
              segments: [
                for (final mode in _LabelMode.values)
                  ButtonSegment(
                    value: mode,
                    label: Text(mode.label),
                  ),
              ],
              selected: {_labelMode},
              onSelectionChanged: labelsVisible
                  ? (selection) => _mutate(() => _labelMode = selection.first)
                  : null,
            ),
            const SizedBox(height: 10),
            Text(
              switch (_labelMode) {
                _LabelMode.defaultLabels =>
                  'Uses built-in string-deduplicated Text labels.',
                _LabelMode.remainingTime =>
                  'Uses rightTimeLabelBuilder + ProgressBar.formatDuration(details.remaining).',
                _LabelMode.customFormat =>
                  'Uses left/rightTimeLabelBuilder with two-tone zero-padded Text.rich.',
              },
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Typography & Spacing',
          children: [
            _NullableSliderRow(
              label: 'Font size',
              enabled: labelsVisible,
              value: _labelFontSize,
              fallbackValue: 14.0,
              min: 8.0,
              max: 32.0,
              divisions: 24,
              unit: 'sp',
              onChanged: (v) => _mutate(() => _labelFontSize = v),
              onReset: () => _mutate(() => _labelFontSize = null),
            ),
            const SizedBox(height: 12),
            _NullableSliderRow(
              label: 'Label padding',
              enabled: labelsVisible,
              value: _labelPadding,
              fallbackValue: 0.0,
              min: -8.0,
              max: 24.0,
              divisions: 32,
              unit: 'px',
              onChanged: (v) => _mutate(() => _labelPadding = v),
              onReset: () => _mutate(() => _labelPadding = null),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIndicatorTab(BuildContext context) {
    final indicatorEnabled = _indicatorContent != _ValueIndicatorContent.off;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'Floating Value Indicator',
          children: [
            const _SettingRowLabel(label: 'Indicator content'),
            const SizedBox(height: 8),
            SegmentedButton<_ValueIndicatorContent>(
              segments: [
                for (final content in _ValueIndicatorContent.values)
                  ButtonSegment(
                    value: content,
                    label: Text(content.label),
                  ),
              ],
              selected: {_indicatorContent},
              onSelectionChanged: (selection) {
                _mutate(() => _indicatorContent = selection.first);
              },
            ),
            const SizedBox(height: 16),
            _SettingRowLabel(
              label: 'Show mode',
              trailing: !indicatorEnabled
                  ? 'Select content above'
                  : _indicatorShowMode == null
                      ? 'Auto (On Drag)'
                      : null,
            ),
            const SizedBox(height: 8),
            SegmentedButton<ValueIndicatorShowMode>(
              segments: const [
                ButtonSegment(
                  value: ValueIndicatorShowMode.onDrag,
                  label: Text('On Drag'),
                ),
                ButtonSegment(
                  value: ValueIndicatorShowMode.onActive,
                  label: Text('On Active'),
                ),
                ButtonSegment(
                  value: ValueIndicatorShowMode.always,
                  label: Text('Always'),
                ),
              ],
              selected: {
                _indicatorShowMode ?? ValueIndicatorShowMode.onDrag,
              },
              onSelectionChanged: indicatorEnabled
                  ? (selection) {
                      _mutate(() => _indicatorShowMode = selection.first);
                    }
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              'On Active shows while dragging, hovering with a mouse, or focusing with keyboard.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Anchor Offset',
          children: [
            _NullableSliderRow(
              label: 'Vertical offset (dy)',
              enabled: indicatorEnabled,
              value: _indicatorOffsetDy,
              fallbackValue: -8.0,
              min: -32.0,
              max: 8.0,
              divisions: 40,
              unit: 'px',
              onChanged: (v) => _mutate(() => _indicatorOffsetDy = v),
              onReset: () => _mutate(() => _indicatorOffsetDy = null),
            ),
            const SizedBox(height: 12),
            _NullableSliderRow(
              label: 'Horizontal offset (dx)',
              enabled: indicatorEnabled,
              value: _indicatorOffsetDx,
              fallbackValue: 0.0,
              min: -24.0,
              max: 24.0,
              divisions: 48,
              unit: 'px',
              onChanged: (v) => _mutate(() => _indicatorOffsetDx = v),
              onReset: () => _mutate(() => _indicatorOffsetDx = null),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThemeTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'App Material Theme',
          children: [
            SegmentedButton<Brightness>(
              segments: const [
                ButtonSegment(
                  value: Brightness.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode, size: 18),
                ),
                ButtonSegment(
                  value: Brightness.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode, size: 18),
                ),
              ],
              selected: {widget.brightness},
              onSelectionChanged: (selection) {
                widget.onBrightnessChanged(selection.first);
              },
            ),
            const SizedBox(height: 16),
            const _SettingRowLabel(label: 'Seed color'),
            const SizedBox(height: 10),
            _ColorSwatchRow(
              colors: _seedPalette,
              selected: widget.seedColor,
              onSelected: widget.onSeedColorChanged,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'ProgressBarTheme & Custom Colors',
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Wrap with ProgressBarTheme'),
              subtitle: const Text(
                'Applies teal color, 10px bar height, and side labels via theme',
              ),
              value: _useProgressBarTheme,
              onChanged: (value) {
                _mutate(() => _useProgressBarTheme = value);
              },
            ),
            const Divider(height: 20),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Override bar & thumb colors'),
              subtitle: const Text(
                'Set explicit progress and thumb colors on ProgressBar',
              ),
              value: _useCustomColors,
              onChanged: (value) {
                _mutate(() => _useCustomColors = value);
              },
            ),
            if (_useCustomColors) ...[
              const SizedBox(height: 12),
              const _SettingRowLabel(label: 'Progress bar color'),
              const SizedBox(height: 8),
              _ColorSwatchRow(
                colors: _accentPalette,
                selected: _customProgressColor,
                onSelected: (c) => _mutate(() => _customProgressColor = c),
              ),
              const SizedBox(height: 14),
              const _SettingRowLabel(label: 'Thumb color'),
              const SizedBox(height: 8),
              _ColorSwatchRow(
                colors: _accentPalette,
                selected: _customThumbColor,
                onSelected: (c) => _mutate(() => _customThumbColor = c),
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _formatLocationName(TimeLabelLocation location) {
    return switch (location) {
      TimeLabelLocation.below => 'Below',
      TimeLabelLocation.above => 'Above',
      TimeLabelLocation.sides => 'Sides',
      TimeLabelLocation.left => 'Left',
      TimeLabelLocation.right => 'Right',
      TimeLabelLocation.none => 'None',
    };
  }

  Widget? _buildCustomThumb() {
    return switch (_thumbPreset) {
      _ThumbPreset.defaultCircle => null,
      _ThumbPreset.borderedCircle => const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(
              BorderSide(color: Colors.green, width: 3),
            ),
          ),
          child: SizedBox(width: 24, height: 24),
        ),
      _ThumbPreset.verticalPlayhead => SizedBox(
          width: 12,
          height: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Container(
                  width: 3,
                  color: Colors.blue,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      _ThumbPreset.iconBadge => const DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.deepPurple,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(
              Icons.music_note,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
    };
  }

  String _formatPaddedDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  TimeLabelBuilder? _buildLeftLabelBuilder() {
    if (_labelMode != _LabelMode.customFormat) return null;
    return (context, details) {
      final isCombined = details.location == TimeLabelLocation.left;
      final accent = Theme.of(context).colorScheme.primary;
      if (!isCombined) {
        return Text(
          _formatPaddedDuration(details.progress),
          style: TextStyle(color: accent, fontWeight: FontWeight.w600),
        );
      }
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: _formatPaddedDuration(details.progress),
              style: TextStyle(color: accent, fontWeight: FontWeight.w600),
            ),
            TextSpan(text: ' / ${_formatPaddedDuration(details.total)}'),
          ],
        ),
      );
    };
  }

  TimeLabelBuilder? _buildRightLabelBuilder() {
    switch (_labelMode) {
      case _LabelMode.defaultLabels:
        return null;
      case _LabelMode.remainingTime:
        return (context, details) =>
            Text('-${ProgressBar.formatDuration(details.remaining)}');
      case _LabelMode.customFormat:
        return (context, details) {
          final isCombined = details.location == TimeLabelLocation.right;
          final accent = Theme.of(context).colorScheme.primary;
          if (!isCombined) {
            return Text(_formatPaddedDuration(details.total));
          }
          return Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _formatPaddedDuration(details.progress),
                  style: TextStyle(color: accent, fontWeight: FontWeight.w600),
                ),
                TextSpan(text: ' / ${_formatPaddedDuration(details.total)}'),
              ],
            ),
          );
        };
    }
  }

  ValueIndicatorBuilder? _buildValueIndicatorBuilder() {
    if (_indicatorContent == _ValueIndicatorContent.off) return null;
    return (context, details) {
      final colorScheme = Theme.of(context).colorScheme;
      final String label;
      switch (_indicatorContent) {
        case _ValueIndicatorContent.off:
          label = '';
        case _ValueIndicatorContent.timePill:
          label = details.text;
        case _ValueIndicatorContent.verseLabel:
          final totalMs = details.total.inMilliseconds;
          final ratio = totalMs > 0
              ? (details.progress.inMilliseconds / totalMs).clamp(0.0, 0.999)
              : 0.0;
          final verseNumber = (ratio * 5).floor() + 1;
          label = 'Verse $verseNumber · ${details.text}';
      }
      return Material(
        elevation: 3,
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      );
    };
  }

  Offset? _buildValueIndicatorOffset() {
    if (_indicatorOffsetDx == null && _indicatorOffsetDy == null) {
      return null;
    }
    return Offset(_indicatorOffsetDx ?? 0.0, _indicatorOffsetDy ?? -8.0);
  }

  Widget _buildProgressBar() {
    return StreamBuilder<DurationState>(
      stream: _manager.durationState,
      builder: (context, snapshot) {
        final durationState = snapshot.data;
        final progress = durationState?.progress ?? Duration.zero;
        final buffered = durationState?.buffered ?? Duration.zero;
        final total = durationState?.total ?? Duration.zero;
        return ProgressBar(
          progress: progress,
          buffered: buffered,
          total: total,
          onSeek: _manager.seek,
          onDragStart: (details) {
            _scrubDurationNotifier.value = details.progress;
          },
          onDragUpdate: (details) {
            _scrubDurationNotifier.value = details.progress;
          },
          onDragEnd: () {
            _scrubDurationNotifier.value = null;
          },
          barHeight: _barHeight,
          baseBarColor: _useCustomColors
              ? _customProgressColor.withValues(alpha: 0.24)
              : null,
          progressBarColor: _useCustomColors ? _customProgressColor : null,
          bufferedBarColor: _useCustomColors
              ? _customProgressColor.withValues(alpha: 0.35)
              : null,
          thumbColor: _useCustomColors ? _customThumbColor : null,
          thumbGlowColor: _useCustomColors
              ? _customThumbColor.withValues(alpha: 0.3)
              : null,
          barCapShape: _barCapShape,
          thumbRadius: _thumbRadius,
          thumbGlowRadius: _thumbGlowRadius,
          thumbCanPaintOutsideBar: _thumbCanPaintOutsideBar,
          thumb: _buildCustomThumb(),
          timeLabelLocation: _labelLocation,
          timeLabelTextStyle: _labelFontSize != null
              ? TextStyle(fontSize: _labelFontSize)
              : null,
          timeLabelPadding: _labelPadding,
          leftTimeLabelBuilder: _buildLeftLabelBuilder(),
          rightTimeLabelBuilder: _buildRightLabelBuilder(),
          valueIndicatorBuilder: _buildValueIndicatorBuilder(),
          valueIndicatorShowMode: _indicatorShowMode,
          valueIndicatorOffset: _buildValueIndicatorOffset(),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingRowLabel extends StatelessWidget {
  const _SettingRowLabel({
    required this.label,
    this.trailing,
  });

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: textTheme.bodyMedium),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _NullableSliderRow extends StatelessWidget {
  const _NullableSliderRow({
    required this.label,
    required this.value,
    required this.fallbackValue,
    required this.min,
    required this.max,
    required this.divisions,
    required this.unit,
    required this.onChanged,
    required this.onReset,
    this.subtitle,
    this.enabled = true,
  });

  final String label;
  final String? subtitle;
  final bool enabled;
  final double? value;
  final double fallbackValue;
  final double min;
  final double max;
  final int divisions;
  final String unit;
  final ValueChanged<double> onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effective = (value ?? fallbackValue).clamp(min, max);
    final isAuto = value == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: enabled
                          ? null
                          : colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isAuto
                    ? 'Auto (${fallbackValue.round()}$unit)'
                    : '${effective.round()}$unit',
                style: textTheme.labelMedium,
              ),
            ),
            if (!isAuto && enabled) ...[
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onReset,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.undo,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        Slider(
          value: effective,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}

class _ColorSwatchRow extends StatelessWidget {
  const _ColorSwatchRow({
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final List<Color> colors;
  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final color in colors)
          GestureDetector(
            onTap: () => onSelected(color),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected == color
                      ? colorScheme.onSurface
                      : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: selected == color
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ),
      ],
    );
  }
}
