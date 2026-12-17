import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'src/progress_bar_theme.dart';
import 'src/progress_bar_types.dart';

export 'src/progress_bar_theme.dart';
export 'src/progress_bar_types.dart';

/// A progress bar widget to show or set the location of the currently
/// playing audio or video content.
///
/// This widget does not itself play audio or video content, but you can
/// use it in conjunction with an audio plugin. It is a more convenient
/// replacement for the Flutter Slider widget.
class ProgressBar extends StatefulWidget {
  /// You must set the current audio or video duration [progress] and also
  /// the [total] duration. Optionally set the [buffered] content progress
  /// as well.
  ///
  /// When a user drags the thumb to a new location you can be notified
  /// by the [onSeek] callback so that you can update your audio/video player.
  const ProgressBar({
    super.key,
    required this.progress,
    required this.total,
    this.buffered,
    this.onSeek,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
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
    this.thumb,
    this.timeLabelLocation,
    this.timeLabelTextStyle,
    this.timeLabelPadding,
    this.leftTimeLabelBuilder,
    this.rightTimeLabelBuilder,
    this.valueIndicatorBuilder,
    this.valueIndicatorShowMode,
    this.valueIndicatorOffset,
    this.minInteractiveHeight,
    this.focusNode,
    this.autofocus = false,
  })  : assert(barHeight == null || barHeight >= 0),
        assert(thumbRadius == null || thumbRadius >= 0),
        assert(thumbGlowRadius == null || thumbGlowRadius >= 0),
        assert(
          minInteractiveHeight == null ||
              (minInteractiveHeight >= 0 &&
                  minInteractiveHeight < double.infinity),
        );

  /// The elapsed playing time of the media.
  ///
  /// This should not be greater than the [total] time.
  final Duration progress;

  /// The total duration of the media.
  final Duration total;

  /// The currently buffered content of the media.
  ///
  /// This is useful for streamed content. If you are playing a local file
  /// then you can leave this out.
  final Duration? buffered;

  /// A callback when user moves the thumb.
  ///
  /// When the user moved the thumb on the progress bar this callback will
  /// run. It will not run until after the user has finished the touch event.
  ///
  /// You will get the chosen duration to start playing at which you can pass
  /// on to your media player.
  ///
  /// If you want continuous duration updates as the user moves the thumb,
  /// see [onDragUpdate], where the provided [ThumbDragDetails] has a
  /// `progress` with the seek duration on it.
  ///
  /// When [onSeek], [onDragStart], [onDragUpdate], and [onDragEnd] are all
  /// `null`, the progress bar is non-interactive (read-only).
  final ValueChanged<Duration>? onSeek;

  /// A callback when the user starts to move the thumb.
  ///
  /// This will be called only once when the drag begins. This provides you
  /// with the [ThumbDragDetails].
  ///
  /// This method is useful if you are planning to do something like add a time
  /// label and/or video preview over the thumb and you need to do some
  /// initialization.
  ///
  /// Use [onSeek] if you only want to seek to a new audio position when the
  /// drag event has finished.
  final ThumbDragStartCallback? onDragStart;

  /// A callback when the user is moving the thumb.
  ///
  /// This will be called repeatedly as the thumb position changes. This
  /// provides you with the [ThumbDragDetails], which notify you of the global
  /// and local positions of the drag event as well as the current thumb
  /// duration. The current thumb duration will not go beyond [total] or less
  /// that `Duration.zero` so you can use this information to clamp the drag
  /// position values.
  ///
  /// This method is useful if you are planning to do something like add a time
  /// label and/or video preview over the thumb and need to update the position
  /// to stay in sync with the thumb position.
  ///
  /// Use [onSeek] if you only want to seek to a new audio position when the
  /// drag event has finished.
  final ThumbDragUpdateCallback? onDragUpdate;

  /// A callback when the user is finished moving the thumb.
  ///
  /// This will be called only once when the drag ends.
  ///
  /// This method is useful if you are planning to do something like add a time
  /// label and/or video preview over the thumb and you need to dispose of
  /// something when the drag is finished.
  ///
  /// This method is called directly before [onSeek].
  final VoidCallback? onDragEnd;

  /// The vertical thickness of the progress bar.
  ///
  /// Defaults to [ProgressBarThemeData.barHeight] or `5.0`.
  final double? barHeight;

  /// The color of the progress bar before playback has started.
  ///
  /// Defaults to [ProgressBarThemeData.baseBarColor] or [progressBarColor] with
  /// an opacity of `0.24`.
  final Color? baseBarColor;

  /// The color of the progress bar to the left of the current playing
  /// [progress].
  ///
  /// Defaults to [ProgressBarThemeData.progressBarColor],
  /// `DefaultSelectionStyle.of(context).cursorColor`, or `Color(0xFF2196F3)`.
  final Color? progressBarColor;

  /// The color of the progress bar between the [progress] location and the
  /// [buffered] location.
  ///
  /// Defaults to [ProgressBarThemeData.bufferedBarColor] or [progressBarColor]
  /// with an opacity of `0.24`.
  final Color? bufferedBarColor;

  /// The shape of the bar at the left and right ends.
  ///
  /// This affects the base bar for the total time, the current progress bar,
  /// and the buffered progress bar. Defaults to
  /// [ProgressBarThemeData.barCapShape] or [BarCapShape.round].
  final BarCapShape? barCapShape;

  /// The radius of the circle for the moveable progress bar thumb.
  ///
  /// Ignored for layout and painting when [thumb] is provided.
  /// Defaults to [ProgressBarThemeData.thumbRadius] or `10.0`.
  final double? thumbRadius;

  /// The color of the circle for the moveable progress bar thumb.
  ///
  /// When [thumb] is provided, this color is not painted for the thumb itself,
  /// though it still serves as the fallback color for [thumbGlowColor].
  /// Defaults to [ProgressBarThemeData.thumbColor] or [progressBarColor].
  final Color? thumbColor;

  /// The color of the pressed-down effect of the moveable progress bar thumb.
  ///
  /// Defaults to [ProgressBarThemeData.thumbGlowColor] or [thumbColor] with an
  /// opacity of `80 / 255`.
  final Color? thumbGlowColor;

  /// The radius of the circle for the pressed-down effect of the moveable
  /// progress bar thumb.
  ///
  /// When [thumb] is `null`, defaults to [ProgressBarThemeData.thumbGlowRadius]
  /// or `30.0`. When a custom [thumb] is provided, defaults to `0.0` (pass an
  /// explicit non-zero value to show the circular glow behind a custom [thumb]).
  final double? thumbGlowRadius;

  /// Whether the thumb will paint before the start of the bar when at the
  /// beginning or after the end of the bar when at the end.
  ///
  /// Defaults to [ProgressBarThemeData.thumbCanPaintOutsideBar] or `true`,
  /// which means that the thumb will be painted outside of the bounds of the
  /// widget if there are no side labels. You can wrap [ProgressBar] with a
  /// `Padding` widget if your layout needs to leave some extra room for the
  /// thumb.
  ///
  /// When set to `false` the thumb will be clamped within the width of the
  /// bar. This is nice for aligning the thumb with vertical labels at the start
  /// and end of playback. However, because of the clamping, the thumb won't
  /// move during audio/video playback when near the ends. Depending on the
  /// size of the thumb and the length of the song, this usually only lasts
  /// a few seconds. The progress label still indicates that playback
  /// is happening during this time, though.
  final bool? thumbCanPaintOutsideBar;

  /// An optional custom widget to render as the draggable thumb.
  ///
  /// When non-null, replaces the default painted circle thumb. Layout height,
  /// side-label padding, and [thumbCanPaintOutsideBar] clamping automatically
  /// use this widget's laid-out size, while [thumbRadius] is ignored.
  /// By default, the circular glow is disabled when [thumb] is provided; pass
  /// an explicit [thumbGlowRadius] to show it behind the custom thumb.
  ///
  /// For best playback performance, prefer passing a `const` widget or caching
  /// the widget instance across rebuilds so Flutter skips reconciling the
  /// thumb subtree on every playback tick.
  final Widget? thumb;

  /// The location for the [progress] and [total] duration text labels.
  ///
  /// Defaults to [ProgressBarThemeData.timeLabelLocation] or
  /// [TimeLabelLocation.below].
  final TimeLabelLocation? timeLabelLocation;

  /// The [TextStyle] used by the time labels.
  ///
  /// Merged onto `DefaultTextStyle.of(context).style` (and
  /// [ProgressBarThemeData.timeLabelTextStyle], if provided) when `inherit` is
  /// `true`, and respects `MediaQuery.boldTextOf(context)`.
  final TextStyle? timeLabelTextStyle;

  /// The extra space between the time labels and the progress bar.
  ///
  /// Defaults to [ProgressBarThemeData.timeLabelPadding] or `0.0`. A positive
  /// number will move the labels further from the progress bar and a negative
  /// number will move them closer.
  final double? timeLabelPadding;

  /// An optional builder for the left (or [TimeLabelLocation.left]) time label.
  ///
  /// Used when [timeLabelLocation] is [TimeLabelLocation.above],
  /// [TimeLabelLocation.below], [TimeLabelLocation.sides], or
  /// [TimeLabelLocation.left]. Ignored for [TimeLabelLocation.right] and
  /// [TimeLabelLocation.none].
  final TimeLabelBuilder? leftTimeLabelBuilder;

  /// An optional builder for the right (or [TimeLabelLocation.right]) time
  /// label.
  ///
  /// Used when [timeLabelLocation] is [TimeLabelLocation.above],
  /// [TimeLabelLocation.below], [TimeLabelLocation.sides], or
  /// [TimeLabelLocation.right]. Ignored for [TimeLabelLocation.left] and
  /// [TimeLabelLocation.none].
  final TimeLabelBuilder? rightTimeLabelBuilder;

  /// An optional builder for a floating value indicator widget anchored above
  /// the thumb.
  ///
  /// When `null`, no overlay or compositing layer overhead is incurred.
  final ValueIndicatorBuilder? valueIndicatorBuilder;

  /// Controls when the widget built by [valueIndicatorBuilder] is visible.
  ///
  /// Defaults to [ProgressBarThemeData.valueIndicatorShowMode] or
  /// [ValueIndicatorShowMode.onDrag].
  final ValueIndicatorShowMode? valueIndicatorShowMode;

  /// Additional offset applied to the value indicator relative to the
  /// top-center of the thumb.
  ///
  /// Defaults to [ProgressBarThemeData.valueIndicatorOffset] or
  /// `const Offset(0, -8)`.
  final Offset? valueIndicatorOffset;

  /// The minimum vertical hit-target height around the progress bar track.
  ///
  /// Use this to give thin bars or small thumbs a larger tappable and draggable
  /// area without changing [barHeight], [thumbRadius], or value indicator
  /// positioning.
  ///
  /// For [TimeLabelLocation.above] and [TimeLabelLocation.below], extra
  /// interactive height is added symmetrically around the bar center without
  /// increasing the visual gap between the bar and its time labels.
  ///
  /// This minimum height is preserved even when the bar is non-interactive
  /// (all interaction callbacks are `null`) so toggling interactivity does not
  /// cause layout jumps. Pass `0.0` explicitly for a compact read-only bar
  /// inside a themed subtree.
  ///
  /// Note that because [ProgressBar] eagerly accepts pointer-down events for
  /// horizontal dragging, setting a large [minInteractiveHeight] inside a
  /// vertical scrollable (such as a `ListView`) increases the vertical band
  /// that captures gestures instead of scrolling.
  ///
  /// Must be non-negative and finite when non-null. Defaults to
  /// [ProgressBarThemeData.minInteractiveHeight] or `0.0` (the widget's
  /// natural visual height).
  final double? minInteractiveHeight;

  /// An optional focus node to use for keyboard focus on this widget.
  ///
  /// If omitted, an internal focus node is managed automatically.
  final FocusNode? focusNode;

  /// Whether this widget should request focus automatically when mounted.
  ///
  /// Defaults to `false`.
  final bool autofocus;

  static const Color _defaultPrimaryColor = Color(0xFF2196F3);

  /// Formats [duration] as `m:ss`, or `h:mm:ss` when the duration is at least
  /// one hour. Negative durations are prefixed with `-` (e.g., `'-3:10'`).
  static String formatDuration(Duration duration) {
    final isNegative = duration.isNegative;
    final abs = duration.abs();
    final minutes = abs.inMinutes.remainder(Duration.minutesPerHour).toString();
    final seconds = abs.inSeconds
        .remainder(Duration.secondsPerMinute)
        .toString()
        .padLeft(2, '0');
    final formatted = abs.inHours > 0
        ? '${abs.inHours}:${minutes.padLeft(2, '0')}:$seconds'
        : '$minutes:$seconds';
    return isNegative ? '-$formatted' : formatted;
  }

  @override
  State<ProgressBar> createState() => _ProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Duration>('progress', progress));
    properties.add(DiagnosticsProperty<Duration>('total', total));
    properties.add(
      DiagnosticsProperty<Duration>('buffered', buffered, defaultValue: null),
    );
    properties.add(ObjectFlagProperty<ValueChanged<Duration>>('onSeek', onSeek,
        ifNull: 'unimplemented'));
    properties.add(ObjectFlagProperty<ThumbDragStartCallback>(
        'onDragStart', onDragStart,
        ifNull: 'unimplemented'));
    properties.add(ObjectFlagProperty<ThumbDragUpdateCallback>(
        'onDragUpdate', onDragUpdate,
        ifNull: 'unimplemented'));
    properties.add(ObjectFlagProperty<VoidCallback>('onDragEnd', onDragEnd,
        ifNull: 'unimplemented'));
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
    properties.add(
      FlagProperty(
        'thumbCanPaintOutsideBar',
        value: thumbCanPaintOutsideBar,
        ifTrue: 'true',
        ifFalse: 'false',
        showName: true,
        defaultValue: null,
      ),
    );
    properties
        .add(DiagnosticsProperty<Widget>('thumb', thumb, defaultValue: null));
    properties.add(EnumProperty<TimeLabelLocation>(
        'timeLabelLocation', timeLabelLocation,
        defaultValue: null));
    properties.add(DiagnosticsProperty<TextStyle>(
        'timeLabelTextStyle', timeLabelTextStyle,
        defaultValue: null));
    properties.add(DoubleProperty('timeLabelPadding', timeLabelPadding,
        defaultValue: null));
    properties.add(ObjectFlagProperty<TimeLabelBuilder>.has(
        'leftTimeLabelBuilder', leftTimeLabelBuilder));
    properties.add(ObjectFlagProperty<TimeLabelBuilder>.has(
        'rightTimeLabelBuilder', rightTimeLabelBuilder));
    properties.add(ObjectFlagProperty<ValueIndicatorBuilder>.has(
        'valueIndicatorBuilder', valueIndicatorBuilder));
    properties.add(EnumProperty<ValueIndicatorShowMode>(
        'valueIndicatorShowMode', valueIndicatorShowMode,
        defaultValue: null));
    properties.add(DiagnosticsProperty<Offset>(
        'valueIndicatorOffset', valueIndicatorOffset,
        defaultValue: null));
    properties.add(DoubleProperty('minInteractiveHeight', minInteractiveHeight,
        defaultValue: null));
    properties.add(DiagnosticsProperty<FocusNode>('focusNode', focusNode,
        defaultValue: null));
    properties.add(FlagProperty(
      'autofocus',
      value: autofocus,
      ifTrue: 'autofocus',
      defaultValue: false,
    ));
  }
}

class _IncreaseProgressIntent extends Intent {
  const _IncreaseProgressIntent();
}

class _DecreaseProgressIntent extends Intent {
  const _DecreaseProgressIntent();
}

class _ProgressValueNotifier<T> extends ChangeNotifier
    implements ValueListenable<T> {
  _ProgressValueNotifier(this._value);

  @override
  T get value => _value;
  T _value;

  set value(T newValue) {
    if (_value == newValue) return;
    _value = newValue;
    notifyListeners();
  }

  void setValueSilently(T newValue) {
    _value = newValue;
  }

  void notifyChanged() {
    notifyListeners();
  }
}

class _ProgressBarState extends State<ProgressBar>
    with TickerProviderStateMixin {
  static const Duration _glowAnimationDuration = Duration(milliseconds: 100);
  static const Duration _indicatorAnimationDuration =
      Duration(milliseconds: 100);

  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.arrowRight): _IncreaseProgressIntent(),
    SingleActivator(LogicalKeyboardKey.arrowUp): _IncreaseProgressIntent(),
    SingleActivator(LogicalKeyboardKey.arrowLeft): _DecreaseProgressIntent(),
    SingleActivator(LogicalKeyboardKey.arrowDown): _DecreaseProgressIntent(),
  };

  late final AnimationController _glowController;
  late final CurvedAnimation _glowAnimation;
  late final AnimationController _indicatorAnimationController;
  late final CurvedAnimation _indicatorAnimation;
  late final Map<Type, Action<Intent>> _actions;

  OverlayPortalController _overlayPortalController = OverlayPortalController();
  final LayerLink _thumbLayerLink = LayerLink();

  late final _ProgressValueNotifier<Duration> _displayedProgressNotifier;
  late final _ProgressValueNotifier<Duration> _overlayProgressNotifier;
  final _ProgressValueNotifier<String> _leftLabelTextNotifier =
      _ProgressValueNotifier<String>('');
  final _ProgressValueNotifier<String> _rightLabelTextNotifier =
      _ProgressValueNotifier<String>('');

  late final Widget _defaultLeftLabelWidget;
  late final Widget _defaultRightLabelWidget;

  BuildContext? _renderObjectContext;

  bool _dragging = false;
  bool _hovered = false;
  bool _focused = false;
  double _glowAlphaScale = 1.0;

  TimeLabelLocation? _themeTimeLabelLocation;
  TimeLabelLocation _resolvedTimeLabelLocation = TimeLabelLocation.below;
  ValueIndicatorShowMode _resolvedValueIndicatorShowMode =
      ValueIndicatorShowMode.onDrag;
  Offset _resolvedValueIndicatorOffset = const Offset(0, -8);
  bool _hasOverlay = false;
  bool _overlaySyncScheduled = false;
  bool _overlayProgressNotifyScheduled = false;

  static bool _isWidgetInteractive(ProgressBar bar) =>
      bar.onSeek != null ||
      bar.onDragStart != null ||
      bar.onDragUpdate != null ||
      bar.onDragEnd != null;

  bool get _isInteractive => _isWidgetInteractive(widget);

  static Duration _clampDuration(Duration value, Duration total) {
    final clampedTotal = total.isNegative ? Duration.zero : total;
    if (value.isNegative) return Duration.zero;
    if (value.compareTo(clampedTotal) > 0) return clampedTotal;
    return value;
  }

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: _glowAnimationDuration,
      vsync: this,
    );
    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.fastOutSlowIn,
    );

    _indicatorAnimationController = AnimationController(
      duration: _indicatorAnimationDuration,
      vsync: this,
    );
    _indicatorAnimation = CurvedAnimation(
      parent: _indicatorAnimationController,
      curve: Curves.fastOutSlowIn,
    );
    _indicatorAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed &&
          _overlayPortalController.isShowing) {
        _overlayPortalController.hide();
      }
    });

    final initialProgress = _clampDuration(widget.progress, widget.total);
    _displayedProgressNotifier =
        _ProgressValueNotifier<Duration>(initialProgress);
    _overlayProgressNotifier =
        _ProgressValueNotifier<Duration>(initialProgress);

    _defaultLeftLabelWidget = _buildDefaultLabelWidget(_leftLabelTextNotifier);
    _defaultRightLabelWidget =
        _buildDefaultLabelWidget(_rightLabelTextNotifier);

    _actions = <Type, Action<Intent>>{
      _IncreaseProgressIntent: CallbackAction<_IncreaseProgressIntent>(
        onInvoke: (_) {
          if (!_isInteractive) return null;
          _performSemanticAction(
              (renderObject) => renderObject.increaseAction());
          return null;
        },
      ),
      _DecreaseProgressIntent: CallbackAction<_DecreaseProgressIntent>(
        onInvoke: (_) {
          if (!_isInteractive) return null;
          _performSemanticAction(
              (renderObject) => renderObject.decreaseAction());
          return null;
        },
      ),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = ProgressBarTheme.maybeOf(context);
    _themeTimeLabelLocation = theme?.timeLabelLocation;
    _resolvedTimeLabelLocation = widget.timeLabelLocation ??
        _themeTimeLabelLocation ??
        TimeLabelLocation.below;
    _syncLabelTextNotifiers(_resolvedTimeLabelLocation, notify: true);
  }

  @override
  void didUpdateWidget(ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valueIndicatorBuilder != null &&
        widget.valueIndicatorBuilder == null) {
      _indicatorAnimationController.reset();
      _overlayPortalController = OverlayPortalController();
    }

    if (_isWidgetInteractive(oldWidget) && !_isInteractive) {
      _dragging = false;
      _hovered = false;
      _focused = false;
      _glowController.reverse();
    }

    _resolvedTimeLabelLocation = widget.timeLabelLocation ??
        _themeTimeLabelLocation ??
        TimeLabelLocation.below;

    if (!_dragging) {
      final clamped = _clampDuration(widget.progress, widget.total);
      _displayedProgressNotifier.value = clamped;
      if (_overlayProgressNotifier.value != clamped) {
        _overlayProgressNotifier.setValueSilently(clamped);
        _scheduleOverlayProgressNotify();
      }
    } else if (widget.total != oldWidget.total) {
      final clamped =
          _clampDuration(_displayedProgressNotifier.value, widget.total);
      _displayedProgressNotifier.value = clamped;
      if (_overlayProgressNotifier.value != clamped) {
        _overlayProgressNotifier.setValueSilently(clamped);
        _scheduleOverlayProgressNotify();
      }
    }
    if (oldWidget.valueIndicatorOffset != widget.valueIndicatorOffset ||
        oldWidget.valueIndicatorBuilder != widget.valueIndicatorBuilder ||
        oldWidget.total != widget.total) {
      _scheduleOverlayProgressNotify();
    }

    _syncLabelTextNotifiers(_resolvedTimeLabelLocation, notify: true);
  }

  @override
  void dispose() {
    _displayedProgressNotifier.dispose();
    _overlayProgressNotifier.dispose();
    _leftLabelTextNotifier.dispose();
    _rightLabelTextNotifier.dispose();
    _indicatorAnimation.dispose();
    _indicatorAnimationController.dispose();
    _glowAnimation.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Widget _buildDefaultLabelWidget(_ProgressValueNotifier<String> notifier) {
    return ExcludeSemantics(
      child: ValueListenableBuilder<String>(
        valueListenable: notifier,
        builder: (context, text, _) {
          return Text(
            text,
            textDirection: TextDirection.ltr,
          );
        },
      ),
    );
  }

  void _syncLabelTextNotifiers(
    TimeLabelLocation location, {
    required bool notify,
  }) {
    final displayed = _displayedProgressNotifier.value;
    final total = widget.total.isNegative ? Duration.zero : widget.total;
    final String? leftText;
    final String? rightText;
    switch (location) {
      case TimeLabelLocation.above:
      case TimeLabelLocation.below:
      case TimeLabelLocation.sides:
        leftText = ProgressBar.formatDuration(displayed);
        rightText = ProgressBar.formatDuration(total);
      case TimeLabelLocation.left:
        leftText =
            '${ProgressBar.formatDuration(displayed)} / ${ProgressBar.formatDuration(total)}';
        rightText = null;
      case TimeLabelLocation.right:
        leftText = null;
        rightText =
            '${ProgressBar.formatDuration(displayed)} / ${ProgressBar.formatDuration(total)}';
      case TimeLabelLocation.none:
        leftText = null;
        rightText = null;
    }
    if (leftText != null) {
      if (notify) {
        _leftLabelTextNotifier.value = leftText;
      } else {
        _leftLabelTextNotifier.setValueSilently(leftText);
      }
    }
    if (rightText != null) {
      if (notify) {
        _rightLabelTextNotifier.value = rightText;
      } else {
        _rightLabelTextNotifier.setValueSilently(rightText);
      }
    }
  }

  void _performSemanticAction(void Function(_RenderProgressBar) action) {
    final renderContext = _renderObjectContext;
    if (!mounted || renderContext == null || !renderContext.mounted) return;
    final renderObject = renderContext.findRenderObject();
    if (renderObject is _RenderProgressBar) {
      action(renderObject);
    }
  }

  void _handleDraggingChanged(bool isDragging) {
    if (!mounted) return;
    _updateInteractionState(dragging: isDragging);
  }

  void _handleHoverHighlight(bool isHovered) {
    if (!mounted) return;
    _updateInteractionState(hovered: isHovered);
  }

  void _handleFocusChange(bool isFocused) {
    if (!mounted) return;
    _updateInteractionState(focused: isFocused);
  }

  void _handleDisplayedProgressChanged(Duration displayedProgress) {
    if (!mounted) return;
    final clamped = _clampDuration(displayedProgress, widget.total);
    _displayedProgressNotifier.value = clamped;
    _overlayProgressNotifier.value = clamped;
    _syncLabelTextNotifiers(_resolvedTimeLabelLocation, notify: true);
  }

  bool _computeShouldShowIndicator({
    required bool hasOverlay,
    required ValueIndicatorShowMode showMode,
    required bool dragging,
    required bool hovered,
    required bool focused,
  }) {
    if (widget.valueIndicatorBuilder == null || !hasOverlay) {
      return false;
    }
    return switch (showMode) {
      ValueIndicatorShowMode.onDrag => dragging,
      ValueIndicatorShowMode.onActive => dragging || hovered || focused,
      ValueIndicatorShowMode.always => true,
    };
  }

  void _syncOverlayPortal({bool allowShowHide = true}) {
    final shouldShow = _computeShouldShowIndicator(
      hasOverlay: _hasOverlay,
      showMode: _resolvedValueIndicatorShowMode,
      dragging: _dragging,
      hovered: _hovered,
      focused: _focused,
    );
    if (shouldShow) {
      if (allowShowHide && !_overlayPortalController.isShowing) {
        _overlayPortalController.show();
      }
      if (_indicatorAnimationController.status != AnimationStatus.forward &&
          _indicatorAnimationController.status != AnimationStatus.completed) {
        _indicatorAnimationController.forward();
      }
    } else {
      if (_indicatorAnimationController.status != AnimationStatus.reverse &&
          _indicatorAnimationController.status != AnimationStatus.dismissed) {
        _indicatorAnimationController.reverse();
      } else if (allowShowHide &&
          _indicatorAnimationController.status == AnimationStatus.dismissed &&
          _overlayPortalController.isShowing) {
        _overlayPortalController.hide();
      }
    }
  }

  void _scheduleOverlaySync() {
    if (_overlaySyncScheduled) return;
    _overlaySyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overlaySyncScheduled = false;
      if (!mounted) return;
      _hasOverlay = Overlay.maybeOf(context) != null;
      _syncOverlayPortal(allowShowHide: true);
    });
  }

  void _scheduleOverlayProgressNotify() {
    if (_overlayProgressNotifyScheduled ||
        !_overlayPortalController.isShowing) {
      return;
    }
    _overlayProgressNotifyScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overlayProgressNotifyScheduled = false;
      if (!mounted || !_overlayPortalController.isShowing) return;
      _overlayProgressNotifier.notifyChanged();
    });
  }

  void _updateInteractionState({bool? dragging, bool? hovered, bool? focused}) {
    final nextDragging = dragging ?? _dragging;
    final nextHovered = hovered ?? _hovered;
    final nextFocused = focused ?? _focused;

    final shouldShowGlow = nextDragging || nextHovered || nextFocused;
    final double nextAlphaScale;
    if (nextDragging || nextFocused) {
      nextAlphaScale = 1.0;
    } else if (nextHovered) {
      nextAlphaScale = 0.5;
    } else {
      // Preserve the active alpha scale while closing so a hover-only glow
      // fades out from 50% opacity instead of snapping to 100%.
      nextAlphaScale = _glowAlphaScale;
    }

    final changed = nextDragging != _dragging ||
        nextHovered != _hovered ||
        nextFocused != _focused ||
        nextAlphaScale != _glowAlphaScale;

    if (shouldShowGlow) {
      _glowController.forward();
    } else {
      _glowController.reverse();
    }

    if (changed) {
      setState(() {
        _dragging = nextDragging;
        _hovered = nextHovered;
        _focused = nextFocused;
        _glowAlphaScale = nextAlphaScale;
      });
    }

    _syncOverlayPortal(allowShowHide: true);
  }

  _ResolvedProgressBarConfig _resolveConfig(BuildContext context) {
    final theme = ProgressBarTheme.maybeOf(context);
    final resolvedProgressBarColor = widget.progressBarColor ??
        theme?.progressBarColor ??
        DefaultSelectionStyle.of(context).cursorColor ??
        ProgressBar._defaultPrimaryColor;
    final resolvedThumbColor =
        widget.thumbColor ?? theme?.thumbColor ?? resolvedProgressBarColor;
    final resolvedTimeLabelLocation = widget.timeLabelLocation ??
        theme?.timeLabelLocation ??
        TimeLabelLocation.below;
    final resolvedTimeLabelTextStyle =
        resolvedTimeLabelLocation == TimeLabelLocation.none
            ? null
            : _resolveTimeLabelTextStyle(context, theme?.timeLabelTextStyle);
    return _ResolvedProgressBarConfig(
      barHeight: widget.barHeight ?? theme?.barHeight ?? 5.0,
      baseBarColor: widget.baseBarColor ??
          theme?.baseBarColor ??
          resolvedProgressBarColor.withValues(alpha: 0.24),
      progressBarColor: resolvedProgressBarColor,
      bufferedBarColor: widget.bufferedBarColor ??
          theme?.bufferedBarColor ??
          resolvedProgressBarColor.withValues(alpha: 0.24),
      barCapShape:
          widget.barCapShape ?? theme?.barCapShape ?? BarCapShape.round,
      thumbRadius: widget.thumbRadius ?? theme?.thumbRadius ?? 10.0,
      thumbColor: resolvedThumbColor,
      thumbGlowColor: widget.thumbGlowColor ??
          theme?.thumbGlowColor ??
          resolvedThumbColor.withValues(alpha: 80 / 255),
      thumbGlowRadius: widget.thumbGlowRadius ??
          (widget.thumb != null ? 0.0 : theme?.thumbGlowRadius ?? 30.0),
      thumbCanPaintOutsideBar: widget.thumbCanPaintOutsideBar ??
          theme?.thumbCanPaintOutsideBar ??
          true,
      timeLabelLocation: resolvedTimeLabelLocation,
      timeLabelTextStyle: resolvedTimeLabelTextStyle,
      timeLabelPadding:
          widget.timeLabelPadding ?? theme?.timeLabelPadding ?? 0.0,
      valueIndicatorShowMode: widget.valueIndicatorShowMode ??
          theme?.valueIndicatorShowMode ??
          ValueIndicatorShowMode.onDrag,
      valueIndicatorOffset: widget.valueIndicatorOffset ??
          theme?.valueIndicatorOffset ??
          const Offset(0, -8),
      minInteractiveHeight:
          widget.minInteractiveHeight ?? theme?.minInteractiveHeight ?? 0.0,
    );
  }

  TextStyle? _resolveTimeLabelTextStyle(
    BuildContext context,
    TextStyle? themeStyle,
  ) {
    final boldText = MediaQuery.boldTextOf(context);
    if (themeStyle == null && widget.timeLabelTextStyle == null && !boldText) {
      return null;
    }
    TextStyle effectiveStyle = DefaultTextStyle.of(context).style;
    if (themeStyle != null) {
      effectiveStyle =
          themeStyle.inherit ? effectiveStyle.merge(themeStyle) : themeStyle;
    }
    if (widget.timeLabelTextStyle != null) {
      effectiveStyle = widget.timeLabelTextStyle!.inherit
          ? effectiveStyle.merge(widget.timeLabelTextStyle)
          : widget.timeLabelTextStyle!;
    }
    if (boldText) {
      effectiveStyle = effectiveStyle.merge(
        const TextStyle(fontWeight: FontWeight.bold),
      );
    }
    return effectiveStyle;
  }

  Widget _wrapWithLabelStyle(TextStyle? labelStyle, Widget child) {
    if (labelStyle == null) {
      return child;
    }
    return DefaultTextStyle.merge(
      style: labelStyle,
      child: child,
    );
  }

  Widget _buildCustomLabel({
    required TimeLabelBuilder builder,
    required TimeLabelLocation location,
    required bool isLeft,
  }) {
    return ListenableBuilder(
      listenable: _displayedProgressNotifier,
      builder: (context, _) {
        final displayedProgress = _displayedProgressNotifier.value;
        final clampedTotal =
            widget.total.isNegative ? Duration.zero : widget.total;
        final String defaultText;
        switch (location) {
          case TimeLabelLocation.above:
          case TimeLabelLocation.below:
          case TimeLabelLocation.sides:
            defaultText = isLeft
                ? ProgressBar.formatDuration(displayedProgress)
                : ProgressBar.formatDuration(clampedTotal);
          case TimeLabelLocation.left:
          case TimeLabelLocation.right:
            defaultText =
                '${ProgressBar.formatDuration(displayedProgress)} / ${ProgressBar.formatDuration(clampedTotal)}';
          case TimeLabelLocation.none:
            defaultText = '';
        }
        return builder(
          context,
          TimeLabelDetails(
            progress: displayedProgress,
            total: clampedTotal,
            text: defaultText,
            location: location,
          ),
        );
      },
    );
  }

  Widget? _buildLeftLabel(_ResolvedProgressBarConfig config) {
    switch (config.timeLabelLocation) {
      case TimeLabelLocation.above:
      case TimeLabelLocation.below:
      case TimeLabelLocation.sides:
      case TimeLabelLocation.left:
        final child = widget.leftTimeLabelBuilder != null
            ? _buildCustomLabel(
                builder: widget.leftTimeLabelBuilder!,
                location: config.timeLabelLocation,
                isLeft: true,
              )
            : _defaultLeftLabelWidget;
        return _wrapWithLabelStyle(config.timeLabelTextStyle, child);
      case TimeLabelLocation.right:
      case TimeLabelLocation.none:
        return null;
    }
  }

  Widget? _buildRightLabel(_ResolvedProgressBarConfig config) {
    switch (config.timeLabelLocation) {
      case TimeLabelLocation.above:
      case TimeLabelLocation.below:
      case TimeLabelLocation.sides:
      case TimeLabelLocation.right:
        final child = widget.rightTimeLabelBuilder != null
            ? _buildCustomLabel(
                builder: widget.rightTimeLabelBuilder!,
                location: config.timeLabelLocation,
                isLeft: false,
              )
            : _defaultRightLabelWidget;
        return _wrapWithLabelStyle(config.timeLabelTextStyle, child);
      case TimeLabelLocation.left:
      case TimeLabelLocation.none:
        return null;
    }
  }

  Widget _buildValueIndicatorOverlay(BuildContext context) {
    final builder = widget.valueIndicatorBuilder;
    if (builder == null) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: 0,
      top: 0,
      child: IgnorePointer(
        child: CompositedTransformFollower(
          link: _thumbLayerLink,
          showWhenUnlinked: false,
          targetAnchor: Alignment.topCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: _resolvedValueIndicatorOffset,
          child: FadeTransition(
            opacity: _indicatorAnimation,
            child: ListenableBuilder(
              listenable: _overlayProgressNotifier,
              builder: (context, _) {
                final displayedProgress = _overlayProgressNotifier.value;
                final clampedTotal =
                    widget.total.isNegative ? Duration.zero : widget.total;
                return builder(
                  context,
                  ValueIndicatorDetails(
                    progress: displayedProgress,
                    total: clampedTotal,
                    text: ProgressBar.formatDuration(displayedProgress),
                    isDragging: _dragging,
                    isHovered: _hovered,
                    isFocused: _focused,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _resolveConfig(context);
    _resolvedTimeLabelLocation = config.timeLabelLocation;
    _resolvedValueIndicatorShowMode = config.valueIndicatorShowMode;
    _resolvedValueIndicatorOffset = config.valueIndicatorOffset;
    _hasOverlay = Overlay.maybeOf(context) != null;

    final hasValueIndicator =
        widget.valueIndicatorBuilder != null && _hasOverlay;
    final shouldShow = _computeShouldShowIndicator(
      hasOverlay: _hasOverlay,
      showMode: config.valueIndicatorShowMode,
      dragging: _dragging,
      hovered: _hovered,
      focused: _focused,
    );
    if (hasValueIndicator &&
        ((shouldShow &&
                (!_overlayPortalController.isShowing ||
                    _indicatorAnimationController.status ==
                        AnimationStatus.dismissed ||
                    _indicatorAnimationController.status ==
                        AnimationStatus.reverse)) ||
            (!shouldShow && _overlayPortalController.isShowing))) {
      _scheduleOverlaySync();
    }

    final leftLabelChild = _buildLeftLabel(config);
    final rightLabelChild = _buildRightLabel(config);
    final isInteractive = _isInteractive;

    Widget barWidget = Builder(
      builder: (renderContext) {
        _renderObjectContext = renderContext;
        return _ProgressBarRenderObjectWidget(
          progress: widget.progress,
          total: widget.total,
          buffered: widget.buffered ?? Duration.zero,
          interactive: isInteractive,
          onSeek: widget.onSeek,
          onDragStart: widget.onDragStart,
          onDragUpdate: widget.onDragUpdate,
          onDragEnd: widget.onDragEnd,
          onDraggingChanged: _handleDraggingChanged,
          onDisplayedProgressChanged: _handleDisplayedProgressChanged,
          glowAnimation: _glowAnimation,
          glowAlphaScale: _glowAlphaScale,
          thumbLayerLink: hasValueIndicator ? _thumbLayerLink : null,
          config: config,
          thumbChild: widget.thumb,
          leftLabelChild: leftLabelChild,
          rightLabelChild: rightLabelChild,
        );
      },
    );

    if (hasValueIndicator) {
      barWidget = OverlayPortal(
        controller: _overlayPortalController,
        overlayChildBuilder: _buildValueIndicatorOverlay,
        child: barWidget,
      );
    }

    return Actions(
      actions: _actions,
      child: Shortcuts(
        shortcuts: _shortcuts,
        child: Focus(
          focusNode: widget.focusNode,
          autofocus: isInteractive && widget.autofocus,
          canRequestFocus: isInteractive,
          skipTraversal: !isInteractive,
          onFocusChange: isInteractive ? _handleFocusChange : null,
          child: MouseRegion(
            cursor:
                isInteractive ? SystemMouseCursors.click : MouseCursor.defer,
            onEnter: isInteractive ? (_) => _handleHoverHighlight(true) : null,
            onExit: isInteractive ? (_) => _handleHoverHighlight(false) : null,
            child: barWidget,
          ),
        ),
      ),
    );
  }
}

enum _ProgressBarSlot {
  thumb,
  leftLabel,
  rightLabel,
}

class _ProgressBarRenderObjectWidget
    extends SlottedMultiChildRenderObjectWidget<_ProgressBarSlot, RenderBox> {
  const _ProgressBarRenderObjectWidget({
    required this.progress,
    required this.total,
    required this.buffered,
    required this.interactive,
    required this.onSeek,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDraggingChanged,
    required this.onDisplayedProgressChanged,
    required this.glowAnimation,
    required this.glowAlphaScale,
    required this.thumbLayerLink,
    required this.config,
    required this.thumbChild,
    required this.leftLabelChild,
    required this.rightLabelChild,
  });

  final Duration progress;
  final Duration total;
  final Duration buffered;
  final bool interactive;
  final ValueChanged<Duration>? onSeek;
  final ThumbDragStartCallback? onDragStart;
  final ThumbDragUpdateCallback? onDragUpdate;
  final VoidCallback? onDragEnd;
  final ValueChanged<bool> onDraggingChanged;
  final ValueChanged<Duration> onDisplayedProgressChanged;
  final Animation<double> glowAnimation;
  final double glowAlphaScale;
  final LayerLink? thumbLayerLink;
  final _ResolvedProgressBarConfig config;
  final Widget? thumbChild;
  final Widget? leftLabelChild;
  final Widget? rightLabelChild;

  @override
  Iterable<_ProgressBarSlot> get slots => _ProgressBarSlot.values;

  @override
  Widget? childForSlot(_ProgressBarSlot slot) {
    switch (slot) {
      case _ProgressBarSlot.thumb:
        return thumbChild;
      case _ProgressBarSlot.leftLabel:
        return leftLabelChild;
      case _ProgressBarSlot.rightLabel:
        return rightLabelChild;
    }
  }

  @override
  _RenderProgressBar createRenderObject(BuildContext context) {
    return _RenderProgressBar(
      progress: progress,
      total: total,
      buffered: buffered,
      interactive: interactive,
      onSeek: onSeek,
      onDragStart: onDragStart,
      onDragUpdate: onDragUpdate,
      onDragEnd: onDragEnd,
      onDraggingChanged: onDraggingChanged,
      onDisplayedProgressChanged: onDisplayedProgressChanged,
      glowAnimation: glowAnimation,
      glowAlphaScale: glowAlphaScale,
      thumbLayerLink: thumbLayerLink,
      barHeight: config.barHeight,
      baseBarColor: config.baseBarColor,
      progressBarColor: config.progressBarColor,
      bufferedBarColor: config.bufferedBarColor,
      barCapShape: config.barCapShape,
      thumbRadius: config.thumbRadius,
      thumbColor: config.thumbColor,
      thumbGlowColor: config.thumbGlowColor,
      thumbGlowRadius: config.thumbGlowRadius,
      thumbCanPaintOutsideBar: config.thumbCanPaintOutsideBar,
      timeLabelLocation: config.timeLabelLocation,
      timeLabelPadding: config.timeLabelPadding,
      minInteractiveHeight: config.minInteractiveHeight,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderProgressBar renderObject,
  ) {
    renderObject
      ..interactive = interactive
      ..progress = progress
      ..total = total
      ..buffered = buffered
      ..onSeek = onSeek
      ..onDragStart = onDragStart
      ..onDragUpdate = onDragUpdate
      ..onDragEnd = onDragEnd
      ..onDraggingChanged = onDraggingChanged
      ..onDisplayedProgressChanged = onDisplayedProgressChanged
      ..glowAnimation = glowAnimation
      ..glowAlphaScale = glowAlphaScale
      ..thumbLayerLink = thumbLayerLink
      ..barHeight = config.barHeight
      ..baseBarColor = config.baseBarColor
      ..progressBarColor = config.progressBarColor
      ..bufferedBarColor = config.bufferedBarColor
      ..barCapShape = config.barCapShape
      ..thumbRadius = config.thumbRadius
      ..thumbColor = config.thumbColor
      ..thumbGlowColor = config.thumbGlowColor
      ..thumbGlowRadius = config.thumbGlowRadius
      ..thumbCanPaintOutsideBar = config.thumbCanPaintOutsideBar
      ..timeLabelLocation = config.timeLabelLocation
      ..timeLabelPadding = config.timeLabelPadding
      ..minInteractiveHeight = config.minInteractiveHeight;
  }
}

// Handles all gestures so that it will always win a the gesture arena.
// Without doing this, if you used this widget in a swipable tab layout,
// you would cause a swipe rather than a drag when trying to move the thumb.
class _EagerHorizontalDragGestureRecognizer
    extends HorizontalDragGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => '_EagerHorizontalDragGestureRecognizer';
}

class _ProgressBarGeometry {
  const _ProgressBarGeometry({
    required this.barOrigin,
    required this.barSize,
    required this.thumbSize,
    required this.leftLabelOrigin,
    required this.rightLabelOrigin,
  });

  final Offset barOrigin;
  final Size barSize;
  final Size thumbSize;
  final Offset leftLabelOrigin;
  final Offset rightLabelOrigin;
}

class _ThumbLayout {
  const _ThumbLayout({
    required this.thumbLocalCenter,
    required this.thumbTopLeft,
  });

  final Offset thumbLocalCenter;
  final Offset thumbTopLeft;
}

class _RenderProgressBar extends RenderBox
    with SlottedContainerRenderObjectMixin<_ProgressBarSlot, RenderBox> {
  _RenderProgressBar({
    required Duration progress,
    required Duration total,
    required Duration buffered,
    required bool interactive,
    ValueChanged<Duration>? onSeek,
    ThumbDragStartCallback? onDragStart,
    ThumbDragUpdateCallback? onDragUpdate,
    VoidCallback? onDragEnd,
    ValueChanged<bool>? onDraggingChanged,
    ValueChanged<Duration>? onDisplayedProgressChanged,
    required Animation<double> glowAnimation,
    required double glowAlphaScale,
    required LayerLink? thumbLayerLink,
    required double barHeight,
    required Color baseBarColor,
    required Color progressBarColor,
    required Color bufferedBarColor,
    required BarCapShape barCapShape,
    required double thumbRadius,
    required Color thumbColor,
    required Color thumbGlowColor,
    required double thumbGlowRadius,
    required bool thumbCanPaintOutsideBar,
    required TimeLabelLocation timeLabelLocation,
    required double timeLabelPadding,
    required double minInteractiveHeight,
  })  : _total = total.isNegative ? Duration.zero : total,
        _interactive = interactive,
        _onSeek = onSeek,
        _onDragStartUserCallback = onDragStart,
        _onDragUpdateUserCallback = onDragUpdate,
        _onDragEndUserCallback = onDragEnd,
        _onDraggingChanged = onDraggingChanged,
        _onDisplayedProgressChanged = onDisplayedProgressChanged,
        _glowAnimation = glowAnimation,
        _glowAlphaScale = glowAlphaScale,
        _thumbLayerLink = thumbLayerLink,
        _barHeight = barHeight,
        _baseBarColor = baseBarColor,
        _progressBarColor = progressBarColor,
        _bufferedBarColor = bufferedBarColor,
        _barCapShape = barCapShape,
        _thumbRadius = thumbRadius,
        _thumbColor = thumbColor,
        _thumbGlowColor = thumbGlowColor,
        _thumbGlowRadius = thumbGlowRadius,
        _thumbCanPaintOutsideBar = thumbCanPaintOutsideBar,
        _timeLabelLocation = timeLabelLocation,
        _timeLabelPadding = timeLabelPadding,
        _minInteractiveHeight = minInteractiveHeight {
    _buffered = _clampDuration(buffered);
    _drag = _EagerHorizontalDragGestureRecognizer()
      ..onStart = _onDragStart
      ..onUpdate = _onDragUpdate
      ..onEnd = _onDragEnd
      ..onCancel = _finishDrag;
    _progress = _clampDuration(progress);
    _thumbValue = _proportionOfTotal(_progress);
  }

  RenderBox? get _thumbChild => childForSlot(_ProgressBarSlot.thumb);
  RenderBox? get _leftLabelChild => childForSlot(_ProgressBarSlot.leftLabel);
  RenderBox? get _rightLabelChild => childForSlot(_ProgressBarSlot.rightLabel);

  final LayerHandle<LeaderLayer> _leaderLayerHandle =
      LayerHandle<LeaderLayer>();
  Offset _thumbChildOffset = Offset.zero;

  // This is the gesture recognizer used to move the thumb.
  _EagerHorizontalDragGestureRecognizer? _drag;

  // This is a value between 0.0 and 1.0 used to indicate the position on
  // the bar.
  late double _thumbValue;

  // The thumb can move for two reasons. One is that the [progress] changed.
  // The other is that the user is dragging the thumb. This variable keeps
  // track of that so that while the user is dragging the thumb at the same
  // time as a [progress] update there won't be a conflict.
  bool _userIsDraggingThumb = false;

  bool get interactive => _interactive;
  bool _interactive;
  set interactive(bool value) {
    if (_interactive == value) return;
    _interactive = value;
    if (!_interactive && _userIsDraggingThumb) {
      _userIsDraggingThumb = false;
      markNeedsPaint();
    }
    markNeedsSemanticsUpdate();
  }

  ValueChanged<bool>? _onDraggingChanged;
  set onDraggingChanged(ValueChanged<bool>? value) {
    _onDraggingChanged = value;
  }

  ValueChanged<Duration>? _onDisplayedProgressChanged;
  set onDisplayedProgressChanged(ValueChanged<Duration>? value) {
    _onDisplayedProgressChanged = value;
  }

  Animation<double> get glowAnimation => _glowAnimation;
  Animation<double> _glowAnimation;
  set glowAnimation(Animation<double> value) {
    if (_glowAnimation == value) return;
    if (attached) {
      _glowAnimation.removeListener(markNeedsPaint);
    }
    _glowAnimation = value;
    if (attached) {
      _glowAnimation.addListener(markNeedsPaint);
    }
    markNeedsPaint();
  }

  double get glowAlphaScale => _glowAlphaScale;
  double _glowAlphaScale;
  set glowAlphaScale(double value) {
    if (_glowAlphaScale == value) return;
    _glowAlphaScale = value;
    if (_glowAnimation.value > 0.0) {
      markNeedsPaint();
    }
  }

  LayerLink? get thumbLayerLink => _thumbLayerLink;
  LayerLink? _thumbLayerLink;
  set thumbLayerLink(LayerLink? value) {
    if (_thumbLayerLink == value) return;
    final wasNull = _thumbLayerLink == null;
    final isNull = value == null;
    _thumbLayerLink = value;
    if (wasNull != isNull) {
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => _thumbLayerLink != null;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! BoxParentData) {
      child.parentData = BoxParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _glowAnimation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _glowAnimation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _leaderLayerHandle.layer = null;
    _onDraggingChanged = null;
    _onDisplayedProgressChanged = null;
    _drag?.dispose();
    _drag = null;
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    if (!_interactive) return;
    _userIsDraggingThumb = true;
    _onDraggingChanged?.call(true);
    _updateThumbPosition(details.localPosition);
    onDragStart?.call(ThumbDragDetails(
      progress: _currentThumbDuration(),
      globalPosition: details.globalPosition,
      localPosition: details.localPosition,
    ));
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_interactive || !_userIsDraggingThumb) return;
    _updateThumbPosition(details.localPosition);
    onDragUpdate?.call(ThumbDragDetails(
      progress: _currentThumbDuration(),
      globalPosition: details.globalPosition,
      localPosition: details.localPosition,
    ));
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_interactive || !_userIsDraggingThumb) return;
    onDragEnd?.call();
    onSeek?.call(_currentThumbDuration());
    _finishDrag();
  }

  void _finishDrag() {
    final wasDragging = _userIsDraggingThumb;
    _userIsDraggingThumb = false;
    if (wasDragging) {
      _onDraggingChanged?.call(false);
    }
    markNeedsPaint();
  }

  Duration _currentThumbDuration() {
    final thumbMilliseconds = _thumbValue * total.inMilliseconds;
    return Duration(milliseconds: thumbMilliseconds.round());
  }

  void _updateThumbPosition(Offset localPosition) {
    final geometry = _computeCurrentGeometry();
    final barCapRadius = _barHeight / 2;
    final availableWidth = max(0.0, geometry.barSize.width - _barHeight);
    if (availableWidth <= 0) {
      _thumbValue = 0.0;
    } else {
      final barStart = geometry.barOrigin.dx + barCapRadius;
      final position = (localPosition.dx - barStart).clamp(0.0, availableWidth);
      _thumbValue = position / availableWidth;
    }
    _progress = _currentThumbDuration();
    _updateThumbChildOffsetForGeometry(geometry);
    _onDisplayedProgressChanged?.call(_progress);
    markNeedsPaint();
  }

  /// The play location of the media.
  ///
  /// This is used to update the thumb value and the left time label.
  Duration get progress => _progress;
  late Duration _progress;
  set progress(Duration value) {
    final clamp = _clampDuration(value);
    if (_progress == clamp) {
      return;
    }
    if (!_userIsDraggingThumb) {
      _progress = clamp;
      _thumbValue = _proportionOfTotal(clamp);
      _updateThumbChildOffsetIfSized();
    }
    markNeedsPaint();
  }

  /// The total time length of the media.
  Duration get total => _total;
  Duration _total;
  set total(Duration value) {
    final clamp = value.isNegative ? Duration.zero : value;
    if (_total == clamp) {
      return;
    }
    _total = clamp;
    _progress = _clampDuration(_progress);
    if (!_userIsDraggingThumb) {
      _thumbValue = _proportionOfTotal(_progress);
      _updateThumbChildOffsetIfSized();
    }
    markNeedsPaint();
  }

  /// The buffered length of the media when streaming.
  Duration get buffered => _buffered;
  late Duration _buffered;
  set buffered(Duration value) {
    final clamp = _clampDuration(value);
    if (_buffered == clamp) {
      return;
    }
    _buffered = clamp;
    markNeedsPaint();
  }

  Duration _clampDuration(Duration value) {
    if (value.isNegative) return Duration.zero;
    if (value.compareTo(_total) > 0) return _total;
    return value;
  }

  /// A callback for the audio duration position to where the thumb was moved.
  ValueChanged<Duration>? get onSeek => _onSeek;
  ValueChanged<Duration>? _onSeek;
  set onSeek(ValueChanged<Duration>? value) {
    if (value == _onSeek) {
      return;
    }
    _onSeek = value;
  }

  /// A callback when the thumb starts being dragged.
  ThumbDragStartCallback? get onDragStart => _onDragStartUserCallback;
  ThumbDragStartCallback? _onDragStartUserCallback;
  set onDragStart(ThumbDragStartCallback? value) {
    if (value == _onDragStartUserCallback) {
      return;
    }
    _onDragStartUserCallback = value;
  }

  /// A callback when the thumb is being dragged.
  ThumbDragUpdateCallback? get onDragUpdate => _onDragUpdateUserCallback;
  ThumbDragUpdateCallback? _onDragUpdateUserCallback;
  set onDragUpdate(ThumbDragUpdateCallback? value) {
    if (value == _onDragUpdateUserCallback) {
      return;
    }
    _onDragUpdateUserCallback = value;
  }

  /// A callback when the thumb drag is finished.
  VoidCallback? get onDragEnd => _onDragEndUserCallback;
  VoidCallback? _onDragEndUserCallback;
  set onDragEnd(VoidCallback? value) {
    if (value == _onDragEndUserCallback) {
      return;
    }
    _onDragEndUserCallback = value;
  }

  /// The vertical thickness of the bar that the thumb moves along.
  double get barHeight => _barHeight;
  double _barHeight;
  set barHeight(double value) {
    if (_barHeight == value) return;
    _barHeight = value;
    markNeedsLayout();
  }

  /// The color of the progress bar before any playing or buffering.
  Color get baseBarColor => _baseBarColor;
  Color _baseBarColor;
  set baseBarColor(Color value) {
    if (_baseBarColor == value) return;
    _baseBarColor = value;
    markNeedsPaint();
  }

  /// The color of the played portion of the progress bar.
  Color get progressBarColor => _progressBarColor;
  Color _progressBarColor;
  set progressBarColor(Color value) {
    if (_progressBarColor == value) return;
    _progressBarColor = value;
    markNeedsPaint();
  }

  /// The color of the visible buffered portion of the progress bar.
  Color get bufferedBarColor => _bufferedBarColor;
  Color _bufferedBarColor;
  set bufferedBarColor(Color value) {
    if (_bufferedBarColor == value) return;
    _bufferedBarColor = value;
    markNeedsPaint();
  }

  BarCapShape get barCapShape => _barCapShape;
  BarCapShape _barCapShape;
  set barCapShape(BarCapShape value) {
    if (_barCapShape == value) return;
    _barCapShape = value;
    markNeedsPaint();
  }

  /// The color of the moveable thumb.
  Color get thumbColor => _thumbColor;
  Color _thumbColor;
  set thumbColor(Color value) {
    if (_thumbColor == value) return;
    _thumbColor = value;
    markNeedsPaint();
  }

  /// The length of the radius for the circular thumb.
  double get thumbRadius => _thumbRadius;
  double _thumbRadius;
  set thumbRadius(double value) {
    if (_thumbRadius == value) return;
    _thumbRadius = value;
    markNeedsLayout();
  }

  /// The color of the pressed-down effect of the moveable thumb.
  Color get thumbGlowColor => _thumbGlowColor;
  Color _thumbGlowColor;
  set thumbGlowColor(Color value) {
    if (_thumbGlowColor == value) return;
    _thumbGlowColor = value;
    if (_glowAnimation.value > 0.0) markNeedsPaint();
  }

  /// The length of the radius of the pressed-down effect of the moveable thumb.
  double get thumbGlowRadius => _thumbGlowRadius;
  double _thumbGlowRadius;
  set thumbGlowRadius(double value) {
    if (_thumbGlowRadius == value) return;
    _thumbGlowRadius = value;
    if (_glowAnimation.value > 0.0) markNeedsPaint();
  }

  /// Whether the thumb will paint before the start or after the end of the bar.
  bool get thumbCanPaintOutsideBar => _thumbCanPaintOutsideBar;
  bool _thumbCanPaintOutsideBar;
  set thumbCanPaintOutsideBar(bool value) {
    if (_thumbCanPaintOutsideBar == value) return;
    _thumbCanPaintOutsideBar = value;
    markNeedsLayout();
  }

  /// The position of the duration text labels for the progress and total time.
  TimeLabelLocation get timeLabelLocation => _timeLabelLocation;
  TimeLabelLocation _timeLabelLocation;
  set timeLabelLocation(TimeLabelLocation value) {
    if (_timeLabelLocation == value) return;
    _timeLabelLocation = value;
    markNeedsLayout();
  }

  /// The extra space between the time labels and the progress bar.
  double get timeLabelPadding => _timeLabelPadding;
  double _timeLabelPadding;
  set timeLabelPadding(double value) {
    if (_timeLabelPadding == value) return;
    _timeLabelPadding = value;
    markNeedsLayout();
  }

  /// The minimum vertical hit-target height around the progress bar track.
  double get minInteractiveHeight => _minInteractiveHeight;
  double _minInteractiveHeight;
  set minInteractiveHeight(double value) {
    if (_minInteractiveHeight == value) return;
    _minInteractiveHeight = value;
    markNeedsLayout();
  }

  // The smallest that this widget would ever want to be.
  static const _minDesiredWidth = 100.0;

  @override
  double computeMinIntrinsicWidth(double height) => _minDesiredWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _minDesiredWidth;

  @override
  double computeMinIntrinsicHeight(double width) {
    final thumbHeight = _thumbChild != null
        ? _thumbChild!.getMinIntrinsicHeight(width)
        : _thumbRadius * 2;
    final leftHeight = _leftLabelChild?.getMinIntrinsicHeight(width) ?? 0.0;
    final rightHeight = _rightLabelChild?.getMinIntrinsicHeight(width) ?? 0.0;
    return _desiredHeightFor(
      thumbHeight: thumbHeight,
      leftHeight: leftHeight,
      rightHeight: rightHeight,
    );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final thumbHeight = _thumbChild != null
        ? _thumbChild!.getMaxIntrinsicHeight(width)
        : _thumbRadius * 2;
    final leftHeight = _leftLabelChild?.getMaxIntrinsicHeight(width) ?? 0.0;
    final rightHeight = _rightLabelChild?.getMaxIntrinsicHeight(width) ?? 0.0;
    return _desiredHeightFor(
      thumbHeight: thumbHeight,
      leftHeight: leftHeight,
      rightHeight: rightHeight,
    );
  }

  @override
  bool hitTestSelf(Offset position) => _interactive;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    assert(debugHandleEvent(event, entry));
    if (_interactive && event is PointerDownEvent) {
      _drag?.addPointer(event);
    }
  }

  Size _resolvedThumbSize(Size? thumbChildSize) {
    return thumbChildSize ?? Size(_thumbRadius * 2, _thumbRadius * 2);
  }

  double _desiredHeightFor({
    required double thumbHeight,
    required double leftHeight,
    required double rightHeight,
  }) {
    final visualBarHeight = max(thumbHeight, _barHeight);
    final interactiveBandHeight = max(visualBarHeight, _minInteractiveHeight);
    final halfOverhang = (interactiveBandHeight - visualBarHeight) / 2;
    switch (_timeLabelLocation) {
      case TimeLabelLocation.above:
      case TimeLabelLocation.below:
        final labelsHeight = max(leftHeight, rightHeight);
        final labelExtent = max(0.0, labelsHeight + _timeLabelPadding);
        return halfOverhang + visualBarHeight + max(halfOverhang, labelExtent);
      case TimeLabelLocation.sides:
        return max(interactiveBandHeight, max(leftHeight, rightHeight));
      case TimeLabelLocation.left:
        return max(interactiveBandHeight, leftHeight);
      case TimeLabelLocation.right:
        return max(interactiveBandHeight, rightHeight);
      case TimeLabelLocation.none:
        return interactiveBandHeight;
    }
  }

  Size _constrainDesiredSize(
    BoxConstraints constraints, {
    required Size thumbSize,
    required Size leftSize,
    required Size rightSize,
  }) {
    final desiredWidth = constraints.maxWidth;
    final desiredHeight = _desiredHeightFor(
      thumbHeight: thumbSize.height,
      leftHeight: leftSize.height,
      rightHeight: rightSize.height,
    );
    return constraints.constrain(Size(desiredWidth, desiredHeight));
  }

  _ProgressBarGeometry _computeCurrentGeometry() {
    return _computeGeometry(
      size,
      thumbSize: _resolvedThumbSize(_thumbChild?.size),
      leftSize: _leftLabelChild?.size ?? Size.zero,
      rightSize: _rightLabelChild?.size ?? Size.zero,
    );
  }

  _ProgressBarGeometry _computeGeometry(
    Size layoutSize, {
    required Size thumbSize,
    required Size leftSize,
    required Size rightSize,
  }) {
    final visualBarHeight = max(thumbSize.height, _barHeight);
    final interactiveBandHeight = max(visualBarHeight, _minInteractiveHeight);
    final halfOverhang = (interactiveBandHeight - visualBarHeight) / 2;
    final defaultSidePadding =
        _thumbCanPaintOutsideBar ? (thumbSize.width / 2) + 5.0 : 5.0;
    final sideGap = defaultSidePadding + _timeLabelPadding;

    switch (_timeLabelLocation) {
      case TimeLabelLocation.above:
        final labelsHeight = max(leftSize.height, rightSize.height);
        final labelExtent = max(0.0, labelsHeight + _timeLabelPadding);
        final desiredHeight =
            max(halfOverhang, labelExtent) + visualBarHeight + halfOverhang;
        final effectiveHeight = min(layoutSize.height, desiredHeight);
        final maxBottomPad =
            max(0.0, effectiveHeight - visualBarHeight - labelExtent);
        final idealBottomPad =
            min(halfOverhang, (effectiveHeight - visualBarHeight) / 2);
        final resolvedBottomPad = max(0.0, min(idealBottomPad, maxBottomPad));
        final resolvedBarTop = max(
          labelExtent,
          effectiveHeight - visualBarHeight - resolvedBottomPad,
        );
        final resolvedLabelsTop =
            resolvedBarTop - _timeLabelPadding - labelsHeight;
        return _ProgressBarGeometry(
          barOrigin: Offset(0.0, resolvedBarTop),
          barSize: Size(layoutSize.width, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin: Offset(
            0.0,
            resolvedLabelsTop + (labelsHeight - leftSize.height) / 2,
          ),
          rightLabelOrigin: Offset(
            max(0.0, layoutSize.width - rightSize.width),
            resolvedLabelsTop + (labelsHeight - rightSize.height) / 2,
          ),
        );
      case TimeLabelLocation.below:
        final labelsHeight = max(leftSize.height, rightSize.height);
        final labelExtent = max(0.0, labelsHeight + _timeLabelPadding);
        final desiredHeight =
            halfOverhang + visualBarHeight + max(halfOverhang, labelExtent);
        final effectiveHeight = min(layoutSize.height, desiredHeight);
        final maxTopPad =
            max(0.0, effectiveHeight - visualBarHeight - labelExtent);
        final idealTopPad =
            min(halfOverhang, (effectiveHeight - visualBarHeight) / 2);
        final resolvedTopPad = max(0.0, min(idealTopPad, maxTopPad));
        final labelDy = resolvedTopPad + visualBarHeight + _timeLabelPadding;
        return _ProgressBarGeometry(
          barOrigin: Offset(0.0, resolvedTopPad),
          barSize: Size(layoutSize.width, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin:
              Offset(0.0, labelDy + (labelsHeight - leftSize.height) / 2),
          rightLabelOrigin: Offset(
            max(0.0, layoutSize.width - rightSize.width),
            labelDy + (labelsHeight - rightSize.height) / 2,
          ),
        );
      case TimeLabelLocation.sides:
        final barDx = leftSize.width + sideGap;
        final barWidth = max(
          0.0,
          layoutSize.width - leftSize.width - rightSize.width - 2 * sideGap,
        );
        return _ProgressBarGeometry(
          barOrigin: Offset(barDx, (layoutSize.height - visualBarHeight) / 2),
          barSize: Size(barWidth, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin:
              Offset(0.0, (layoutSize.height - leftSize.height) / 2),
          rightLabelOrigin: Offset(
            max(0.0, layoutSize.width - rightSize.width),
            (layoutSize.height - rightSize.height) / 2,
          ),
        );
      case TimeLabelLocation.left:
        final barDx = leftSize.width + sideGap;
        final barWidth = max(0.0, layoutSize.width - barDx);
        return _ProgressBarGeometry(
          barOrigin: Offset(barDx, (layoutSize.height - visualBarHeight) / 2),
          barSize: Size(barWidth, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin:
              Offset(0.0, (layoutSize.height - leftSize.height) / 2),
          rightLabelOrigin: Offset.zero,
        );
      case TimeLabelLocation.right:
        final barWidth = max(0.0, layoutSize.width - rightSize.width - sideGap);
        return _ProgressBarGeometry(
          barOrigin: Offset(0.0, (layoutSize.height - visualBarHeight) / 2),
          barSize: Size(barWidth, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin: Offset.zero,
          rightLabelOrigin: Offset(
            max(0.0, layoutSize.width - rightSize.width),
            (layoutSize.height - rightSize.height) / 2,
          ),
        );
      case TimeLabelLocation.none:
        return _ProgressBarGeometry(
          barOrigin: Offset(0.0, (layoutSize.height - visualBarHeight) / 2),
          barSize: Size(layoutSize.width, visualBarHeight),
          thumbSize: thumbSize,
          leftLabelOrigin: Offset.zero,
          rightLabelOrigin: Offset.zero,
        );
    }
  }

  _ThumbLayout _computeThumbLayout(_ProgressBarGeometry geometry) {
    final barCapRadius = _barHeight / 2;
    final availableWidth = max(0.0, geometry.barSize.width - _barHeight);
    var thumbDx = _thumbValue * availableWidth + barCapRadius;
    if (!_thumbCanPaintOutsideBar) {
      final halfWidth = geometry.thumbSize.width / 2;
      if (geometry.barSize.width <= geometry.thumbSize.width) {
        thumbDx = geometry.barSize.width / 2;
      } else {
        thumbDx = thumbDx.clamp(halfWidth, geometry.barSize.width - halfWidth);
      }
    }
    final thumbLocalCenter = Offset(thumbDx, geometry.barSize.height / 2);
    final thumbCenter = geometry.barOrigin + thumbLocalCenter;
    final thumbTopLeft = Offset(
      thumbCenter.dx - geometry.thumbSize.width / 2,
      thumbCenter.dy - geometry.thumbSize.height / 2,
    );
    return _ThumbLayout(
      thumbLocalCenter: thumbLocalCenter,
      thumbTopLeft: thumbTopLeft,
    );
  }

  void _updateThumbChildOffsetIfSized() {
    if (!hasSize) return;
    _updateThumbChildOffsetForGeometry(_computeCurrentGeometry());
  }

  void _updateThumbChildOffsetForGeometry(_ProgressBarGeometry geometry) {
    final thumbLayout = _computeThumbLayout(geometry);
    _thumbChildOffset = thumbLayout.thumbTopLeft;
    final thumbChild = _thumbChild;
    if (thumbChild != null) {
      (thumbChild.parentData! as BoxParentData).offset = _thumbChildOffset;
    }
  }

  @override
  void performLayout() {
    final childConstraints = constraints.loosen();
    final thumbChild = _thumbChild;
    if (thumbChild != null) {
      thumbChild.layout(childConstraints, parentUsesSize: true);
    }
    final leftLabelChild = _leftLabelChild;
    if (leftLabelChild != null) {
      leftLabelChild.layout(childConstraints, parentUsesSize: true);
    }
    final rightLabelChild = _rightLabelChild;
    if (rightLabelChild != null) {
      rightLabelChild.layout(childConstraints, parentUsesSize: true);
    }

    final thumbSize = _resolvedThumbSize(thumbChild?.size);
    final leftSize = leftLabelChild?.size ?? Size.zero;
    final rightSize = rightLabelChild?.size ?? Size.zero;

    size = _constrainDesiredSize(
      constraints,
      thumbSize: thumbSize,
      leftSize: leftSize,
      rightSize: rightSize,
    );

    final geometry = _computeGeometry(
      size,
      thumbSize: thumbSize,
      leftSize: leftSize,
      rightSize: rightSize,
    );

    if (leftLabelChild != null) {
      (leftLabelChild.parentData! as BoxParentData).offset =
          geometry.leftLabelOrigin;
    }
    if (rightLabelChild != null) {
      (rightLabelChild.parentData! as BoxParentData).offset =
          geometry.rightLabelOrigin;
    }
    _updateThumbChildOffsetForGeometry(geometry);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childConstraints = constraints.loosen();
    final thumbChild = _thumbChild;
    final thumbSize = _resolvedThumbSize(
      thumbChild?.getDryLayout(childConstraints),
    );
    final leftSize =
        _leftLabelChild?.getDryLayout(childConstraints) ?? Size.zero;
    final rightSize =
        _rightLabelChild?.getDryLayout(childConstraints) ?? Size.zero;
    return _constrainDesiredSize(
      constraints,
      thumbSize: thumbSize,
      leftSize: leftSize,
      rightSize: rightSize,
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    if (identical(child, _thumbChild)) {
      transform.translateByDouble(
        _thumbChildOffset.dx,
        _thumbChildOffset.dy,
        0.0,
        1.0,
      );
      return;
    }
    final childParentData = child.parentData! as BoxParentData;
    transform.translateByDouble(
      childParentData.offset.dx,
      childParentData.offset.dy,
      0.0,
      1.0,
    );
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final geometry = _computeCurrentGeometry();
    final thumbLayout = _computeThumbLayout(geometry);
    _thumbChildOffset = thumbLayout.thumbTopLeft;
    if (_thumbChild != null) {
      (_thumbChild!.parentData! as BoxParentData).offset =
          thumbLayout.thumbTopLeft;
    }

    final canvas = context.canvas;
    canvas.save();
    canvas.translate(
      offset.dx + geometry.barOrigin.dx,
      offset.dy + geometry.barOrigin.dy,
    );
    _drawBaseBar(canvas, geometry.barSize);
    _drawBufferedBar(canvas, geometry.barSize);
    _drawCurrentProgressBar(canvas, geometry.barSize);
    _drawThumbGlow(canvas, thumbLayout.thumbLocalCenter);
    if (_thumbChild == null) {
      _drawDefaultThumb(canvas, thumbLayout.thumbLocalCenter);
    }
    canvas.restore();

    if (_leftLabelChild != null) {
      context.paintChild(_leftLabelChild!, offset + geometry.leftLabelOrigin);
    }
    if (_rightLabelChild != null) {
      context.paintChild(_rightLabelChild!, offset + geometry.rightLabelOrigin);
    }

    if (_thumbLayerLink != null) {
      _thumbLayerLink!.leaderSize = geometry.thumbSize;
      final leaderOffset = offset + thumbLayout.thumbTopLeft;
      if (_leaderLayerHandle.layer == null) {
        _leaderLayerHandle.layer = LeaderLayer(
          link: _thumbLayerLink!,
          offset: leaderOffset,
        );
      } else {
        _leaderLayerHandle.layer!
          ..link = _thumbLayerLink!
          ..offset = leaderOffset;
      }
      context.pushLayer(
        _leaderLayerHandle.layer!,
        (PaintingContext childContext, Offset childOffset) {
          if (_thumbChild != null) {
            childContext.paintChild(_thumbChild!, childOffset);
          }
        },
        Offset.zero,
      );
    } else {
      _leaderLayerHandle.layer = null;
      if (_thumbChild != null) {
        context.paintChild(_thumbChild!, offset + thumbLayout.thumbTopLeft);
      }
    }
  }

  void _drawBaseBar(Canvas canvas, Size localSize) {
    _drawBar(
      canvas: canvas,
      availableSize: localSize,
      widthProportion: 1.0,
      color: baseBarColor,
    );
  }

  void _drawBufferedBar(Canvas canvas, Size localSize) {
    _drawBar(
      canvas: canvas,
      availableSize: localSize,
      widthProportion: _proportionOfTotal(_buffered),
      color: bufferedBarColor,
    );
  }

  void _drawCurrentProgressBar(Canvas canvas, Size localSize) {
    _drawBar(
      canvas: canvas,
      availableSize: localSize,
      widthProportion: _proportionOfTotal(_progress),
      color: progressBarColor,
    );
  }

  void _drawBar({
    required Canvas canvas,
    required Size availableSize,
    required double widthProportion,
    required Color color,
  }) {
    final strokeCap = (_barCapShape == BarCapShape.round)
        ? StrokeCap.round
        : StrokeCap.square;
    final baseBarPaint = Paint()
      ..color = color
      ..strokeCap = strokeCap
      ..strokeWidth = _barHeight;
    final capRadius = _barHeight / 2;
    final adjustedWidth = max(0.0, availableSize.width - _barHeight);
    final dx = widthProportion * adjustedWidth + capRadius;
    final startPoint = Offset(capRadius, availableSize.height / 2);
    final endPoint = Offset(dx, availableSize.height / 2);
    canvas.drawLine(startPoint, endPoint, baseBarPaint);
  }

  void _drawThumbGlow(Canvas canvas, Offset center) {
    final glowProgress = _glowAnimation.value;
    if (glowProgress > 0.0 && _thumbGlowRadius > 0.0) {
      final effectiveAlpha = thumbGlowColor.a * _glowAlphaScale * glowProgress;
      final thumbGlowPaint = Paint()
        ..color = thumbGlowColor.withValues(alpha: effectiveAlpha);
      canvas.drawCircle(center, thumbGlowRadius * glowProgress, thumbGlowPaint);
    }
  }

  void _drawDefaultThumb(Canvas canvas, Offset center) {
    final thumbPaint = Paint()..color = thumbColor;
    canvas.drawCircle(center, thumbRadius, thumbPaint);
  }

  double _proportionOfTotal(Duration duration) {
    if (total.inMilliseconds == 0) {
      return 0.0;
    }
    return (duration.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);

    // description
    config.textDirection = TextDirection.ltr;
    config.label = 'Progress bar';
    config.value = '${(_thumbValue * 100).round()}%';

    if (_interactive) {
      // increase action
      config.onIncrease = increaseAction;
      final increased = _thumbValue + _semanticActionUnit;
      config.increasedValue = '${((increased).clamp(0.0, 1.0) * 100).round()}%';

      // decrease action
      config.onDecrease = decreaseAction;
      final decreased = _thumbValue - _semanticActionUnit;
      config.decreasedValue = '${((decreased).clamp(0.0, 1.0) * 100).round()}%';
    }
  }

  // This is how much to move the thumb if the move is triggered by a
  // semantic action rather than a touch event.
  static const double _semanticActionUnit = 0.05;

  void increaseAction() {
    if (!_interactive) return;
    final newValue = _thumbValue + _semanticActionUnit;
    _thumbValue = newValue.clamp(0.0, 1.0);
    _progress = _currentThumbDuration();
    _updateThumbChildOffsetIfSized();
    _onDisplayedProgressChanged?.call(_progress);
    onSeek?.call(_progress);
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  void decreaseAction() {
    if (!_interactive) return;
    final newValue = _thumbValue - _semanticActionUnit;
    _thumbValue = newValue.clamp(0.0, 1.0);
    _progress = _currentThumbDuration();
    _updateThumbChildOffsetIfSized();
    _onDisplayedProgressChanged?.call(_progress);
    onSeek?.call(_progress);
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }
}

class _ResolvedProgressBarConfig {
  const _ResolvedProgressBarConfig({
    required this.barHeight,
    required this.baseBarColor,
    required this.progressBarColor,
    required this.bufferedBarColor,
    required this.barCapShape,
    required this.thumbRadius,
    required this.thumbColor,
    required this.thumbGlowColor,
    required this.thumbGlowRadius,
    required this.thumbCanPaintOutsideBar,
    required this.timeLabelLocation,
    required this.timeLabelTextStyle,
    required this.timeLabelPadding,
    required this.valueIndicatorShowMode,
    required this.valueIndicatorOffset,
    required this.minInteractiveHeight,
  });

  final double barHeight;
  final Color baseBarColor;
  final Color progressBarColor;
  final Color bufferedBarColor;
  final BarCapShape barCapShape;
  final double thumbRadius;
  final Color thumbColor;
  final Color thumbGlowColor;
  final double thumbGlowRadius;
  final bool thumbCanPaintOutsideBar;
  final TimeLabelLocation timeLabelLocation;
  final TextStyle? timeLabelTextStyle;
  final double timeLabelPadding;
  final ValueIndicatorShowMode valueIndicatorShowMode;
  final Offset valueIndicatorOffset;
  final double minInteractiveHeight;
}
