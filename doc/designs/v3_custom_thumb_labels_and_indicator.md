# v3.0.0 Implementation Design: Custom Thumb, Widget Time Labels, Combined Left/Right Labels & Value Indicator

## 1. Context & Goals

Building on the v3.0.0 Material decoupling and theming foundation ([`v3_theming_and_decoupling.md`](v3_theming_and_decoupling.md)), this design extends `ProgressBar` with four customization capabilities while simplifying the label API and preserving high-frequency playback/scrubbing performance:

1. **Custom thumb widget (`Widget? thumb`)**: Let consumers supply any Flutter widget as the thumb (images, SVGs, icons, bordered circles, tall vertical playheads, animated widgets) without rewriting `ProgressBar` in a `Stack` or sacrificing drag performance.
2. **Custom time label widgets (`leftTimeLabelBuilder` & `rightTimeLabelBuilder`)**: Let consumers render arbitrary widgets (`Text`, `Text.rich`, custom formatting, remaining time, swapped left/right positions, verse/chapter labels, pill badges) that stay live-updated while scrubbing, while unifying default labels onto the same widget pipeline.
3. **Combined inline label locations (`TimeLabelLocation.left` and `TimeLabelLocation.right`)**: Support single combined labels (e.g., `-------O------- 0:03 / 3:13` or `0:03 / 3:13 -------O-------`) alongside `above`, `below`, `sides`, and `none`.
4. **Value indicator (`valueIndicatorBuilder`)**: Let consumers display a floating widget above the thumb (e.g., scrubbed timestamp, percentage, verse number, or video preview) using `OverlayPortal` + `LayerLink` + `CompositedTransformFollower` with zero layout shift and compositor-driven tracking.
5. **Remove `TimeLabelType`**: Now that `rightTimeLabelBuilder` + `ProgressBar.formatDuration` make remaining-time labels a 1-liner (`Text('-${ProgressBar.formatDuration(details.remaining)}')`), remove the `TimeLabelType` enum and `timeLabelType` property from `ProgressBar` and `ProgressBarThemeData` (superseding its inclusion in [`v3_theming_and_decoupling.md`](v3_theming_and_decoupling.md)).

### Architectural Goals & Performance Invariants
- **Zero Material/Cupertino dependency**: Use only `package:flutter/widgets.dart`, `rendering.dart`, `foundation.dart`, `gestures.dart`, and `services.dart`.
- **Single `RenderBox` with `isRepaintBoundary => true`**: Upgrade `_RenderProgressBar` from `LeafRenderObjectWidget` to `SlottedMultiChildRenderObjectWidget` (no `Stack`, `Row`, `Column`, or `LayoutBuilder`).
- **Zero overhead for unused features**:
  - When `thumb == null`, no thumb `Element`/`RenderBox` is created; `_RenderProgressBar` paints the default circle directly on `Canvas`.
  - When `timeLabelLocation == TimeLabelLocation.none`, no label children are created.
  - When `valueIndicatorBuilder == null`, no `OverlayPortal` is shown, no `LeaderLayer` is pushed, and `alwaysNeedsCompositing` stays `false`.
- **Zero layout passes during dragging or normal playback**: Moving the thumb never calls `markNeedsLayout()`.
- **Net improvement over current default label painting**: Today `_RenderProgressBar` constructs and lays out fresh `TextPainter`s on every single `paint()` frame (60–120x/sec during glow animations or dragging). Moving default labels to `Text` widgets driven by string-deduplicated `ValueNotifier<String>`s ensures label layout only runs when the displayed string actually changes (typically once per second).
- **Value-semantic `ProgressBarThemeData`**: Following Flutter's framework conventions (`SliderThemeData`, `AppBarThemeData`, `TooltipThemeData`), keep `ProgressBarThemeData` strictly for immutable value data (`==`, `hashCode`, `lerp`). Keep `Widget` slots and builder closures on `ProgressBar` itself.

---

## 2. Package & File Structure

No new public import paths are required; all new public types live in `lib/src/progress_bar_types.dart` and are re-exported by `lib/audio_video_progress_bar.dart`:

```text
lib/
├── audio_video_progress_bar.dart   # ProgressBar (+ formatDuration), _ProgressBarState,
│                                   # _ProgressBarRenderObjectWidget, _RenderProgressBar
└── src/
    ├── progress_bar_theme.dart     # ProgressBarTheme, ProgressBarThemeData
    │                               # (- timeLabelType, + valueIndicatorShowMode, valueIndicatorOffset)
    └── progress_bar_types.dart     # TimeLabelLocation (+ left/right), - TimeLabelType,
                                    # TimeLabelDetails, TimeLabelBuilder,
                                    # ValueIndicatorShowMode, ValueIndicatorDetails,
                                    # ValueIndicatorBuilder, BarCapShape, ThumbDragDetails
```

---

## 3. Public API Design

### 3.1 New & Updated Types (`lib/src/progress_bar_types.dart`)

#### `TimeLabelLocation`
Add `left` and `right` for combined inline labels:

```dart
enum TimeLabelLocation {
  ///  | 01:23              05:00 |
  ///  | -------O---------------- |
  above,

  ///  | -------O---------------- |
  ///  | 01:23              05:00 |
  below,

  ///  | 01:23 -------O---------------- 05:00 |
  sides,

  ///  | 01:23 / 05:00 -------O---------------- |
  left,

  ///  | -------O---------------- 01:23 / 05:00 |
  right,

  ///  | -------O---------------- |
  none,
}
```

#### Remove `TimeLabelType`
Delete `enum TimeLabelType` from `lib/src/progress_bar_types.dart`.

#### Custom Time Label Types

```dart
/// Contextual data passed to [ProgressBar.leftTimeLabelBuilder] and
/// [ProgressBar.rightTimeLabelBuilder].
@immutable
class TimeLabelDetails {
  const TimeLabelDetails({
    required this.progress,
    required this.total,
    required this.text,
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
}

/// Builds a custom widget for a progress bar time label.
typedef TimeLabelBuilder = Widget Function(
  BuildContext context,
  TimeLabelDetails details,
);
```

#### Value Indicator Types

Named to match Flutter's `Slider` terminology (`valueIndicator*`) while avoiding an enum name collision with `flutter/material.dart`'s `ShowValueIndicator`:

```dart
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
}

/// Builds a floating value indicator widget anchored above the thumb.
typedef ValueIndicatorBuilder = Widget Function(
  BuildContext context,
  ValueIndicatorDetails details,
);
```

### 3.2 Changes to `ProgressBar` (`lib/audio_video_progress_bar.dart`)

Remove `timeLabelType` and add 6 nullable optional parameters + `ProgressBar.formatDuration`:

```dart
const ProgressBar({
  // ... existing parameters (minus timeLabelType) ...
  this.thumb,
  this.leftTimeLabelBuilder,
  this.rightTimeLabelBuilder,
  this.valueIndicatorBuilder,
  this.valueIndicatorShowMode,
  this.valueIndicatorOffset,
});
```

#### Static Helper: `ProgressBar.formatDuration`

```dart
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
```

This makes remaining-time labels a 1-liner for users migrating from `TimeLabelType.remainingTime`:
```dart
rightTimeLabelBuilder: (context, details) =>
    Text('-${ProgressBar.formatDuration(details.remaining)}'),
```

#### New Parameters on `ProgressBar`
- **`final Widget? thumb`**: Optional custom thumb widget.
  - When non-null, replaces the default painted circle thumb.
  - Layout height, side-label padding, and `thumbCanPaintOutsideBar` clamping automatically use `thumb`'s laid-out `Size` (`width` and `height`), cleanly supporting asymmetric shapes (tall vertical playheads, icons, images).
  - `thumbRadius` is ignored for layout/painting when `thumb != null` (do **not** assert `thumbRadius == null`, since an ancestor `ProgressBarTheme` may define `thumbRadius` globally).
  - `thumbGlowColor` / `thumbGlowRadius` still paint behind the custom thumb; pass `thumbGlowRadius: 0` to disable the circular glow.
  - **Performance tip (to document)**: Prefer passing a `const` widget or caching the widget instance across playback rebuilds so Flutter skips reconciling the thumb subtree on every playback tick.
- **`final TimeLabelBuilder? leftTimeLabelBuilder`**: Optional custom builder for the left time label.
  - Used in `above`, `below`, `sides` (default `details.text`: elapsed progress `'0:03'`) and `left` (default `details.text`: combined `'0:03 / 3:13'`).
  - Ignored in `right` and `none`.
- **`final TimeLabelBuilder? rightTimeLabelBuilder`**: Optional custom builder for the right time label.
  - Used in `above`, `below`, `sides` (default `details.text`: total duration `'3:13'`) and `right` (default `details.text`: combined `'0:03 / 3:13'`).
  - Ignored in `left` and `none`.
  - Both label builders receive `details.progress`, `details.total`, `details.remaining`, and `details.text`, making swapped positions (e.g., total on the left, progress on the right), remaining time (`-3:10`), custom separators (`00:27/04:50`), and verse/chapter labels trivial.
  - Active label slots are wrapped in `DefaultTextStyle.merge(style: resolvedTimeLabelTextStyle)` when `timeLabelTextStyle` is set on the widget or theme, so `Text(details.text)` automatically inherits `ProgressBarThemeData.timeLabelTextStyle` (matching Flutter's `AppBar` / `ListTile` pattern) without leaking into `thumb` or `valueIndicator`.
- **`final ValueIndicatorBuilder? valueIndicatorBuilder`**: Optional builder for a floating widget displayed over the thumb (e.g., scrubbed time, percentage, verse number, video preview).
  - When `null`, no indicator is rendered and no overlay/layer overhead is incurred.
- **`final ValueIndicatorShowMode? valueIndicatorShowMode`**: Controls indicator visibility. Defaults to `ProgressBarThemeData.valueIndicatorShowMode` or `ValueIndicatorShowMode.onDrag`.
- **`final Offset? valueIndicatorOffset`**: Additional offset applied to the indicator relative to the top-center of the thumb. Defaults to `ProgressBarThemeData.valueIndicatorOffset` or `const Offset(0, -8)`.

Update `ProgressBar.debugFillProperties` to remove `timeLabelType` and report the new properties (with `defaultValue: null`).

### 3.3 Changes to `ProgressBarThemeData` (`lib/src/progress_bar_theme.dart`)

- **Remove**: `timeLabelType`.
- **Add** the two value-semantic value-indicator properties:
  - `final ValueIndicatorShowMode? valueIndicatorShowMode;`
  - `final Offset? valueIndicatorOffset;`

Update `copyWith`, `merge`, `lerp` (`Offset.lerp` for `valueIndicatorOffset`; `t < 0.5 ? a : b` for `valueIndicatorShowMode`), `==`, `hashCode`, and `debugFillProperties`.

> **Note on `ProgressBarThemeData`**: `Widget? thumb`, `leftTimeLabelBuilder`, `rightTimeLabelBuilder`, and `valueIndicatorBuilder` intentionally live on `ProgressBar` rather than `ProgressBarThemeData`. Widgets lack value equality (and cannot safely share `GlobalKey`s across multiple bars), and inline builder closures always fail `==` checks in `InheritedTheme.updateShouldNotify`. Apps needing app-wide custom widget thumbs or builders should wrap `ProgressBar` in a small app-specific widget.

### 3.4 Resolution Precedence Updates

| Property | Resolution Order (highest → lowest) |
| --- | --- |
| `valueIndicatorShowMode` | `widget.valueIndicatorShowMode` → `theme.valueIndicatorShowMode` → `ValueIndicatorShowMode.onDrag` |
| `valueIndicatorOffset` | `widget.valueIndicatorOffset` → `theme.valueIndicatorOffset` → `const Offset(0, -8)` |
| `timeLabelTextStyle` | `theme.timeLabelTextStyle` merged with `widget.timeLabelTextStyle` (with `TextStyle.inherit` respected), applied via `DefaultTextStyle.merge` on label slots so Flutter's `Text` automatically handles ambient `DefaultTextStyle`, `MediaQuery.boldTextOf`, and `MediaQuery.textScalerOf` |

---

## 4. Internal Architecture

### 4.1 Slotted RenderObject (`SlottedMultiChildRenderObjectWidget`)

Replace `LeafRenderObjectWidget` with `SlottedMultiChildRenderObjectWidget<_ProgressBarSlot, RenderBox>` and mix `SlottedContainerRenderObjectMixin<_ProgressBarSlot, RenderBox>` into `_RenderProgressBar`:

```dart
enum _ProgressBarSlot {
  thumb,
  leftLabel,
  rightLabel,
}
```

Slot population by `TimeLabelLocation`:

| `TimeLabelLocation` | `leftLabel` slot | `rightLabel` slot | Default left `text` | Default right `text` |
| --- | --- | --- | --- | --- |
| `above` | active (`leftTimeLabelBuilder`) | active (`rightTimeLabelBuilder`) | `'0:03'` | `'3:13'` |
| `below` | active (`leftTimeLabelBuilder`) | active (`rightTimeLabelBuilder`) | `'0:03'` | `'3:13'` |
| `sides` | active (`leftTimeLabelBuilder`) | active (`rightTimeLabelBuilder`) | `'0:03'` | `'3:13'` |
| `left` | active (`leftTimeLabelBuilder`) | `null` | `'0:03 / 3:13'` | — |
| `right` | `null` | active (`rightTimeLabelBuilder`) | — | `'0:03 / 3:13'` |
| `none` | `null` | `null` | — | — |

`_RenderProgressBar` setup:
- Override `setupParentData(RenderObject child)` to assign `BoxParentData()` when `child.parentData is! BoxParentData`.
- Access children via `childForSlot(_ProgressBarSlot.thumb)`, `childForSlot(_ProgressBarSlot.leftLabel)`, and `childForSlot(_ProgressBarSlot.rightLabel)`.
- Keep `hitTestSelf(Offset position) => true` and override `hitTestChildren(...) => false` so `_EagerHorizontalDragGestureRecognizer` always owns horizontal drags cleanly without child widgets intercepting pointer events.
- Keep `isRepaintBoundary => true`.

### 4.2 Unified Geometry & Non-Circular Thumb Layout

Consolidate all bar, label, and thumb positioning math into a single pure helper `_computeGeometry(Size size)` inside `_RenderProgressBar` so `performLayout`, `computeDryLayout`, `paint`, and `_updateThumbPosition` share a single source of truth (resolving the existing sync comment at lines 817–820 of `lib/audio_video_progress_bar.dart`):

```dart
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
```

#### Layout Rules (`performLayout` & `computeDryLayout`)
1. **Child constraints**: Lay out each present slot child with `constraints.loosen()` (`parentUsesSize: true`). Using `loosen()` safely handles unbounded vertical constraints (e.g., inside `Column` or `ListView`).
2. **Thumb size**:
   - `_thumbChild != null` → `thumbSize = _thumbChild!.size`
   - `_thumbChild == null` → `thumbSize = Size(_thumbRadius * 2, _thumbRadius * 2)`
3. **Bar track area height**: `barAreaHeight = max(thumbSize.height, _barHeight)`.
4. **Side padding** (used for `sides`, `left`, `right`):
   - `defaultSidePadding = _thumbCanPaintOutsideBar ? (thumbSize.width / 2) + 5.0 : 5.0`
   - `sideGap = defaultSidePadding + _timeLabelPadding`
5. **Desired widget height** (across all 6 locations):
   - `above` / `below`: `barAreaHeight + max(leftSize.height, rightSize.height) + _timeLabelPadding`
   - `sides`: `max(barAreaHeight, max(leftSize.height, rightSize.height))`
   - `left`: `max(barAreaHeight, leftSize.height)`
   - `right`: `max(barAreaHeight, rightSize.height)`
   - `none`: `barAreaHeight`
6. **Bar horizontal bounds**:
   - `above` / `below` / `none`: `barDx = 0`, `barWidth = size.width`
   - `sides`: `barDx = leftSize.width + sideGap`, `barWidth = max(0.0, size.width - leftSize.width - rightSize.width - 2 * sideGap)`
   - `left`: `barDx = leftSize.width + sideGap`, `barWidth = max(0.0, size.width - barDx)`
   - `right`: `barDx = 0`, `barWidth = max(0.0, size.width - rightSize.width - sideGap)`
7. **Thumb center calculation** (computed dynamically in `paint` and `_updateThumbPosition`—zero relayout when `_thumbValue` changes!):
   - `barCapRadius = _barHeight / 2`
   - `availableWidth = max(0.0, barSize.width - _barHeight)`
   - `var thumbDx = _thumbValue * availableWidth + barCapRadius;`
   - If `!_thumbCanPaintOutsideBar`:
     - `final halfWidth = thumbSize.width / 2;`
     - If `barSize.width <= thumbSize.width`, `thumbDx = barSize.width / 2;` (prevents `.clamp` `ArgumentError` on narrow bars).
     - Else `thumbDx = thumbDx.clamp(halfWidth, barSize.width - halfWidth);`
   - `thumbCenter = Offset(barOrigin.dx + thumbDx, barOrigin.dy + barSize.height / 2)`
   - `thumbTopLeft = Offset(thumbCenter.dx - thumbSize.width / 2, thumbCenter.dy - thumbSize.height / 2)`
8. **`_updateThumbPosition(Offset localPosition)`**:
   - Uses the exact same `barOrigin.dx`, `barSize.width`, and `availableWidth` from `_computeGeometry(size)`.
   - Guards `availableWidth <= 0` (sets `_thumbValue = 0.0` instead of dividing by zero).
9. **ParentData & `applyPaintTransform`**:
   - Store label offsets in `(labelChild.parentData! as BoxParentData).offset` during `performLayout`.
   - Store `_thumbChildOffset` on `_RenderProgressBar` (updated in `performLayout` and whenever `_thumbValue` changes) and override `applyPaintTransform(RenderObject child, Matrix4 transform)` to translate by `_thumbChildOffset` for `_thumbChild` and `(child.parentData! as BoxParentData).offset` for label children.
10. **Intrinsics & Dry Layout**:
    - `computeDryLayout` uses `child.getDryLayout(constraints.loosen())` for each present slot child.
    - `computeMinIntrinsicHeight` / `computeMaxIntrinsicHeight` delegate to `child.getMinIntrinsicHeight(width)` / `child.getMaxIntrinsicHeight(width)`.

### 4.3 Paint Order & Canvas Transform Hygiene

Because `context.paintChild` and `context.pushLayer` must **never** be called while `context.canvas` has an un-popped `canvas.translate(...)`, `paint(PaintingContext context, Offset offset)` follows strict transform hygiene:

1. **Draw Canvas bars, glow, and optional default thumb**:
   ```dart
   final canvas = context.canvas;
   canvas.save();
   canvas.translate(offset.dx + geometry.barOrigin.dx, offset.dy + geometry.barOrigin.dy);
   _drawBaseBar(canvas, geometry.barSize);
   _drawBufferedBar(canvas, geometry.barSize);
   _drawCurrentProgressBar(canvas, geometry.barSize);
   _drawThumbGlow(canvas, thumbLocalCenter);
   if (_thumbChild == null) {
     _drawDefaultThumb(canvas, thumbLocalCenter);
   }
   canvas.restore(); // Canvas transform is now clean!
   ```
2. **Paint label children (clean canvas)**:
   ```dart
   if (_leftLabelChild != null) {
     context.paintChild(_leftLabelChild!, offset + geometry.leftLabelOrigin);
   }
   if (_rightLabelChild != null) {
     context.paintChild(_rightLabelChild!, offset + geometry.rightLabelOrigin);
   }
   ```
3. **Paint thumb child & optional `LeaderLayer` (clean canvas)**:
   - When `_thumbLayerLink != null` (value indicator enabled):
     - Set `_thumbLayerLink!.leaderSize = geometry.thumbSize`.
     - Push a `LeaderLayer(link: _thumbLayerLink!, offset: offset + thumbTopLeft)` via `LayerHandle<LeaderLayer> _leaderLayerHandle`:
       ```dart
       _leaderLayerHandle.layer = LeaderLayer(
         link: _thumbLayerLink!,
         offset: offset + thumbTopLeft,
       );
       context.pushLayer(
         _leaderLayerHandle.layer!,
         (PaintingContext childContext, Offset childOffset) {
           if (_thumbChild != null) {
             childContext.paintChild(_thumbChild!, childOffset);
           }
         },
         Offset.zero,
       );
       ```
   - When `_thumbLayerLink == null` (value indicator unused):
     - `_leaderLayerHandle.layer = null;`
     - `if (_thumbChild != null) context.paintChild(_thumbChild!, offset + thumbTopLeft);`
   - Override `bool get alwaysNeedsCompositing => _thumbLayerLink != null;` and call `markNeedsCompositingBitsUpdate()` if `_thumbLayerLink`'s nullability changes.
   - Clear `_leaderLayerHandle.layer = null` in `dispose()`.

### 4.4 Live Drag State & Rebuild Isolation (`_ProgressBarState`)

To update labels and the value indicator live during dragging **without** rebuilding `ProgressBar`, `_ProgressBarRenderObjectWidget`, or `widget.thumb`:

1. **`_displayedProgressNotifier` (`ValueNotifier<Duration>`)**:
   - Initialized to clamped `widget.progress`.
   - Updated in `didUpdateWidget` when `!_dragging` (or when `widget.total` changes and clamps the displayed duration).
   - Updated via a callback `onDisplayedProgressChanged` fired from `_RenderProgressBar` during `_onDragStart`, `_onDragUpdate`, `increaseAction()`, and `decreaseAction()` (fixing a minor existing gap where keyboard/semantic actions didn't update `_progress` immediately).
2. **String deduplication for default labels (`leftTimeLabelBuilder == null` / `rightTimeLabelBuilder == null`)**:
   - Maintain `_leftLabelTextNotifier` and `_rightLabelTextNotifier` (`ValueNotifier<String>`), updated whenever `_displayedProgressNotifier`, `widget.total`, or `timeLabelLocation` changes.
   - Because `ValueNotifier.value` ignores identical strings, default `Text` labels only rebuild when the formatted time text actually changes (once per second during playback or drag)—eliminating the current per-frame `TextPainter.layout()` cost!
   - For default right labels in `above` / `below` / `sides`: the string is purely `ProgressBar.formatDuration(total)`, so `_rightLabelTextNotifier` never changes during dragging or normal playback (zero rebuilds).
   - Wrap default `Text` widgets in `ExcludeSemantics` to preserve `_RenderProgressBar`'s single semantic slider node, and pass `textDirection: TextDirection.ltr` so `0:03 / 3:13` never reorders digits in RTL locales.
3. **Custom labels (`leftTimeLabelBuilder != null` / `rightTimeLabelBuilder != null`)**:
   - **Both** custom slots listen to `_displayedProgressNotifier` via `ValueListenableBuilder<Duration>`. This ensures sub-second custom formatters (milliseconds, frames, verse timestamps) **and** custom right-side labels that read `details.progress` or `details.remaining` (such as `-3:10` remaining time or swapped progress-on-right) always update live while dragging—while isolating rebuilds strictly to the tiny label slot(s).
   - Wrap active label slots in `DefaultTextStyle.merge(style: resolvedLabelStyle)` (when non-null) so both default and custom `Text` widgets inherit `timeLabelTextStyle` seamlessly.
4. **Switching `_ProgressBarState` mixin**:
   - Change `SingleTickerProviderStateMixin` to `TickerProviderStateMixin` so `_ProgressBarState` can own both `_glowController` (100ms) and `_indicatorAnimationController` (100ms fade animation for the value indicator).

### 4.5 Value Indicator (`OverlayPortal` + `CompositedTransformFollower`)

1. **Visibility & lifecycle**:
   - Maintain `final OverlayPortalController _overlayPortalController = OverlayPortalController();` and `final LayerLink _thumbLayerLink = LayerLink();`.
   - Compute `shouldShowIndicator`:
     - `false` if `widget.valueIndicatorBuilder == null` or `Overlay.maybeOf(context) == null`.
     - Otherwise based on `config.valueIndicatorShowMode`:
       - `onDrag`: `_dragging`
       - `onActive`: `_dragging || _hovered || _focused`
       - `always`: `true`
   - When `shouldShowIndicator` transitions to `true`:
     - Call `_overlayPortalController.show()` and `_indicatorAnimationController.forward()`.
     - For `ValueIndicatorShowMode.always` on initial mount (or when toggling on during `build`), schedule `_overlayPortalController.show()` in a post-frame callback (`WidgetsBinding.instance.addPostFrameCallback`) if not already showing, avoiding build-phase mutations and safely checking `mounted && Overlay.maybeOf(context) != null`.
   - When `shouldShowIndicator` transitions to `false`:
     - Call `_indicatorAnimationController.reverse()`, and in a status listener call `_overlayPortalController.hide()` when `status == AnimationStatus.dismissed` (so fade-out finishes cleanly).
2. **Overlay positioning (critical `Positioned` wrapper)**:
   - `OverlayPortal` inserts its overlay child into `Overlay`'s `_RenderTheater`, where non-`Positioned` children receive tight full-screen constraints (which would break `followerAnchor`).
   - Wrap the overlay child in `Positioned(left: 0, top: 0, child: IgnorePointer(...))`:
     ```dart
     Positioned(
       left: 0,
       top: 0,
       child: IgnorePointer(
         child: CompositedTransformFollower(
           link: _thumbLayerLink,
           showWhenUnlinked: false,
           targetAnchor: Alignment.topCenter,
           followerAnchor: Alignment.bottomCenter,
           offset: config.valueIndicatorOffset,
           child: FadeTransition(
             opacity: _indicatorAnimation,
             child: ValueListenableBuilder<Duration>(
               valueListenable: _displayedProgressNotifier,
               builder: (context, displayedProgress, _) {
                 return widget.valueIndicatorBuilder!(
                   context,
                   ValueIndicatorDetails(
                     progress: displayedProgress,
                     total: widget.total,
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
     )
     ```
   - Because `LeaderLayer` sets `link.leaderSize = thumbSize` and is positioned at `thumbTopLeft`, `targetAnchor: Alignment.topCenter` + `followerAnchor: Alignment.bottomCenter` automatically anchors the bottom-center of the indicator to the **top edge of any thumb** (circular or tall custom widget), offset by `valueIndicatorOffset` (default `Offset(0, -8)`).
   - As the user drags, the compositor moves the indicator at 60–120fps with **zero `Overlay` relayouts**; only the inner `ValueListenableBuilder` updates the indicator content.
3. **Graceful fallback without `Overlay`**:
   - If `Overlay.maybeOf(context) == null` (e.g., bare widget tests without a `WidgetsApp`/`MaterialApp`), skip wrapping in `OverlayPortal` and pass `thumbLayerLink: null` to `_RenderProgressBar` so tests never fail with `No Overlay widget found`.

---

## 5. Breaking Changes & Migration Notes (for `CHANGELOG.md`)

Since v3.0.0 is unpublished, fold these into the v3.0.0 changelog entry:
- **Breaking**: Remove `TimeLabelType` enum and `timeLabelType` from `ProgressBar` and `ProgressBarThemeData`. To display remaining time, use `rightTimeLabelBuilder`:
  ```dart
  rightTimeLabelBuilder: (context, details) =>
      Text('-${ProgressBar.formatDuration(details.remaining)}'),
  ```
- **Breaking** *(for exhaustive switches on `TimeLabelLocation`)*: Add `TimeLabelLocation.left` and `TimeLabelLocation.right` for single combined inline time labels (e.g., `0:03 / 3:13`).
- **Added**: `ProgressBar.thumb` for passing any custom `Widget` as the thumb (with automatic layout sizing for non-circular shapes).
- **Added**: `ProgressBar.leftTimeLabelBuilder`, `ProgressBar.rightTimeLabelBuilder` (`TimeLabelBuilder`, `TimeLabelDetails`), and `ProgressBar.formatDuration` for custom time label widgets and formatting with live drag updates.
- **Added**: `ProgressBar.valueIndicatorBuilder` (`ValueIndicatorBuilder`, `ValueIndicatorDetails`), `valueIndicatorShowMode` (`ValueIndicatorShowMode`), and `valueIndicatorOffset` (with theme support in `ProgressBarThemeData`) for floating overlay indicators anchored above the thumb.
- **Improved**: Default time labels now render via `Text` widgets that only re-layout when the formatted string changes, eliminating per-frame `TextPainter.layout()` overhead during dragging and glow animations.

---

## 6. Example App & Documentation Updates

### [`example/lib/main.dart`](../../example/lib/main.dart)
Update `FullExample` to showcase all new capabilities:
1. **Label locations**: Add `left` and `right` buttons alongside `below`, `above`, `sides`, `none`.
2. **Label customization**: Replace the old `total time` / `remaining time` `TimeLabelType` buttons with `default`, `remaining time` (demonstrating `rightTimeLabelBuilder` + `ProgressBar.formatDuration(details.remaining)`), and `custom format` (e.g., zero-padded two-tone `00:27/04:50` `Text.rich`).
3. **Custom thumb presets**: Toggle between `default circle`, `bordered circle` (red with green border), `vertical playhead` (tall blue line with top/bottom dots), and `icon/badge thumb`.
4. **Value indicator**: Toggle between `off`, `time pill (onDrag)`, `verse label (onDrag)` (mapping duration ranges to sample verse labels like `"Verse 1"`–`"Verse 5"`), and `always`.

### [`README.md`](../../README.md)
Add concise, copy-pasteable sections under **Customization**:
- Custom thumb widget (noting `const`/cached widgets for best playback performance and `thumbGlowRadius: 0` to hide the default glow).
- Combined `TimeLabelLocation.left` / `TimeLabelLocation.right`, remaining-time recipe with `rightTimeLabelBuilder` + `ProgressBar.formatDuration`, and custom label formatting.
- Floating `valueIndicatorBuilder` examples (styled time pill and verse/chapter label).

---

## 7. Verification & Test Plan

Expand [`test/audio_video_progress_bar_test.dart`](../../test/audio_video_progress_bar_test.dart) and update existing tests that referenced `TimeLabelType` or inspected internal `TextPainter` paragraphs directly:

### 1. Custom Thumb (`Widget? thumb`)
- Default (`thumb: null`): still paints circle via Canvas with zero child `RenderBox`es for the thumb slot.
- Custom circular & asymmetric thumbs (e.g., `SizedBox(width: 12, height: 50)` and `SizedBox(width: 32, height: 20)`):
  - Widget height equals `max(thumb.height, barHeight)` (+ label height & padding when `above`/`below`).
  - `TimeLabelLocation.sides` / `left` / `right` default side padding accounts for `thumb.width / 2` when `thumbCanPaintOutsideBar: true`, and `5.0` when `false`.
  - `thumbCanPaintOutsideBar: false` clamps thumb center within `[thumb.width / 2, barWidth - thumb.width / 2]` (and handles `barWidth < thumb.width` without throwing).
  - Dragging moves the thumb widget visually and invokes `onDragStart` / `onDragUpdate` / `onDragEnd` / `onSeek` **without** rebuilding a `const` thumb widget and **without** triggering `performLayout` on `_RenderProgressBar`.
  - Works cleanly even when an ancestor `ProgressBarTheme` specifies `thumbRadius` and `thumbColor`.
  - Works when `thumb` contains a composited layer (`Opacity`, `RepaintBoundary`) without canvas transform assertions.

### 2. Combined Labels (`TimeLabelLocation.left` / `right`), Builders & `formatDuration`
- `ProgressBar.formatDuration`: unit tests for `Duration.zero`, `< 10m`, `>= 10m`, `>= 1h`, and negative durations (`'-3:10'`, `'-1:05:09'`).
- `TimeLabelLocation.left` and `TimeLabelLocation.right`:
  - Render `'0:00 / 5:00'` by default.
  - Bar sits flush against the opposite edge (right edge for `left`, left edge for `right`) and dragging maps accurately to the shortened bar bounds.
  - `leftTimeLabelBuilder` applies to `left` (and is ignored in `right`); `rightTimeLabelBuilder` applies to `right` (and is ignored in `left`).
- `leftTimeLabelBuilder` & `rightTimeLabelBuilder`:
  - Receive accurate `progress`, `total`, `remaining`, and default `text`.
  - Both update live with the dragged duration during a drag (verified with swapped progress-on-right and remaining-time-on-right) and on keyboard `increaseAction` / `decreaseAction`.
  - Inherit `ProgressBarThemeData.timeLabelTextStyle` via `DefaultTextStyle` without leaking into `thumb` or `valueIndicator`.
  - Never called when `timeLabelLocation == TimeLabelLocation.none`.
  - Performance test: dragging within the same second does not rebuild default `Text` labels; dragging in `above`/`below`/`sides` with default labels does not rebuild the right `Text` label.
- Default labels:
  - Still inherit `DefaultTextStyle`, `MediaQuery.boldTextOf`, `MediaQuery.textScalerOf`, and `ProgressBarThemeData.timeLabelTextStyle` (including `inherit: false`).

### 3. Value Indicator (`valueIndicatorBuilder`)
- When `valueIndicatorBuilder == null`: no `OverlayPortal` shown, `alwaysNeedsCompositing == false`.
- `ValueIndicatorShowMode.onDrag` (default): hidden at rest, appears on drag start with live `progress` / `text` / `isDragging: true`, updates while dragging, fades out and hides after drag end.
- `ValueIndicatorShowMode.onActive`: appears on pointer hover and keyboard focus as well as drag.
- `ValueIndicatorShowMode.always`: visible immediately after mount and stays visible.
- `valueIndicatorOffset` shifts the overlay widget relative to the top-center of both default and custom-height thumbs.
- `ProgressBarThemeData` supplies `valueIndicatorShowMode` and `valueIndicatorOffset`, with `copyWith`, `merge`, `lerp`, `==`, `hashCode`, and `debugFillProperties` unit tests.
- Safe fallback: rendering `ProgressBar` with `valueIndicatorBuilder` outside an `Overlay` (bare `tester.pumpWidget`) does not throw.
- Floating indicator uses `IgnorePointer` so it never intercepts drag gestures.

### Commands to Run After Implementation
```bash
# In repository root
flutter pub get
flutter analyze
flutter test

# In example/
cd example
flutter pub get
flutter analyze
```
