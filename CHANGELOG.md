## [3.0.0] - December 16, 2026

- **Breaking**: Remove `package:flutter/material.dart` dependency in favor of `package:flutter/widgets.dart`.
- **Breaking**: Make visual styling fields on `ProgressBar` nullable (`barHeight`, `barCapShape`, `thumbRadius`, `thumbGlowRadius`, `thumbCanPaintOutsideBar`, `timeLabelPadding`) so omitted values defer to `ProgressBarTheme`.
- **Breaking**: Default `timeLabelTextStyle` now merges with `DefaultTextStyle.of(context).style` (and respects `MediaQuery.boldTextOf`) instead of replacing with `Theme.of(context).textTheme.bodyLarge`.
- **Breaking**: Remove `TimeLabelType` enum and `timeLabelType` from `ProgressBar` and `ProgressBarThemeData`. To display remaining time, use `rightTimeLabelBuilder`:
  ```dart
  rightTimeLabelBuilder: (context, details) =>
      Text('-${ProgressBar.formatDuration(details.remaining)}'),
  ```
- **Breaking**: Rename `ThumbDragDetails.timeStamp` to `progress` (consistent with `ProgressBar`, `TimeLabelDetails`, and `ValueIndicatorDetails`).
- **Breaking**: Make `ProgressBar` non-interactive (read-only) when `onSeek`, `onDragStart`, `onDragUpdate`, and `onDragEnd` are all `null`, disabling dragging, keyboard seeking, hover/focus glow, click cursor, and semantic increase/decrease actions.
- **Breaking** *(for exhaustive switches on `TimeLabelLocation`)*: Add `TimeLabelLocation.left` and `TimeLabelLocation.right` for single combined inline time labels (e.g., `0:03 / 3:13`).
- **Breaking**: Bump minimum constraints to Dart `^3.6.0` and Flutter `>=3.27.0`.
- Automatically adopt ambient primary color from `DefaultSelectionStyle.of(context).cursorColor` (works out of the box with `MaterialApp` and `CupertinoApp`), falling back to `Color(0xFF2196F3)`.
- Add `ProgressBarTheme` (`of`, `maybeOf`, `merge`) and `ProgressBarThemeData` (`copyWith`, `merge`, `lerp`, `Diagnosticable`).
- Add `ProgressBar.thumb` for passing any custom `Widget` as the thumb (with automatic layout sizing for non-circular shapes; circular glow defaults to `0.0` unless `thumbGlowRadius` is explicitly set).
- Add `ProgressBar.leftTimeLabelBuilder`, `ProgressBar.rightTimeLabelBuilder` (`TimeLabelBuilder`, `TimeLabelDetails` with `progress`, `total`, `remaining`, `text`, and `location`), and `ProgressBar.formatDuration` for custom time label widgets and formatting with live drag updates.
- Add `ProgressBar.valueIndicatorBuilder` (`ValueIndicatorBuilder`, `ValueIndicatorDetails`), `valueIndicatorShowMode` (`ValueIndicatorShowMode`), and `valueIndicatorOffset` (with theme support in `ProgressBarThemeData`) for floating overlay indicators anchored above the thumb.
- Add `minInteractiveHeight` to `ProgressBar` and `ProgressBarThemeData` to expand the vertical touch/hover target around thin bars and small thumbs without changing visual bar/thumb sizing, `timeLabelPadding` spacing, or value indicator positioning (#69).
- Add value equality (`==`, `hashCode`), `toString`, and `@immutable` across `TimeLabelDetails`, `ValueIndicatorDetails`, and `ThumbDragDetails`, plus non-negative assertions for `barHeight`, `thumbRadius`, `thumbGlowRadius`, and finite `minInteractiveHeight`.
- Animate the thumb glow radius and opacity when opening and closing (`100ms`, `Curves.fastOutSlowIn`), triggered by drag, mouse hover (at 50% opacity with `SystemMouseCursors.click`), and keyboard focus.
- Add keyboard focus and seeking support (`focusNode`, `autofocus`, and arrow keys to seek by 5%).
- Improve time label performance by rendering default labels via `Text` widgets that only re-layout when the formatted string changes, eliminating per-frame `TextPainter.layout()` overhead during dragging and glow animations.
- Replace deprecated `withOpacity` calls with `withValues(alpha: ...)`.

## [2.0.3] - May 22, 2024

- Fix bar rendered outside the sizedBox (#72)
- Remove internal textScaleFactor

## [2.0.2] - February 29, 2023

- Improve accessibility support for gesture-based adjustments (@orz12) (#66)
- Update failing tests (possibly a font issue - unclear)

## [2.0.1] - October 11, 2023

- Fix text scale factor for progress and total labels (@stutid) (#61 and #63).

## [2.0.0] - August 24, 2023

- Bump to Dart 3.0 and Flutter 3.0.
- Fix time label overflow (#60).
- Clamp buffered and progress within total range (#59).

## [1.0.1] - March 22, 2023

-  Fix String format when Duration is negative (@swiftymf) (#38) 

## [1.0.0] - February 3, 2023

- Bump to stable release versioning
- Draw progress bar to match thumb drag location (@navaronbracke) (#34)
- Update current progress label while dragging thumb
- Rename `textTheme.bodyText1` to `textTheme.bodyLarge`

## [0.11.0] - October 7, 2022

- @Hwan-seok and @thesensibledev: fix horizontal drag and tap gesture detection when competing with other widgets (#44, #39, #31, #23)
- @thesensibledev: update Android folder in example project (#42)
- @thesensibledev: fix widget tree not displaying in devtool 

## [0.10.0] - November 14, 2021

- @addie9000: fix thumb position when total changed (#27)
- @giga10: Drop 0 padding on time labels less than 10 minutes (#24, #25)
- Update demo app so that buttons don't overflow
- Updated documentation to clarify how you can getting the thumb duration while the user is in the process of seeking.

## [0.9.0] - August 12, 2021

- Added `barCapShape` to select `BarCapShape.round` or `BarCapShape.square` for the ends. (#20)
- Added `thumbCanPaintOutsideBar` to control whether the thumb paints before the start or after then end of the bar. (#21)
- Fixed sizing bug when bar height is greater that thumb diameter.
- Fixed dragging and thumb painting misalignment bug.
- Fixed jittery bar that readjusts for changing label widths when labels on sides.

## [0.8.0] - August 11, 2021

- Added `onDragStart`, `onDragUpdate`, and `onDragEnd` callback parameters so that developers can add a label and/or video preview above the thumb. The first two provide `ThumbDragDetails` data to the callback.
- `ThumbDragDetails` includes the thumb position duration as a `timeStamp` as well as the global and local positions for the drag event.

## [0.7.0] - August 2, 2021

- Reverted back to centering the thumb at the ends because otherwise it wouldn't move for the first and last few seconds. (#15)
- The thumb radius is not included in the widget width calculations when the labels are above or below. That means it will get drawn outside of the widget dimentions (which was already true for the glow radius). Users can wrap the widget with Padding if more padding is needed on the ends.

## [0.6.2] - July 30, 2021

- Initialize the thumb position based on progress and total time. This allows compatibily with the `Visibility` even when not maintaining state. (#12)

## [0.6.1] - July 23, 2021

- Added `timeLabelPadding` parameter for putting some extra space between the time labels and progress bar.
- Fixed a couple bugs with thumb position
- Added thumb radius and label padding controls to the sample project

## [0.6.0] - July 20, 2021

- Made the thumb and rounded bar caps stay within bar bounds so that padding is maintained from side text (#13)
- This change could possibly affect some user's layout so even though it isn't a breaking change programmatically, still bumping up a version so version upgrades won't be automatic.

## [0.5.0] - July 5, 2021

- Added `TimeLabelLocation.above` (@Groseuros)
- Center the progress bar vertically when bar hight is less than text height for `TimeLabelLocation.sides`
- Added `flutter_lints` linting

## [0.4.0] - May 1, 2021

- Added `timeLabelType` as a `TimeLabelType` enum with values of `totalTime` and `remainingTime`, which shows the time left as a negative number. (@tomassasovsky)
- Used a rounded stroke cap for the bars.

## [0.3.2] - April 26, 2021

- Fixed bug with failure to update label color on theme change.

## [0.3.1] - April 12, 2021

- Added `thumbGlowColor` (@hacker1024)
- Added `thumbGlowRadius` (@hacker1024)
- Added `timeLabelTextStyle` (@hacker1024)

## [0.3.0] - March 7, 2021

- Null safety release version
- Added `computeDryLayout`

## [0.2.0-nullsafety.0] - January 21, 2021

- Updated to null safety

## [0.1.0] - December 30, 2020

- Initial release
- Progress bar supports user time seeking
- Shows current time and total time
- Bar paints current progress and buffered progress
- This widget has a repaint boundary so it doesn't cause parent tree to repaint.
