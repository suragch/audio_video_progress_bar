# Implementation Design: Expanded Hit Area (`minInteractiveHeight`)

*Related issue: [`suragch/audio_video_progress_bar#69`](https://github.com/suragch/audio_video_progress_bar/issues/69)*

## 1. Context & Problem Statement

In video players and compact audio UIs, consumers often want a minimal visual progress bar (e.g., `barHeight: 4.0`–`5.0` with a small or zero-radius thumb) so the bar does not obscure video content or look visually heavy. However, [`_RenderProgressBar`](../../lib/audio_video_progress_bar.dart) currently sizes its interactive hit box directly from the visual height of the bar and thumb (`max(thumbHeight, barHeight)` plus any label height). A 5px–10px tall widget is difficult to tap or drag accurately on touchscreens and falls well below platform accessibility guidelines (48dp Material / 44pt Apple minimum touch targets).

### Should This Be Built Into `ProgressBar` or Solved Externally?

**Conclusion: It should be built into `ProgressBar` (and `ProgressBarThemeData`).**

Every external workaround either fails for common configurations or breaks built-in widget capabilities:

| Approach | What Works | Where It Breaks |
| --- | --- | --- |
| **External `SizedBox(height: 48)` around `ProgressBar`** | Already works when `timeLabelLocation` is `none`, `sides`, `left`, or `right`: `_constrainDesiredSize` honors tight height, `hitTestSelf` covers the full `RenderBox`, and `_computeGeometry` vertically centers `barOrigin`. | Fails for `TimeLabelLocation.below` (where `barOrigin` is `Offset.zero`, so all extra height is placed *below* the time labels with zero extra hit area above the bar) and `TimeLabelLocation.above` (extra height is placed only below the bar). |
| **External `GestureDetector` in a `Stack`** | Can capture taps/drags over a taller invisible layer. | Forces the consumer to re-implement bar width, cap-radius (`barHeight / 2`), side-label gap, and `thumbCanPaintOutsideBar` math; fights incoming playback `progress` ticks; and bypasses `_userIsDraggingThumb`, animated thumb glow, live-scrubbed `leftTimeLabelBuilder`/`rightTimeLabelBuilder`, and `valueIndicatorBuilder`. |
| **Large transparent `thumbRadius`** | Enlarges the layout/hit height around the bar without painting a visible circle. | Cannot be used when a smaller *visible* thumb is still desired; enlarges side-label horizontal padding (`defaultSidePadding`) and `thumbCanPaintOutsideBar` clamping; and pushes `valueIndicatorBuilder` upward. |
| **Tall invisible padding inside `Widget? thumb`** | Gives a taller vertical hit box while keeping a small visible child inside. | Same side effects as transparent `thumbRadius`: inflates `thumbSize.height`, which pushes `above`/`below` time labels away from the bar and shifts `LeaderLayer` (`leaderSize = geometry.thumbSize`), moving `valueIndicatorBuilder` away from the visible thumb. |

Standard Flutter controls (such as Material's `Slider`, which pairs a 4dp track with a 48dp touch target) decouple **visual track/thumb size** from **interactive hit-target size** inside the widget's `RenderBox`. Providing first-class support in `ProgressBar` and `ProgressBarThemeData` keeps layout, gesture handling, hover/focus states, labels, and floating value indicators aligned.

---

## 2. Design Goals, Non-Goals & Trade-offs

### Goals
1. **Decouple touch target from visuals**: Expand the vertical interactive area around the bar without altering `barHeight`, `thumbRadius`, `thumbGlowRadius`, `thumb` widget sizing, horizontal side-label spacing, `thumbCanPaintOutsideBar` clamping, or `valueIndicatorBuilder` anchoring.
2. **Preserve bar-to-label visual spacing**: When `timeLabelLocation` is `above` or `below`, keep the visual gap between the bar and time labels governed solely by `timeLabelPadding` rather than pushing labels away to create hit space.
3. **Zero breaking layout changes by default**: Preserve existing compact sizing (and alignment under tight/oversized constraints) unless the consumer (or a `ProgressBarTheme`) opts into a larger minimum interactive height.
4. **Stable layout across enabled/disabled transitions**: Avoid layout jumps when `onSeek`/drag callbacks toggle between `null` and non-null (e.g., while media loads).
5. **Full theme, desktop, and accessibility support**: Integrate with `ProgressBarThemeData` (`copyWith`, `merge`, `lerp`, `==`, `hashCode`, `Diagnosticable`), `MouseRegion` hover cursor/glow, and `Semantics` hit bounds.

### Non-Goals
- **Horizontal hit expansion**: When `thumbCanPaintOutsideBar` is `true` (default) with `TimeLabelLocation.none`, `above`, or `below`, the outer half of the thumb at `0%` and `100%` paints outside the `RenderBox` horizontally. Expanding horizontal hit bounds would require shifting horizontal bar alignment/padding and is intentionally out of scope for this change.
- **Gesture recognizer disambiguation**: Changing `_EagerHorizontalDragGestureRecognizer` (which eagerly wins the gesture arena on `PointerDownEvent`) is out of scope, though its interaction with expanded vertical hit targets inside vertical scrollables is documented in [Section 5](#5-intrinsics-hit-testing-mouse-hover-scrollables--overlays).

### Why Layout-Participating Height Is Preferred Over Out-of-Bounds `hitSlop`

Two internal mechanisms were considered:

- **Option A — Layout-participating `minInteractiveHeight` (Recommended)**: Ensures the `RenderBox` provides at least `minInteractiveHeight` of vertical space centered around the visual bar.
  - **Pros**: Works reliably in any parent (`Column`, `Row`, `Stack`, `Positioned`, `Padding`, etc.) without ancestor cooperation, and automatically expands `MouseRegion` hover/cursor and `Semantics` bounds.
  - **Cons**: Increases the widget's layout height when `minInteractiveHeight` exceeds the visual height. (In overlay `Stack`s for video players this transparent space does not obscure the video; in `Column`s it reserves proper touch spacing. See [Section 5](#5-intrinsics-hit-testing-mouse-hover-scrollables--overlays) for vertical scrollable considerations.)
- **Option B — Out-of-bounds `hitTest` override (`hitSlop` without changing `size`)**: Overrides `RenderBox.hitTest` to accept points outside `Offset.zero & size`.
  - **Pros**: Zero layout impact.
  - **Cons**: In Flutter, **every ancestor `RenderBox`** checks `size.contains(position)` in `RenderBox.hitTest` before forwarding hit-testing to its children. Any time `ProgressBar` is flush against the edge of a `Container`, `SizedBox`, `Column`, `Positioned`, or `Scaffold` body, touches outside `ProgressBar`'s layout box are rejected by the parent before `_RenderProgressBar.hitTest` is ever called. That makes pure out-of-bounds `hitSlop` unreliable and surprising for package users.

Because of Flutter's `RenderBox.hitTest` clipping contract, **Option A** is the dependable choice.

---

## 3. Public API Design

### 3.1 `ProgressBar` (`lib/audio_video_progress_bar.dart`)

Add one nullable property to `ProgressBar`:

```dart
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
/// Must be non-negative and finite when non-null. Defaults to
/// [ProgressBarThemeData.minInteractiveHeight] or `0.0` (the widget's natural
/// visual height).
final double? minInteractiveHeight;
```

Add constructor assertion (rejecting negative values, `double.infinity`, and `double.nan`):
```dart
assert(
  minInteractiveHeight == null ||
      (minInteractiveHeight >= 0 && minInteractiveHeight < double.infinity),
),
```

Update `ProgressBar.debugFillProperties`:
```dart
properties.add(DoubleProperty(
  'minInteractiveHeight',
  minInteractiveHeight,
  defaultValue: null,
));
```

#### Default Value Choice (`0.0` vs `48.0`)
Defaulting to `0.0` (when both `widget.minInteractiveHeight` and `theme?.minInteractiveHeight` are `null`) is the right default even for `3.0.0`:
1. Preserves compact layout height for existing layouts and tight video/audio toolbars.
2. Avoids silently enlarging the eager pointer-down capture band inside vertical scrollables (`ListView`)—see [Section 5](#5-intrinsics-hit-testing-mouse-hover-scrollables--overlays).
3. Avoids unexpectedly wide hover-glow trigger zones around thin bars on desktop/web.

Apps that want Material-sized touch targets across all bars can opt in once via `ProgressBarTheme`:

```dart
ProgressBarTheme(
  data: const ProgressBarThemeData(minInteractiveHeight: 48.0),
  child: child,
)
```

### 3.2 `ProgressBarThemeData` (`lib/src/progress_bar_theme.dart`)

Add `final double? minInteractiveHeight;` with:
```dart
assert(
  minInteractiveHeight == null ||
      (minInteractiveHeight >= 0 && minInteractiveHeight < double.infinity),
),
```
and wire it into:
- Constructor
- `copyWith`
- `merge` (`other.minInteractiveHeight ?? minInteractiveHeight`)
- `lerp` (`lerpDouble(a?.minInteractiveHeight, b?.minInteractiveHeight, t)`)
- `operator ==` and `hashCode`
- `debugFillProperties`

### 3.3 Resolution Precedence & Non-Interactive Behavior

| Property | Resolution Order (highest → lowest) |
| --- | --- |
| `minInteractiveHeight` | `widget.minInteractiveHeight` → `theme.minInteractiveHeight` → `0.0` |

**Non-interactive bars keep the configured `minInteractiveHeight` in layout.** It is common to disable seeking while media initializes (`onSeek: isReady ? player.seek : null`). Collapsing height from `48px` to `8px` when `!_interactive` would cause jarring layout jumps as soon as playback loads (which is why Flutter's `Slider(onChanged: null)` preserves its 48dp height). Keeping layout independent of `_interactive` also keeps `_RenderProgressBar.interactive` strictly a semantics/pointer property without needing relayout on toggle. Consumers who want a compact read-only bar inside a themed subtree can override `minInteractiveHeight: 0.0`.

### 3.4 Internal Plumbing (`lib/audio_video_progress_bar.dart`)

Wire the resolved `double minInteractiveHeight` through:
1. `_ResolvedProgressBarConfig` (`required this.minInteractiveHeight`, resolved in `_ProgressBarState._resolveConfig`).
2. `_ProgressBarRenderObjectWidget` (`createRenderObject` and `updateRenderObject`).
3. `_RenderProgressBar`:
   ```dart
   double get minInteractiveHeight => _minInteractiveHeight;
   double _minInteractiveHeight;
   set minInteractiveHeight(double value) {
     if (_minInteractiveHeight == value) return;
     _minInteractiveHeight = value;
     markNeedsLayout();
   }
   ```

---

## 4. Layout & Geometry Design (`_RenderProgressBar`)

### 4.1 Keeping Visual `barSize` Separate from Interactive Bounds

Today in [`_RenderProgressBar`](../../lib/audio_video_progress_bar.dart#L1755-L1887):
- `barAreaHeight = max(thumbSize.height, _barHeight)`
- `barSize.height = barAreaHeight`
- `_drawBar` draws the track centered at `barSize.height / 2`
- `_computeThumbLayout` centers the thumb at `barSize.height / 2`
- `_thumbLayerLink` uses `thumbLayout.thumbTopLeft` and `geometry.thumbSize`

Keep `geometry.barSize.height` equal to `visualBarHeight = max(thumbSize.height, _barHeight)` so painting, thumb positioning, thumb glow, side-label gaps, and `valueIndicatorBuilder` remain **100% untouched**.

Expand only the vertical layout height and placement using:

```dart
final visualBarHeight = max(thumbHeight, _barHeight);
final interactiveBandHeight = max(visualBarHeight, _minInteractiveHeight);
final halfOverhang = (interactiveBandHeight - visualBarHeight) / 2;
```

Since `interactiveBandHeight >= visualBarHeight`, `halfOverhang` is always `>= 0.0`.

### 4.2 Height & Origin Rules by `TimeLabelLocation`

#### `none`, `sides`, `left`, `right`
The bar is already vertically centered within `layoutSize.height`.
- **Desired height (`_desiredHeightFor`)**:
  - `none`: `interactiveBandHeight`
  - `sides`: `max(interactiveBandHeight, max(leftHeight, rightHeight))`
  - `left`: `max(interactiveBandHeight, leftHeight)`
  - `right`: `max(interactiveBandHeight, rightHeight)`
- **`barOrigin.dy`**: `(layoutSize.height - visualBarHeight) / 2` (unchanged—automatically centered inside the expanded interactive height).
- **Labels (`sides`, `left`, `right`)**: Remain vertically centered in `layoutSize.height` alongside the bar.

#### `below`
Because `_RenderProgressBar.hitTestChildren` already returns `false` (time labels are not separately interactive), the hit zone below the bar center can overlap the label area instead of pushing the labels downward.

Let:
```dart
final labelsHeight = max(leftSize.height, rightSize.height);
final labelExtent = max(0.0, labelsHeight + _timeLabelPadding);
final desiredHeight =
    halfOverhang + visualBarHeight + max(halfOverhang, labelExtent);
```
*(Note: clamping `labelExtent` to `>= 0.0` preserves exact existing behavior for all `labelsHeight + _timeLabelPadding >= 0`, and prevents extreme negative `timeLabelPadding` from producing a desired/intrinsic height smaller than `visualBarHeight` or negative.)*

To handle **tight** (`layoutSize.height < desiredHeight`), **exact**, and **oversized** (`layoutSize.height > desiredHeight`) constraints symmetrically while preserving top-alignment for oversized parents (matching today's behavior when `minInteractiveHeight == 0`):

```dart
final effectiveHeight = min(layoutSize.height, desiredHeight);
final maxTopPad = max(0.0, effectiveHeight - visualBarHeight - labelExtent);
final idealTopPad = min(halfOverhang, (effectiveHeight - visualBarHeight) / 2);
final resolvedTopPad = max(0.0, min(idealTopPad, maxTopPad));

final barOrigin = Offset(0.0, resolvedTopPad);
final labelDy = resolvedTopPad + visualBarHeight + _timeLabelPadding;
final leftLabelOrigin =
    Offset(0.0, labelDy + (labelsHeight - leftSize.height) / 2);
final rightLabelOrigin = Offset(
  max(0.0, layoutSize.width - rightSize.width),
  labelDy + (labelsHeight - rightSize.height) / 2,
);
```

Properties verified across all constraint regimes:
- **`minInteractiveHeight == 0`**: `halfOverhang == 0` → `resolvedTopPad == 0`, producing exact existing coordinates for tight, exact, and oversized constraints.
- **Exact (`layoutSize.height == desiredHeight`)**: Bar gets `halfOverhang` above and `max(halfOverhang, labelExtent)` below, guaranteeing at least `interactiveBandHeight / 2` on both sides of the bar center with exact `_timeLabelPadding` to the labels.
- **Tight (`visualBarHeight + labelExtent < layoutSize.height < desiredHeight`)**: Centers the bar vertically within `layoutSize.height` as closely as possible without clipping labels, shrinking top and bottom overhangs symmetrically rather than draining one side completely first.
- **Super-tight (`layoutSize.height <= visualBarHeight + labelExtent`)**: `resolvedTopPad == 0` (no negative offsets).
- **Oversized (`layoutSize.height > desiredHeight`)**: `effectiveHeight == desiredHeight` keeps the block top-aligned (consistent with `minInteractiveHeight == 0` and with `TimeLabelLocation.above`).

#### `above`
Exact vertical mirror of `below`, sharing the same `desiredHeight`:

```dart
final labelsHeight = max(leftSize.height, rightSize.height);
final labelExtent = max(0.0, labelsHeight + _timeLabelPadding);
final desiredHeight =
    max(halfOverhang, labelExtent) + visualBarHeight + halfOverhang;

final effectiveHeight = min(layoutSize.height, desiredHeight);
final maxBottomPad = max(0.0, effectiveHeight - visualBarHeight - labelExtent);
final idealBottomPad =
    min(halfOverhang, (effectiveHeight - visualBarHeight) / 2);
final resolvedBottomPad = max(0.0, min(idealBottomPad, maxBottomPad));

final resolvedBarTop = max(
  labelExtent,
  effectiveHeight - visualBarHeight - resolvedBottomPad,
);
final resolvedLabelsTop = resolvedBarTop - _timeLabelPadding - labelsHeight;

final barOrigin = Offset(0.0, resolvedBarTop);
final leftLabelOrigin =
    Offset(0.0, resolvedLabelsTop + (labelsHeight - leftSize.height) / 2);
final rightLabelOrigin = Offset(
  max(0.0, layoutSize.width - rightSize.width),
  resolvedLabelsTop + (labelsHeight - rightSize.height) / 2,
);
```

Using `effectiveHeight = min(layoutSize.height, desiredHeight)` avoids bottom-aligning the bar inside oversized parents (e.g. `SizedBox(height: 100)`), preserving exact backward compatibility when `minInteractiveHeight == 0` and staying consistent with `TimeLabelLocation.below`.

### 4.3 Worked Examples

1. **Exact height (`TimeLabelLocation.below`)**: `barHeight: 4`, `thumbRadius: 4` (`visualBarHeight = 8`), `labelsHeight = 16`, `timeLabelPadding = 4`, `minInteractiveHeight = 48`:
   - `halfOverhang = (48 - 8) / 2 = 20`, `labelExtent = 20`
   - `desiredHeight = 20 + 8 + max(20, 20) = 48`
   - Visual bar spans `y = 20..28` (center at `y = 24`)
   - Visual gap `28..32` (`4px` — unchanged)
   - Labels span `y = 32..48`
   - Hit target spans `y = 0..48` (`24px` above bar center, `24px` below bar center)

2. **Tight constraint with short labels (`TimeLabelLocation.below`)**: `visualBarHeight = 8`, `labelsHeight = 10`, `timeLabelPadding = 0` (`labelExtent = 10`), `minInteractiveHeight = 48` (`halfOverhang = 20`, `desiredHeight = 48`), constrained to `layoutSize.height = 38`:
   - `effectiveHeight = 38`, `maxTopPad = 38 - 18 = 20`, `idealTopPad = min(20, 15) = 15`
   - `resolvedTopPad = 15` → bar spans `y = 15..23` (center `y = 19`), labels span `23..33`, bottom padding `33..38`
   - Hit target stays symmetrical: `19px` above and `19px` below bar center

3. **Oversized parent (`TimeLabelLocation.above`, default `minInteractiveHeight = 0`)**: `visualBarHeight = 20`, `labelsHeight = 16`, `timeLabelPadding = 4` (`labelExtent = 20`, `desiredHeight = 40`), inside `SizedBox(height: 100)`:
   - `effectiveHeight = min(100, 40) = 40`, `resolvedBottomPad = 0`
   - `resolvedBarTop = 20`, `resolvedLabelsTop = 0` (top-aligned, identical to existing behavior)

---

## 5. Intrinsics, Hit-Testing, Mouse Hover, Scrollables & Overlays

1. **Intrinsic heights & dry layout**:
   `computeMinIntrinsicHeight`, `computeMaxIntrinsicHeight`, `computeDryLayout`, and `performLayout` all derive height from `_desiredHeightFor(...)`, keeping intrinsic sizing, dry layout, and real layout consistent.
2. **`hitTestSelf` & `hitTestChildren`**:
   Keep `hitTestSelf(Offset position) => _interactive` and `hitTestChildren(...) => false`. Every pointer down anywhere inside the expanded `RenderBox` bounds feeds `_EagerHorizontalDragGestureRecognizer`.
   - *Note*: If a consumer provides unusually tall custom labels (e.g. `60px` tall) with `minInteractiveHeight: 48`, the label region remains tappable as it already is today. Note also that `MouseRegion` wraps `_RenderProgressBar` with `opaque: true`, so narrowing `hitTestSelf` alone would not narrow hover detection without also coordinating `MouseRegion`.
3. **`MouseRegion` & Focus**:
   `MouseRegion` wraps `_ProgressBarRenderObjectWidget`, so expanding `_RenderProgressBar`'s layout box automatically expands the `SystemMouseCursors.click` hover zone and hover glow trigger area around thin bars.
4. **Vertical scrollables (`ListView`, `SingleChildScrollView`) caveat**:
   `_EagerHorizontalDragGestureRecognizer` calls `resolve(GestureDisposition.accepted)` immediately on `PointerDownEvent` so the bar wins against horizontal tab views and supports tap-to-seek. When `ProgressBar` is placed inside a vertical scrollable, enlarging `minInteractiveHeight` enlarges the vertical band where a pointer-down will capture the gesture instead of scrolling the list. Document this trade-off in the API/README and keep `minInteractiveHeight` opt-in (`0.0` default).
5. **Value Indicator (`_thumbLayerLink`)**:
   Because `geometry.thumbSize` and `thumbLayout.thumbTopLeft` depend only on `barOrigin`, `visualBarHeight`, and `thumbSize`, `CompositedTransformFollower` remains anchored to the true visual thumb regardless of `minInteractiveHeight`.
6. **Drag Position Mapping (`_updateThumbPosition`)**:
   Uses `geometry.barOrigin.dx` and `geometry.barSize.width`, which are unaffected by vertical hit expansion.

---

## 6. Verification & Test Plan

Add unit and widget tests in [`test/audio_video_progress_bar_test.dart`](../../test/audio_video_progress_bar_test.dart):

1. **Default behavior**:
   - With `minInteractiveHeight: null`, layout height, geometry, and oversized-constraint alignment (`SizedBox(height: 100)`) are unchanged across all `TimeLabelLocation` values (including `above` and `below`).
2. **Expanded touch target (`TimeLabelLocation.none`, `sides`, `left`, `right`)**:
   - `barHeight: 4`, `thumbRadius: 4`, `minInteractiveHeight: 48` produces `Size.height == 48` while painted bar/thumb stay centered at `y = 24`.
   - Dragging at `y = 2` (22px above bar center) and `y = 46` (22px below bar center) triggers `onDragStart`, `onDragUpdate`, `onDragEnd`, and `onSeek` accurately.
3. **Label gap & alignment (`TimeLabelLocation.below` and `above`)**:
   - Distance between the visual bar and the label `RenderBox` equals `timeLabelPadding` regardless of `minInteractiveHeight`.
   - Symmetrical touch coverage at least `minInteractiveHeight / 2` above and below bar center when labels are shorter than, equal to, or taller than `halfOverhang`.
   - Tight parent constraints (`neededCoreHeight < height < desiredHeight`) center the bar symmetrically rather than draining one side first, and super-tight constraints (`height < neededCoreHeight`) lay out without negative offsets.
   - Oversized parent constraints (`height > desiredHeight`) top-align consistently for both `above` and `below`.
   - Negative `timeLabelPadding` (both moderate and `padding < -labelsHeight`) and unequal left/right custom label heights lay out cleanly without assertions or misaligned labels.
4. **Non-interactive layout stability**:
   - `ProgressBar` with `minInteractiveHeight: 48` keeps `Size.height == 48` when all callbacks are `null`, and toggling `onSeek` between `null` and a callback causes zero height change while still disabling/enabling hit-testing.
5. **Intrinsics & dry layout**:
   - `getMinIntrinsicHeight`, `getMaxIntrinsicHeight`, and `getDryLayout` match laid-out height across `TimeLabelLocation` values with `minInteractiveHeight` set.
6. **Value indicator & custom `thumb` invariance**:
   - Adding `minInteractiveHeight: 48` does not shift `valueIndicatorBuilder` overlay position or `thumb` size/clamping (`thumbCanPaintOutsideBar: false`).
7. **Theme & diagnostics**:
   - `ProgressBarThemeData.minInteractiveHeight` propagates when widget value is `null`, is overridden by widget value (including explicit `0.0`), and is covered by `copyWith`, `merge`, `lerp`, `==`, `hashCode`, and `debugFillProperties`.
   - Negative, `double.infinity`, and `double.nan` values for `minInteractiveHeight` trigger assertion errors on both `ProgressBar` and `ProgressBarThemeData`.
