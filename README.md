# audio_video_progress_bar

A progress bar widget to show or change the position of an audio or video stream.

![](./supplemental/progress_bar_demo.gif)

***Note**: This package does not play audio or video itself. It's just a widget you can use to show the progress of your audio or video player. This widget is easier to connect to a media player than the Flutter Slider widget is. It also supports showing the buffered status for streamed media.*

## Example

Add the `ProgressBar` widget to your UI. A static example would look like this:

```dart
ProgressBar(
  progress: Duration(milliseconds: 1000),
  buffered: Duration(milliseconds: 2000),
  total: Duration(milliseconds: 5000),
  onSeek: (duration) {
    print('User selected a new time: $duration');
  },
),
```

However, you would normally wrap it in a builder widget that is updated by an audio or video player. That might look something like this:

```dart
StreamBuilder<DurationState>(
  stream: _durationState,
  builder: (context, snapshot) {
    final durationState = snapshot.data;
    final progress = durationState?.progress ?? Duration.zero;
    final buffered = durationState?.buffered ?? Duration.zero;
    final total = durationState?.total ?? Duration.zero;
    return ProgressBar(
      progress: progress,
      buffered: buffered,
      total: total,
      onSeek: (duration) {
        _player.seek(duration);
      },
    );
  },
),

...

class DurationState {
  const DurationState({
    required this.progress,
    required this.buffered,
    this.total,
  });
  final Duration progress;
  final Duration buffered;
  final Duration? total;
}
```

You can check out the GitHub repo for the full [example](https://github.com/suragch/audio_video_progress_bar/tree/master/example) using the [just_audio](https://pub.dev/packages/just_audio) plugin. There is no requirement to use `just_audio` or even a `StreamBuilder`, though. You can use any audio or video player that provides updates about the current play location. Just rebuild the `ProgressBar` widget with the new `Duration` states.

You'll probably want to add other buttons like start and pause, but these are not included with this package. They aren't hard to build, though, and you can find an example in the GitHub repo.

![](./supplemental/progress_bar_demo_with_buttons.gif)

Thanks to the [just_audio code example](https://github.com/ryanheise/just_audio/blob/master/just_audio/example/lib/main.dart) for help with the buttons.

## Customization

`ProgressBar` has no dependency on Material or Cupertino, yet automatically picks up your app's ambient primary color (from `MaterialApp` or `CupertinoApp` via `DefaultSelectionStyle.of(context).cursorColor`) and ambient text style (via `DefaultTextStyle.of(context).style`), so changing the theme will also update this widget:

![](./supplemental/deep_purple_theme.png)

![](./supplemental/orange_theme.png)

![](./supplemental/dark_theme.png)

However, you can set your own colors and sizes as well:

```dart
ProgressBar(
  progress: progress,
  buffered: buffered,
  total: total,
  progressBarColor: Colors.red,
  baseBarColor: Colors.white.withValues(alpha: 0.24),
  bufferedBarColor: Colors.white.withValues(alpha: 0.24),
  thumbColor: Colors.white,
  barHeight: 3.0,
  thumbRadius: 5.0,
  onSeek: (duration) {
    _player.seek(duration);
  },
);
```

Which would look like this (if the app has a dark theme):

![](./supplemental/custom_theme.png)

You can also set the location of the time labels:

```dart
ProgressBar(
  ...
  timeLabelLocation: TimeLabelLocation.sides,
);
```

Now the time labels are displayed on the side:

![](./supplemental/side_labels.png)

You can also configure default styling across a subtree with `ProgressBarTheme`. Setting `progressBarColor` automatically derives `thumbColor`, `baseBarColor`, `bufferedBarColor`, and `thumbGlowColor` unless overridden:

```dart
ProgressBarTheme(
  data: const ProgressBarThemeData(
    progressBarColor: Colors.red,
  ),
  child: ProgressBar(
    progress: progress,
    total: total,
  ),
)
```

Use `ProgressBarTheme.merge` to override specific properties in a nested subtree while preserving enclosing theme values:

```dart
ProgressBarTheme.merge(
  data: const ProgressBarThemeData(
    barHeight: 8.0,
    timeLabelLocation: TimeLabelLocation.sides,
  ),
  child: ProgressBar(
    progress: progress,
    total: total,
  ),
)
```

> **Note:** If you use a custom design system or set `TextSelectionThemeData(cursorColor: ...)` to a color different from your desired progress bar color, wrap your root widget (or `MaterialApp.builder`) in `ProgressBarTheme` to specify the default `progressBarColor`.

### Custom Thumb Widget

Pass any Flutter widget to `thumb` to replace the default circle thumb. Layout height, side-label padding, and `thumbCanPaintOutsideBar` clamping automatically adapt to the custom widget's size (including tall playheads or icons). The default circular glow is turned off for custom thumbs unless you pass an explicit `thumbGlowRadius`:

```dart
ProgressBar(
  progress: progress,
  total: total,
  thumb: const DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.red,
      shape: BoxShape.circle,
      border: Border.fromBorderSide(
        BorderSide(color: Colors.green, width: 3),
      ),
    ),
    child: SizedBox(width: 24, height: 24),
  ),
)
```

![](./supplemental/custom_thumb.png)

```dart
ProgressBar(
  progress: progress,
  total: total,
  thumb: const DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.deepPurple,
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    child: SizedBox(
      width: 28,
      height: 28,
      child: Icon(Icons.music_note, color: Colors.white, size: 18),
    ),
  ),
)
```

![](./supplemental/custom_thumb_icon.png)

> **Tip:** Prefer passing a `const` widget (or caching the widget instance across playback rebuilds) so Flutter skips reconciling the thumb subtree on every playback tick.

### Combined & Custom Time Labels

Use `TimeLabelLocation.left` or `TimeLabelLocation.right` for a single combined inline label (`0:03 / 3:13`), and customize formatting or content with `leftTimeLabelBuilder` and `rightTimeLabelBuilder`:

```dart
// Remaining time on the right (replaces TimeLabelType.remainingTime)
ProgressBar(
  progress: progress,
  total: total,
  rightTimeLabelBuilder: (context, details) =>
      Text('-${ProgressBar.formatDuration(details.remaining)}'),
)
```

![](./supplemental/remaining_time_label.png)

```dart
// Combined inline label on the right with custom two-tone formatting
ProgressBar(
  progress: progress,
  total: total,
  timeLabelLocation: TimeLabelLocation.right,
  rightTimeLabelBuilder: (context, details) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String format(Duration d) =>
        '${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}';
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: format(details.progress),
            style: const TextStyle(color: Colors.blue),
          ),
          TextSpan(text: '/${format(details.total)}'),
        ],
      ),
    );
  },
)
```

![](./supplemental/combined_time_label.png)

### Floating Value Indicator

Display a floating widget above the thumb (such as a scrubbed timestamp or chapter/verse label) with `valueIndicatorBuilder`. Control when it appears using `valueIndicatorShowMode` (`onDrag`, `onActive`, or `always`) and adjust positioning with `valueIndicatorOffset`:

```dart
// Scrubbed time pill shown while dragging
ProgressBar(
  progress: progress,
  total: total,
  valueIndicatorShowMode: ValueIndicatorShowMode.onDrag,
  valueIndicatorBuilder: (context, details) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.black87,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      details.text,
      style: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  ),
)
```

![](./supplemental/value_indicator_time.png)

```dart
// Chapter or verse label anchored above the thumb
ProgressBar(
  progress: progress,
  total: total,
  valueIndicatorShowMode: ValueIndicatorShowMode.onActive,
  valueIndicatorBuilder: (context, details) {
    final verse = (details.progress.inSeconds ~/ 15) + 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Verse $verse',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  },
)
```

![](./supplemental/value_indicator_verse.png)

### Expanded Touch Target

Thin bars and small thumbs can be hard to tap or drag on touchscreens. Set `minInteractiveHeight` (on `ProgressBar` or via `ProgressBarThemeData`) to expand the vertical hit area around the track without changing `barHeight`, `thumbRadius`, `timeLabelPadding` spacing, or value indicator positioning:

```dart
ProgressBar(
  progress: progress,
  total: total,
  barHeight: 4.0,
  thumbRadius: 4.0,
  minInteractiveHeight: 48.0,
  onSeek: _player.seek,
)
```

> **Note:** Because `ProgressBar` eagerly claims pointer-down events for horizontal dragging, setting a large `minInteractiveHeight` inside a vertical scrollable (such as a `ListView`) increases the vertical band that captures gestures instead of scrolling.

## Notes

If you're interested in how this widget was made, check out the article [Creating a Flutter widget from scratch](https://suragch.medium.com/creating-a-flutter-widget-from-scratch-a9c01c47c630).

Please [open an issue](https://github.com/suragch/audio_video_progress_bar/issues) if you find any bugs.