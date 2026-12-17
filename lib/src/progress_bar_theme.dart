import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'progress_bar_types.dart';

/// Applies a theme to descendant [ProgressBar] widgets.
///
/// Descendant widgets obtain the current theme's [ProgressBarThemeData] object
/// using [ProgressBarTheme.of] or [ProgressBarTheme.maybeOf]. When a widget
/// uses [ProgressBarTheme.of] or [ProgressBarTheme.maybeOf], it is
/// automatically rebuilt if the theme later changes.
class ProgressBarTheme extends InheritedTheme {
  /// Creates a progress bar theme that controls the visual properties of
  /// descendant [ProgressBar] widgets.
  const ProgressBarTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The properties for descendant [ProgressBar] widgets.
  final ProgressBarThemeData data;

  /// Returns the [ProgressBarThemeData] from the closest [ProgressBarTheme]
  /// ancestor, or an empty `const ProgressBarThemeData()` if none exists.
  static ProgressBarThemeData of(BuildContext context) {
    return maybeOf(context) ?? const ProgressBarThemeData();
  }

  /// Returns the [ProgressBarThemeData] from the closest [ProgressBarTheme]
  /// ancestor, or `null` if none exists.
  static ProgressBarThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ProgressBarTheme>()?.data;
  }

  /// Creates a [ProgressBarTheme] that merges [data] into the closest
  /// enclosing [ProgressBarTheme], if any.
  static Widget merge({
    Key? key,
    required ProgressBarThemeData data,
    required Widget child,
  }) {
    return Builder(
      builder: (BuildContext context) {
        return ProgressBarTheme(
          key: key,
          data: ProgressBarTheme.of(context).merge(data),
          child: child,
        );
      },
    );
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return ProgressBarTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(ProgressBarTheme oldWidget) => data != oldWidget.data;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    data.debugFillProperties(properties);
  }
}

/// Defines the visual properties of [ProgressBar] widgets.
///
/// Used by [ProgressBarTheme] to provide default styling for descendant
/// [ProgressBar] widgets. Any property left `null` falls back to the widget's
/// ambient or built-in defaults.
@immutable
class ProgressBarThemeData with Diagnosticable {
  /// Creates a [ProgressBarThemeData] that can be used to override the default
  /// visual properties of [ProgressBar] widgets.
  const ProgressBarThemeData({
    this.barHeight,
    this.baseBarColor,
    this.progressBarColor,
    this.bufferedBarColor,
    this.barCapShape,
    this.thumbRadius,
    this.thumbColor,
    this.thumbGlowColor,
    this.thumbGlowRadius,
    this.thumbCanPaintOutsideBar,
    this.timeLabelLocation,
    this.timeLabelTextStyle,
    this.timeLabelPadding,
    this.valueIndicatorShowMode,
    this.valueIndicatorOffset,
    this.minInteractiveHeight,
  })  : assert(barHeight == null || barHeight >= 0),
        assert(thumbRadius == null || thumbRadius >= 0),
        assert(thumbGlowRadius == null || thumbGlowRadius >= 0),
        assert(
          minInteractiveHeight == null ||
              (minInteractiveHeight >= 0 &&
                  minInteractiveHeight < double.infinity),
        );

  /// The vertical thickness of the progress bar.
  final double? barHeight;

  /// The color of the progress bar before playback has started.
  final Color? baseBarColor;

  /// The color of the progress bar to the left of the current playing
  /// progress.
  final Color? progressBarColor;

  /// The color of the progress bar between the progress location and the
  /// buffered location.
  final Color? bufferedBarColor;

  /// The shape of the bar at the left and right ends.
  final BarCapShape? barCapShape;

  /// The radius of the circle for the moveable progress bar thumb.
  final double? thumbRadius;

  /// The color of the circle for the moveable progress bar thumb.
  final Color? thumbColor;

  /// The color of the pressed-down effect of the moveable progress bar thumb.
  final Color? thumbGlowColor;

  /// The radius of the circle for the pressed-down effect of the moveable
  /// progress bar thumb.
  final double? thumbGlowRadius;

  /// Whether the thumb will paint outside the bounds of the bar at the
  /// start and end.
  final bool? thumbCanPaintOutsideBar;

  /// The location for the progress and total duration text labels.
  final TimeLabelLocation? timeLabelLocation;

  /// The [TextStyle] used by the time labels.
  final TextStyle? timeLabelTextStyle;

  /// The extra space between the time labels and the progress bar.
  final double? timeLabelPadding;

  /// Controls when the floating value indicator is visible.
  final ValueIndicatorShowMode? valueIndicatorShowMode;

  /// Additional offset applied to the value indicator relative to the
  /// top-center of the thumb.
  final Offset? valueIndicatorOffset;

  /// The minimum vertical hit-target height around the progress bar track.
  final double? minInteractiveHeight;

  /// Creates a copy of this object with the given fields replaced with the new
  /// values.
  ProgressBarThemeData copyWith({
    double? barHeight,
    Color? baseBarColor,
    Color? progressBarColor,
    Color? bufferedBarColor,
    BarCapShape? barCapShape,
    double? thumbRadius,
    Color? thumbColor,
    Color? thumbGlowColor,
    double? thumbGlowRadius,
    bool? thumbCanPaintOutsideBar,
    TimeLabelLocation? timeLabelLocation,
    TextStyle? timeLabelTextStyle,
    double? timeLabelPadding,
    ValueIndicatorShowMode? valueIndicatorShowMode,
    Offset? valueIndicatorOffset,
    double? minInteractiveHeight,
  }) {
    return ProgressBarThemeData(
      barHeight: barHeight ?? this.barHeight,
      baseBarColor: baseBarColor ?? this.baseBarColor,
      progressBarColor: progressBarColor ?? this.progressBarColor,
      bufferedBarColor: bufferedBarColor ?? this.bufferedBarColor,
      barCapShape: barCapShape ?? this.barCapShape,
      thumbRadius: thumbRadius ?? this.thumbRadius,
      thumbColor: thumbColor ?? this.thumbColor,
      thumbGlowColor: thumbGlowColor ?? this.thumbGlowColor,
      thumbGlowRadius: thumbGlowRadius ?? this.thumbGlowRadius,
      thumbCanPaintOutsideBar:
          thumbCanPaintOutsideBar ?? this.thumbCanPaintOutsideBar,
      timeLabelLocation: timeLabelLocation ?? this.timeLabelLocation,
      timeLabelTextStyle: timeLabelTextStyle ?? this.timeLabelTextStyle,
      timeLabelPadding: timeLabelPadding ?? this.timeLabelPadding,
      valueIndicatorShowMode:
          valueIndicatorShowMode ?? this.valueIndicatorShowMode,
      valueIndicatorOffset: valueIndicatorOffset ?? this.valueIndicatorOffset,
      minInteractiveHeight: minInteractiveHeight ?? this.minInteractiveHeight,
    );
  }

  /// Returns a new [ProgressBarThemeData] that matches this object, with any
  /// non-null values from [other] overriding the corresponding values here.
  ///
  /// If both [timeLabelTextStyle] and `other.timeLabelTextStyle` are non-null
  /// and `other.timeLabelTextStyle!.inherit` is `true`, the text styles are
  /// merged via [TextStyle.merge].
  ProgressBarThemeData merge(ProgressBarThemeData? other) {
    if (other == null) {
      return this;
    }
    final TextStyle? mergedTextStyle;
    if (other.timeLabelTextStyle == null) {
      mergedTextStyle = timeLabelTextStyle;
    } else if (timeLabelTextStyle == null ||
        !other.timeLabelTextStyle!.inherit) {
      mergedTextStyle = other.timeLabelTextStyle;
    } else {
      mergedTextStyle = timeLabelTextStyle!.merge(other.timeLabelTextStyle);
    }
    return ProgressBarThemeData(
      barHeight: other.barHeight ?? barHeight,
      baseBarColor: other.baseBarColor ?? baseBarColor,
      progressBarColor: other.progressBarColor ?? progressBarColor,
      bufferedBarColor: other.bufferedBarColor ?? bufferedBarColor,
      barCapShape: other.barCapShape ?? barCapShape,
      thumbRadius: other.thumbRadius ?? thumbRadius,
      thumbColor: other.thumbColor ?? thumbColor,
      thumbGlowColor: other.thumbGlowColor ?? thumbGlowColor,
      thumbGlowRadius: other.thumbGlowRadius ?? thumbGlowRadius,
      thumbCanPaintOutsideBar:
          other.thumbCanPaintOutsideBar ?? thumbCanPaintOutsideBar,
      timeLabelLocation: other.timeLabelLocation ?? timeLabelLocation,
      timeLabelTextStyle: mergedTextStyle,
      timeLabelPadding: other.timeLabelPadding ?? timeLabelPadding,
      valueIndicatorShowMode:
          other.valueIndicatorShowMode ?? valueIndicatorShowMode,
      valueIndicatorOffset: other.valueIndicatorOffset ?? valueIndicatorOffset,
      minInteractiveHeight: other.minInteractiveHeight ?? minInteractiveHeight,
    );
  }

  /// Linearly interpolates between two [ProgressBarThemeData] objects.
  static ProgressBarThemeData? lerp(
    ProgressBarThemeData? a,
    ProgressBarThemeData? b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }
    return ProgressBarThemeData(
      barHeight: lerpDouble(a?.barHeight, b?.barHeight, t),
      baseBarColor: Color.lerp(a?.baseBarColor, b?.baseBarColor, t),
      progressBarColor: Color.lerp(a?.progressBarColor, b?.progressBarColor, t),
      bufferedBarColor: Color.lerp(a?.bufferedBarColor, b?.bufferedBarColor, t),
      barCapShape: t < 0.5 ? a?.barCapShape : b?.barCapShape,
      thumbRadius: lerpDouble(a?.thumbRadius, b?.thumbRadius, t),
      thumbColor: Color.lerp(a?.thumbColor, b?.thumbColor, t),
      thumbGlowColor: Color.lerp(a?.thumbGlowColor, b?.thumbGlowColor, t),
      thumbGlowRadius: lerpDouble(a?.thumbGlowRadius, b?.thumbGlowRadius, t),
      thumbCanPaintOutsideBar:
          t < 0.5 ? a?.thumbCanPaintOutsideBar : b?.thumbCanPaintOutsideBar,
      timeLabelLocation: t < 0.5 ? a?.timeLabelLocation : b?.timeLabelLocation,
      timeLabelTextStyle:
          TextStyle.lerp(a?.timeLabelTextStyle, b?.timeLabelTextStyle, t),
      timeLabelPadding: lerpDouble(a?.timeLabelPadding, b?.timeLabelPadding, t),
      valueIndicatorShowMode:
          t < 0.5 ? a?.valueIndicatorShowMode : b?.valueIndicatorShowMode,
      valueIndicatorOffset:
          Offset.lerp(a?.valueIndicatorOffset, b?.valueIndicatorOffset, t),
      minInteractiveHeight:
          lerpDouble(a?.minInteractiveHeight, b?.minInteractiveHeight, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is ProgressBarThemeData &&
        other.barHeight == barHeight &&
        other.baseBarColor == baseBarColor &&
        other.progressBarColor == progressBarColor &&
        other.bufferedBarColor == bufferedBarColor &&
        other.barCapShape == barCapShape &&
        other.thumbRadius == thumbRadius &&
        other.thumbColor == thumbColor &&
        other.thumbGlowColor == thumbGlowColor &&
        other.thumbGlowRadius == thumbGlowRadius &&
        other.thumbCanPaintOutsideBar == thumbCanPaintOutsideBar &&
        other.timeLabelLocation == timeLabelLocation &&
        other.timeLabelTextStyle == timeLabelTextStyle &&
        other.timeLabelPadding == timeLabelPadding &&
        other.valueIndicatorShowMode == valueIndicatorShowMode &&
        other.valueIndicatorOffset == valueIndicatorOffset &&
        other.minInteractiveHeight == minInteractiveHeight;
  }

  @override
  int get hashCode => Object.hash(
        barHeight,
        baseBarColor,
        progressBarColor,
        bufferedBarColor,
        barCapShape,
        thumbRadius,
        thumbColor,
        thumbGlowColor,
        thumbGlowRadius,
        thumbCanPaintOutsideBar,
        timeLabelLocation,
        timeLabelTextStyle,
        timeLabelPadding,
        valueIndicatorShowMode,
        valueIndicatorOffset,
        minInteractiveHeight,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('barHeight', barHeight, defaultValue: null));
    properties
        .add(ColorProperty('baseBarColor', baseBarColor, defaultValue: null));
    properties.add(ColorProperty('progressBarColor', progressBarColor,
        defaultValue: null));
    properties.add(ColorProperty('bufferedBarColor', bufferedBarColor,
        defaultValue: null));
    properties.add(EnumProperty<BarCapShape>('barCapShape', barCapShape,
        defaultValue: null));
    properties
        .add(DoubleProperty('thumbRadius', thumbRadius, defaultValue: null));
    properties.add(ColorProperty('thumbColor', thumbColor, defaultValue: null));
    properties.add(
        ColorProperty('thumbGlowColor', thumbGlowColor, defaultValue: null));
    properties.add(
        DoubleProperty('thumbGlowRadius', thumbGlowRadius, defaultValue: null));
    properties.add(DiagnosticsProperty<bool>(
        'thumbCanPaintOutsideBar', thumbCanPaintOutsideBar,
        defaultValue: null));
    properties.add(EnumProperty<TimeLabelLocation>(
        'timeLabelLocation', timeLabelLocation,
        defaultValue: null));
    properties.add(DiagnosticsProperty<TextStyle>(
        'timeLabelTextStyle', timeLabelTextStyle,
        defaultValue: null));
    properties.add(DoubleProperty('timeLabelPadding', timeLabelPadding,
        defaultValue: null));
    properties.add(EnumProperty<ValueIndicatorShowMode>(
        'valueIndicatorShowMode', valueIndicatorShowMode,
        defaultValue: null));
    properties.add(DiagnosticsProperty<Offset>(
        'valueIndicatorOffset', valueIndicatorOffset,
        defaultValue: null));
    properties.add(DoubleProperty('minInteractiveHeight', minInteractiveHeight,
        defaultValue: null));
  }
}
