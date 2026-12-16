# v3.0.0 Implementation Design: Material Decoupling & Theming

## 1. Context & Goals

Version `3.0.0` of `audio_video_progress_bar` removes the library's dependency on `package:flutter/material.dart` in favor of `package:flutter/widgets.dart`. This keeps the package lightweight and directly compatible with Flutter's decoupled design-system ecosystem (`material_ui`, `cupertino_ui`, and custom design systems) without forcing Material onto consumers.

### Goals
1. **Zero Material/Cupertino dependency** in `lib/` — import only `package:flutter/widgets.dart` (plus standard Flutter foundation/gestures/rendering/dart:ui libraries).
2. **Effortless theme integration across design systems**:
   - Automatically adapt to the ambient app theme in `MaterialApp`, `CupertinoApp`, and custom apps via `DefaultSelectionStyle.cursorColor`, `DefaultTextStyle`, and `MediaQuery` (text scaling & bold text).
   - Provide an idiomatic, full-featured `ProgressBarTheme` (`InheritedTheme`) and `ProgressBarThemeData` (`copyWith`, `merge`, `lerp`, `Diagnosticable`) for explicit subtree-wide customization.
3. **Modern Flutter conventions**:
   - Target `flutter: ">=3.27.0"` / `sdk: ^3.6.0` for the library so wide-gamut-safe `Color.withValues(alpha: ...)` can be used throughout.
   - Follow Flutter's `Text` style-merging behavior (`DefaultTextStyle` → theme → widget, respecting `TextStyle.inherit`).
   - Match Flutter's `of` / `maybeOf` / `merge` patterns for component themes.
4. **Complete docs, changelog, example app, tests, and repo hygiene** ready for a clean `3.0.0` release.

### Non-Goals
- Adding a separate `AnimatedProgressBarTheme` widget in `3.0.0` (can be added non-breakingly later; `ProgressBarThemeData.lerp` already unlocks custom `Tween` / `ThemeExtension` animations).
- Adding a companion Material-specific package (e.g., `ThemeExtension` wrapper).

---

## 2. SDK & Dependency Constraints

| Package | `sdk` | `flutter` | Notes |
| --- | --- | --- | --- |
| Library ([`pubspec.yaml`](../../pubspec.yaml)) | `^3.6.0` | `>=3.27.0` | Enables `Color.withValues(alpha: ...)`, `MediaQuery.textScalerOf`, `MediaQuery.boldTextOf`, modern Dart 3.6 features, while preserving broad ecosystem compatibility. |
| Example ([`example/pubspec.yaml`](../../example/pubspec.yaml)) | `^3.13.0` | `>=3.47.0` | Matches `material_ui: ^1.14.0` requirements resolved in `example/pubspec.lock`. |

---

## 3. Package & File Structure

Split the new theme types into a dedicated source file re-exported by the single public barrel so [`lib/audio_video_progress_bar.dart`](../../lib/audio_video_progress_bar.dart) stays focused on `ProgressBar` and `_RenderProgressBar`:

```text
lib/
├── audio_video_progress_bar.dart   # ProgressBar, enums, ThumbDragDetails, _RenderProgressBar; exports progress_bar_theme.dart
└── src/
    └── progress_bar_theme.dart     # ProgressBarTheme, ProgressBarThemeData
```

- Public import surface remains unchanged: users only import `package:audio_video_progress_bar/audio_video_progress_bar.dart`.
- `lib/src/progress_bar_theme.dart` imports `package:flutter/foundation.dart`, `package:flutter/widgets.dart`, `dart:ui show lerpDouble`, and the enums (`BarCapShape`, `TimeLabelLocation`, `TimeLabelType`) — either by extracting the 3 enums into `lib/src/progress_bar_types.dart` (cleanest, avoids circular imports) or importing `../audio_video_progress_bar.dart`.
  - **Chosen approach**: Extract `TimeLabelLocation`, `TimeLabelType`, `BarCapShape` (and optionally `ThumbDragDetails` + typedefs) into `lib/src/progress_bar_types.dart` and re-export both `src/progress_bar_theme.dart` and `src/progress_bar_types.dart` from `lib/audio_video_progress_bar.dart`. Zero circular imports.

---

## 4. Public API Design

### 4.1 `ProgressBarTheme` (`lib/src/progress_bar_theme.dart`)

Extends `InheritedTheme` so `InheritedTheme.captureAll` automatically preserves progress bar styling across `Navigator` routes, dialogs, and overlays.

```dart
class ProgressBarTheme extends InheritedTheme {
  const ProgressBarTheme({
    super.key,
    required this.data,
    required super.child,
  });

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
```

### 4.2 `ProgressBarThemeData` (`lib/src/progress_bar_theme.dart`)

`@immutable` class with `Diagnosticable` mixin containing all 14 nullable visual properties:

- `barHeight` (`double?`)
- `baseBarColor` (`Color?`)
- `progressBarColor` (`Color?`)
- `bufferedBarColor` (`Color?`)
- `barCapShape` (`BarCapShape?`)
- `thumbRadius` (`double?`)
- `thumbColor` (`Color?`)
- `thumbGlowColor` (`Color?`)
- `thumbGlowRadius` (`double?`)
- `thumbCanPaintOutsideBar` (`bool?`)
- `timeLabelLocation` (`TimeLabelLocation?`)
- `timeLabelType` (`TimeLabelType?`)
- `timeLabelTextStyle` (`TextStyle?`)
- `timeLabelPadding` (`double?`)

#### Methods on `ProgressBarThemeData`

1. **`copyWith(...)`**: Replaces any provided non-null field, preserving existing values otherwise.
2. **`merge(ProgressBarThemeData? other)`**:
   - If `other == null`, returns `this`.
   - For all fields except `timeLabelTextStyle`: `other.field ?? field`.
   - For `timeLabelTextStyle`:
     ```dart
     TextStyle? mergedTextStyle;
     if (other.timeLabelTextStyle == null) {
       mergedTextStyle = timeLabelTextStyle;
     } else if (timeLabelTextStyle == null || !other.timeLabelTextStyle!.inherit) {
       mergedTextStyle = other.timeLabelTextStyle;
     } else {
       mergedTextStyle = timeLabelTextStyle!.merge(other.timeLabelTextStyle);
     }
     ```
     This allows an outer theme to set `fontFamily` and an inner `ProgressBarTheme.merge` to adjust `fontSize` without wiping out `fontFamily`.
3. **`static ProgressBarThemeData? lerp(ProgressBarThemeData? a, ProgressBarThemeData? b, double t)`**:
   - If `identical(a, b)`, return `a`.
   - Interpolates:
     - `double?` fields (`barHeight`, `thumbRadius`, `thumbGlowRadius`, `timeLabelPadding`) via `lerpDouble`.
     - `Color?` fields (`baseBarColor`, `progressBarColor`, `bufferedBarColor`, `thumbColor`, `thumbGlowColor`) via `Color.lerp`.
     - `TextStyle?` (`timeLabelTextStyle`) via `TextStyle.lerp`.
     - Discrete fields (`barCapShape`, `thumbCanPaintOutsideBar`, `timeLabelLocation`, `timeLabelType`) via `t < 0.5 ? a?.field : b?.field`.
4. **`==` and `hashCode`**: Value equality across all 14 fields using `Object.hash(...)`.
5. **`debugFillProperties`**: Adds typed `DoubleProperty`, `ColorProperty`, `EnumProperty`, and `DiagnosticsProperty` entries with `defaultValue: null`.

### 4.3 `ProgressBar` (`lib/audio_video_progress_bar.dart`)

- All 14 visual styling fields remain nullable (`double?`, `Color?`, `BarCapShape?`, `bool?`, `TimeLabelLocation?`, `TimeLabelType?`, `TextStyle?`) so omitted properties fall through to `ProgressBarTheme` and ambient/built-in defaults.
- Update `ProgressBar.debugFillProperties` so nullable properties use proper typed diagnostics with `defaultValue: null` instead of `.toString()`:
  - `EnumProperty<BarCapShape>('barCapShape', barCapShape, defaultValue: null)`
  - `EnumProperty<TimeLabelLocation>('timeLabelLocation', timeLabelLocation, defaultValue: null)`
  - `EnumProperty<TimeLabelType>('timeLabelType', timeLabelType, defaultValue: null)`
  - Add `defaultValue: null` to the remaining nullable visual properties (`barHeight`, `baseBarColor`, `progressBarColor`, `bufferedBarColor`, `thumbRadius`, `thumbColor`, `thumbGlowColor`, `thumbGlowRadius`, `timeLabelTextStyle`, `timeLabelPadding`).
- Update Dartdoc comments on `ProgressBar` properties to accurately describe the precedence chain (including `DefaultSelectionStyle.cursorColor` for `progressBarColor`, `DefaultTextStyle` merging for `timeLabelTextStyle`, and `0.24` / `80 / 255` opacities).

---

## 5. Configuration & Theme Resolution

### 5.1 Precedence Table

| Property | Resolution Order (highest → lowest) |
| --- | --- |
| `progressBarColor` | `widget.progressBarColor` → `theme.progressBarColor` → `DefaultSelectionStyle.of(context).cursorColor` → `Color(0xFF2196F3)` |
| `baseBarColor` | `widget.baseBarColor` → `theme.baseBarColor` → `resolvedProgressBarColor.withValues(alpha: 0.24)` |
| `bufferedBarColor` | `widget.bufferedBarColor` → `theme.bufferedBarColor` → `resolvedProgressBarColor.withValues(alpha: 0.24)` |
| `thumbColor` | `widget.thumbColor` → `theme.thumbColor` → `resolvedProgressBarColor` |
| `thumbGlowColor` | `widget.thumbGlowColor` → `theme.thumbGlowColor` → `resolvedThumbColor.withValues(alpha: 80 / 255)` |
| `barHeight` | `widget.barHeight` → `theme.barHeight` → `5.0` |
| `barCapShape` | `widget.barCapShape` → `theme.barCapShape` → `BarCapShape.round` |
| `thumbRadius` | `widget.thumbRadius` → `theme.thumbRadius` → `10.0` |
| `thumbGlowRadius` | `widget.thumbGlowRadius` → `theme.thumbGlowRadius` → `30.0` |
| `thumbCanPaintOutsideBar` | `widget.thumbCanPaintOutsideBar` → `theme.thumbCanPaintOutsideBar` → `true` |
| `timeLabelLocation` | `widget.timeLabelLocation` → `theme.timeLabelLocation` → `TimeLabelLocation.below` |
| `timeLabelType` | `widget.timeLabelType` → `theme.timeLabelType` → `TimeLabelType.totalTime` |
| `timeLabelPadding` | `widget.timeLabelPadding` → `theme.timeLabelPadding` → `0.0` |
| `timeLabelTextStyle` | Merged: `DefaultTextStyle.of(context).style` → `theme.timeLabelTextStyle` → `widget.timeLabelTextStyle` → `MediaQuery.boldTextOf(context)` |
| `textScaler` | `MediaQuery.textScalerOf(context)` |

### 5.2 Ambient Primary Color Auto-Detection

```dart
final theme = ProgressBarTheme.maybeOf(context);
final resolvedProgressBarColor = progressBarColor ??
    theme?.progressBarColor ??
    DefaultSelectionStyle.of(context).cursorColor ??
    _defaultPrimaryColor;
```

#### Why this works across design systems
- **`MaterialApp`** (`material_ui` and legacy `flutter/material.dart`): Wraps its subtree in `DefaultSelectionStyle(cursorColor: theme.textSelectionTheme.cursorColor ?? theme.colorScheme.primary, ...)`. `ProgressBar` automatically picks up `colorScheme.primary` (including light/dark theme switches) with zero extra configuration.
- **`CupertinoApp`** (`cupertino_ui` and legacy `flutter/cupertino.dart`): Wraps its subtree in `DefaultSelectionStyle(cursorColor: effectiveThemeData.primaryColor, ...)` (already resolved against brightness). `ProgressBar` automatically picks up `CupertinoThemeData.primaryColor`.
- **Custom design systems**: Either set `ProgressBarTheme` at the app root (recommended) or provide `DefaultSelectionStyle(cursorColor: ...)`.
- **No app shell (bare widget tests / minimal `WidgetsApp`)**: `DefaultSelectionStyle.of(context)` returns `DefaultSelectionStyle.fallback()` whose `cursorColor` is `null`, falling back cleanly to `Color(0xFF2196F3)`.

#### Short-circuiting & known nuances
- Because `??` short-circuits, `DefaultSelectionStyle.of(context)` is **only** called when neither `widget.progressBarColor` nor `theme.progressBarColor` is set. Widgets with explicit or themed colors do not register an unnecessary `DefaultSelectionStyle` dependency.
- **Nuance to document**:
  1. If an app customizes `TextSelectionThemeData(cursorColor: ...)` to something different from its accent color, it can override the progress bar color via `ProgressBarTheme(data: ProgressBarThemeData(progressBarColor: ...), ...)`.
  2. A standalone nested `Theme(data: ...)` widget inside `MaterialApp` only updates `DefaultSelectionStyle.cursorColor` when `textSelectionTheme.cursorColor` is explicitly set; for subtree-specific Material theme overrides, wrap the subtree with `ProgressBarTheme`.

### 5.3 Time Label `TextStyle` Resolution

Follow Flutter's `Text` widget resolution algorithm:

```dart
TextStyle _resolveTimeLabelTextStyle(
  BuildContext context,
  TextStyle? themeStyle,
) {
  TextStyle effectiveStyle = DefaultTextStyle.of(context).style;
  if (themeStyle != null) {
    effectiveStyle =
        themeStyle.inherit ? effectiveStyle.merge(themeStyle) : themeStyle;
  }
  if (timeLabelTextStyle != null) {
    effectiveStyle = timeLabelTextStyle!.inherit
        ? effectiveStyle.merge(timeLabelTextStyle)
        : timeLabelTextStyle!;
  }
  if (MediaQuery.boldTextOf(context)) {
    effectiveStyle = effectiveStyle.merge(
      const TextStyle(fontWeight: FontWeight.bold),
    );
  }
  return effectiveStyle;
}
```

- Passing a partial style like `TextStyle(fontSize: 12)` or `TextStyle(fontWeight: FontWeight.w600)` now inherits the ambient text `color` and `fontFamily` (so labels remain readable across light and dark modes instead of turning white).
- Passing `TextStyle(inherit: false, ...)` opts out of ambient inheritance, matching Flutter's `Text`.
- When `resolvedTimeLabelLocation == TimeLabelLocation.none`, skip `_resolveTimeLabelTextStyle` and `MediaQuery.textScalerOf(context)` (passing `const TextStyle()` and `TextScaler.noScaling`) so label-less progress bars do not subscribe to `DefaultTextStyle` or `MediaQuery` updates unnecessarily.

### 5.4 Derived Colors with `Color.withValues`

- `baseBarColor`: `resolvedProgressBarColor.withValues(alpha: 0.24)`
- `bufferedBarColor`: `resolvedProgressBarColor.withValues(alpha: 0.24)`
- `thumbGlowColor`: `resolvedThumbColor.withValues(alpha: 80 / 255)` (preserves exact v2 visual alpha while using the modern wide-gamut-safe API).

---

## 6. Internal Cleanup (`_RenderProgressBar`)

In [`lib/audio_video_progress_bar.dart`](../../lib/audio_video_progress_bar.dart):

1. Make `_RenderProgressBar` constructor parameters `required` where `_resolveConfig` always passes concrete values:
   - `required double thumbRadius` (removes misleading `= 20.0` default)
   - `required double thumbGlowRadius`
   - `required bool thumbCanPaintOutsideBar`
   - `required TextStyle timeLabelTextStyle` (change field/getter/setter from `TextStyle?` to `TextStyle`)
   - `required double timeLabelPadding`
2. Update stale doc comment on `_RenderProgressBar.timeLabelTextStyle` (currently references removed `textStyle.bodyText1`).
3. Keep imports cleanly ordered (`dart:math`, then alphabetical `package:flutter/...`, then relative `src/...`).

---

## 7. Example App Updates

### [`example/pubspec.yaml`](../../example/pubspec.yaml)
- Update `environment` to match `material_ui: ^1.14.0`:
  ```yaml
  environment:
    sdk: ^3.13.0
    flutter: ">=3.47.0"
  ```

### [`example/lib/main.dart`](../../example/lib/main.dart)
1. **Demonstrate automatic Material theme pickup**:
   - Remove the always-on `ProgressBarTheme` wrapper in `MyApp` that previously hardcoded `Colors.blue` (masking whether auto-detection or `ProgressBarTheme` was working).
   - Expand `_themeButtons()` to offer distinct color schemes and brightnesses (e.g., `blue light`, `blue dark`, `purple light`, `orange dark` using `ColorScheme.fromSeed(seedColor: value.color, brightness: value.brightness)`). Because `ProgressBar` reads `DefaultSelectionStyle.cursorColor` and `DefaultTextStyle`, switching themes will automatically recolor the bar and labels without any `ProgressBarTheme`.
2. **Demonstrate `ProgressBarTheme` explicitly**:
   - Add a `ProgressBarTheme` toggle in `FullExample` (e.g., `app theme` vs `ProgressBarTheme (teal / thick / sides)`) that wraps `_progressBar()` in a `ProgressBarTheme` (setting `progressBarColor` without redundantly setting `thumbColor`, so users see derived thumb coloring and widget-level override precedence).
   - Change `_FullExampleState`'s default field values for optional overrides (or provide a reset-to-theme button) so `ProgressBarTheme` overrides are actually visible rather than always shadowed by explicit non-null widget props on `ProgressBar(...)`.
3. **Simplify `_labelSizeButtons()`**:
   - Remove `final fontColor = Theme.of(context).textTheme.bodyLarge?.color;` and pass `const TextStyle(fontSize: 40)` / `const TextStyle(fontSize: 8)` — directly exercising the new `DefaultTextStyle` merging across light and dark mode toggles!
4. **Modernize color alpha calls**:
   - Replace `.withAlpha(51)` / `.withAlpha(77)` in `_barColorButtons()` with `.withValues(alpha: 0.2)` / `.withValues(alpha: 0.3)`.

---

## 8. Documentation, Changelog & Repo Hygiene

### [`README.md`](../../README.md)
1. Update the **Customization** section:
   - Clarify that `ProgressBar` automatically picks up the app's ambient primary color (from `MaterialApp` or `CupertinoApp` via `DefaultSelectionStyle`) and text style (via `DefaultTextStyle`), with no dependency on Material or Cupertino.
   - Replace `.withAlpha(61)` with `.withValues(alpha: 0.24)`.
   - Show `ProgressBarTheme` (setting only `progressBarColor: Colors.red` so `thumbColor`, `baseBarColor`, `bufferedBarColor`, and `thumbGlowColor` derive automatically, rather than duplicating `thumbColor`).
   - Show `ProgressBarTheme.merge` for nested subtree overrides.
   - Add a short note on integrating with custom themes or overriding `TextSelectionThemeData.cursorColor` via `ProgressBarTheme` (e.g., inside `MaterialApp.builder` or your root widget).

### [`CHANGELOG.md`](../../CHANGELOG.md)
Update the `3.0.0` entry to accurately cover all breaking changes and additions:
- **Breaking**: Remove `package:flutter/material.dart` dependency in favor of `package:flutter/widgets.dart`.
- **Breaking**: Make visual styling fields on `ProgressBar` nullable (`barHeight`, `barCapShape`, `thumbRadius`, `thumbGlowRadius`, `thumbCanPaintOutsideBar`, `timeLabelPadding`) so omitted values defer to `ProgressBarTheme`.
- **Breaking**: Default `timeLabelTextStyle` now merges with `DefaultTextStyle.of(context).style` (and respects `MediaQuery.boldTextOf`) instead of replacing with `Theme.of(context).textTheme.bodyLarge`.
- **Breaking**: Bump minimum constraints to Dart `^3.6.0` and Flutter `>=3.27.0`.
- Automatically adopt ambient primary color from `DefaultSelectionStyle.of(context).cursorColor` (works out of the box with `MaterialApp` and `CupertinoApp`), falling back to `Color(0xFF2196F3)`.
- Add `ProgressBarTheme` (`of`, `maybeOf`, `merge`) and `ProgressBarThemeData` (`copyWith`, `merge`, `lerp`, `Diagnosticable`).
- Replace deprecated `withOpacity` calls with `withValues(alpha: ...)`.

### Git Hygiene ([`.gitignore`](../../.gitignore) & [`example/ios/.gitignore`](../../example/ios/.gitignore))
- Add `**/ios/Flutter/ephemeral/` to root `.gitignore` and `Flutter/ephemeral/` to `example/ios/.gitignore` so Xcode/SwiftPM ephemeral artifacts are not untracked or accidentally committed.

---

## 9. Verification & Test Plan

Expand [`test/audio_video_progress_bar_test.dart`](../../test/audio_video_progress_bar_test.dart) to cover all new and modified behaviors:

### Widget & Theme Tests
1. **`ProgressBarTheme` static & dynamic behavior**:
   - Applies all themed properties when omitted on `ProgressBar` (layout properties like `thumbRadius`, `barHeight`, `timeLabelLocation`, `timeLabelPadding`, `timeLabelTextStyle`; paint properties like `progressBarColor`, `baseBarColor`, `bufferedBarColor`, `thumbColor`, `thumbGlowColor`, `barCapShape` verified via `paints` matcher).
   - Widget properties override `ProgressBarTheme` values.
   - **Dynamic updates**: Changing `ProgressBarTheme.data` above a `const ProgressBar` updates the rendered size/colors without rebuilding the `ProgressBar` instance.
   - **`ProgressBarTheme.merge`**: Nested `ProgressBarTheme.merge` overrides only specified fields while preserving ancestor theme values (including merging `TextStyle` properties).
   - **`ProgressBarTheme.of` & `maybeOf`**: `maybeOf` returns `null` when absent; `of` returns `const ProgressBarThemeData()` when absent and the nearest theme data when present.
   - **`ProgressBarTheme.wrap`**: Wraps a child with the captured `ProgressBarThemeData`.
2. **Ambient `DefaultSelectionStyle` integration**:
   - `DefaultSelectionStyle(cursorColor: ...)` sets the default `progressBarColor` and derived `baseBarColor` (`0.24`), `bufferedBarColor` (`0.24`), `thumbColor`, and `thumbGlowColor` (`80 / 255`).
   - Dynamic updates to `DefaultSelectionStyle.cursorColor` update a `const ProgressBar`.
   - `ProgressBarTheme.progressBarColor` and `ProgressBar.progressBarColor` both take precedence over `DefaultSelectionStyle.cursorColor`.
   - Falls back to `Color(0xFF2196F3)` when no `DefaultSelectionStyle`, `ProgressBarTheme`, or `progressBarColor` is provided.
3. **Color derivation precedence**:
   - Setting only `progressBarColor` derives `baseBarColor`, `bufferedBarColor`, `thumbColor`, and `thumbGlowColor`.
   - Setting `thumbColor` independently derives `thumbGlowColor` from `thumbColor` while `baseBarColor`/`bufferedBarColor` derive from `progressBarColor`.
4. **`DefaultTextStyle` & `MediaQuery` merging**:
   - Inherits `DefaultTextStyle` font size (verified by widget height) and updates dynamically when `DefaultTextStyle` changes.
   - Partial `timeLabelTextStyle` (on widget or in `ProgressBarThemeData`) merges with `DefaultTextStyle` rather than dropping inherited properties.
   - `TextStyle(inherit: false, ...)` replaces `DefaultTextStyle` instead of merging.
   - Respects `MediaQuery(data: MediaQueryData(boldText: true))`.
5. **Unit tests for `ProgressBarThemeData` & Diagnostics**:
   - `==`, `hashCode`, `copyWith`, `merge` (including `TextStyle` merge & `inherit: false`), `lerp` (`t = 0.0`, `t = 0.25`, `t = 0.5`, `t = 1.0`, `identical`, `null` endpoints).
   - `debugFillProperties` on both `ProgressBar` (omitted properties omitted / `EnumProperty` formatting) and `ProgressBarTheme` / `ProgressBarThemeData`.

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
