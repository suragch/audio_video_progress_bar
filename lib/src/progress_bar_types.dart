import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// This is where the current time and total time labels should appear in
/// relation to the progress bar.
enum TimeLabelLocation {
  ///  The time is displayed above the progress bar.
  ///
  ///  | 01:23              05:00 |
  ///  | -------O---------------- |
  above,

  ///  The time is displayed below the progress bar.
  ///
  ///  | -------O---------------- |
  ///  | 01:23              05:00 |
  below,

  ///  The time is displayed on the sides of the progress bar.
  ///
  ///  | 01:23 -------O---------------- 05:00 |
  sides,

  ///  The combined time is displayed to the left of the progress bar.
  ///
  ///  | 01:23 / 05:00 -------O---------------- |
  left,

  ///  The combined time is displayed to the right of the progress bar.
  ///
  ///  | -------O---------------- 01:23 / 05:00 |
  right,

  ///  The time is not displayed.
  ///
  ///  | -------O---------------- |
  none,
}

/// Contextual data passed to [ProgressBar.leftTimeLabelBuilder] and
/// [ProgressBar.rightTimeLabelBuilder].
@immutable
class TimeLabelDetails {
  const TimeLabelDetails({
    required this.progress,
    required this.total,
    required this.text,
    required this.location,
  });

  /// The currently displayed progress duration (updates live while dragging).
  final Duration progress;

  /// The total media duration.
  final Duration total;

  /// The remaining media duration (`total - progress`, clamped to `Duration.zero`).
  Duration get remaining {
    final diff = total - progress;
    return diff.isNegative ? Duration.zero : diff;
  }

  /// The default formatted time string for this label:
  /// - Left label in `above`, `below`, `sides`: elapsed progress (e.g., `'0:03'`).
  /// - Right label in `above`, `below`, `sides`: total duration (e.g., `'3:13'`).
  /// - Label in `left` or `right`: combined elapsed and total (e.g., `'0:03 / 3:13'`).
  final String text;

  /// The resolved [TimeLabelLocation] for this progress bar.
  final TimeLabelLocation location;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimeLabelDetails &&
        other.progress == progress &&
        other.total == total &&
        other.text == text &&
        other.location == location;
  }

  @override
  int get hashCode => Object.hash(progress, total, text, location);

  @override
  String toString() => '${objectRuntimeType(this, 'TimeLabelDetails')}('
      'progress: $progress, '
      'total: $total, '
      'text: $text, '
      'location: $location)';
}

/// Builds a custom widget for a progress bar time label.
typedef TimeLabelBuilder = Widget Function(
  BuildContext context,
  TimeLabelDetails details,
);

/// Controls when the widget built by [ProgressBar.valueIndicatorBuilder] is visible.
enum ValueIndicatorShowMode {
  /// Visible only while the user is actively dragging the thumb.
  onDrag,

  /// Visible while the user is dragging, hovering over, or focusing the bar.
  onActive,

  /// Always visible whenever [ProgressBar.valueIndicatorBuilder] is provided.
  always,
}

/// Contextual data passed to [ProgressBar.valueIndicatorBuilder].
@immutable
class ValueIndicatorDetails {
  const ValueIndicatorDetails({
    required this.progress,
    required this.total,
    required this.text,
    required this.isDragging,
    required this.isHovered,
    required this.isFocused,
  });

  /// The currently displayed progress duration (updates live while dragging).
  final Duration progress;

  /// The total media duration.
  final Duration total;

  /// The remaining media duration (`total - progress`, clamped to `Duration.zero`).
  Duration get remaining {
    final diff = total - progress;
    return diff.isNegative ? Duration.zero : diff;
  }

  /// The default formatted progress string (e.g., `'0:03'`).
  final String text;

  /// Whether the user is currently dragging the thumb.
  final bool isDragging;

  /// Whether a pointer is currently hovering over the progress bar.
  final bool isHovered;

  /// Whether the progress bar currently has keyboard focus.
  final bool isFocused;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ValueIndicatorDetails &&
        other.progress == progress &&
        other.total == total &&
        other.text == text &&
        other.isDragging == isDragging &&
        other.isHovered == isHovered &&
        other.isFocused == isFocused;
  }

  @override
  int get hashCode => Object.hash(
        progress,
        total,
        text,
        isDragging,
        isHovered,
        isFocused,
      );

  @override
  String toString() => '${objectRuntimeType(this, 'ValueIndicatorDetails')}('
      'progress: $progress, '
      'total: $total, '
      'text: $text, '
      'isDragging: $isDragging, '
      'isHovered: $isHovered, '
      'isFocused: $isFocused)';
}

/// Builds a floating value indicator widget anchored above the thumb.
typedef ValueIndicatorBuilder = Widget Function(
  BuildContext context,
  ValueIndicatorDetails details,
);

/// The shape of the progress bar at the left and right ends.
enum BarCapShape {
  /// The left and right ends of the bar are round.
  round,

  /// The left and right ends of the bar are square.
  square,
}

/// The callback signature for when the thumb begins a horizontal drag.
typedef ThumbDragStartCallback = void Function(ThumbDragDetails details);

/// The callback signature for when the thumb is moving horizontally and has
/// new data.
typedef ThumbDragUpdateCallback = void Function(ThumbDragDetails details);

/// Data to pass back on drag callback events.
@immutable
class ThumbDragDetails {
  const ThumbDragDetails({
    this.progress = Duration.zero,
    this.globalPosition = Offset.zero,
    this.localPosition = Offset.zero,
  });

  /// The duration position of the thumb on the progress bar.
  final Duration progress;

  /// The global position of the drag event moving the thumb on the progress bar.
  final Offset globalPosition;

  /// The local position of the drag event moving the thumb on the progress bar.
  final Offset localPosition;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThumbDragDetails &&
        other.progress == progress &&
        other.globalPosition == globalPosition &&
        other.localPosition == localPosition;
  }

  @override
  int get hashCode => Object.hash(progress, globalPosition, localPosition);

  @override
  String toString() => '${objectRuntimeType(this, 'ThumbDragDetails')}('
      'progress: $progress, '
      'global: $globalPosition, '
      'local: $localPosition)';
}
