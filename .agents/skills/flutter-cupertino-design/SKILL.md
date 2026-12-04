---
name: flutter-cupertino-design
description: Modern iOS 26 / Cupertino visual design system for Flutter apps including Liquid Glass aesthetics, SF Symbols / CupertinoIcons, Dynamic Type, haptics, dark/light mode, and iOS-native navigation and sheets. Use when designing or building Flutter UI screens, components, themes, or animations for iOS.
---
# Modern iOS Cupertino Design System

## Design Principles
- **Authentic iOS Feel:** Prefer `CupertinoPageScaffold`, `CupertinoSliverNavigationBar` (large titles that collapse on scroll), `CupertinoListSection.insetGrouped`, `CupertinoTabScaffold`, and `CupertinoSheetRoute` / `showCupertinoModalPopup`.
- **iOS 26 Liquid Glass & Depth:**
  - Use translucent blurred surfaces (`BackdropFilter` with `ImageFilter.blur(sigmaX: 20, sigmaY: 20)`) and subtle hairline borders (`0.5` logical px) for floating bars, controls, and cards.
  - Pair high-contrast foreground typography with soft, layered background surfaces (`CupertinoColors.systemGroupedBackground`, `secondarySystemGroupedBackground`).
- **Typography & Dynamic Type:**
  - Respect system text scaling (`MediaQuery.textScalerOf(context)`). Never clip text with fixed heights; use `Flexible` / `Expanded` and `maxLines` with `TextOverflow.ellipsis` only where intentional.
  - Use tabular figures (`fontFeatures: [FontFeature.tabularFigures()]`) for countdowns, alarms, timers, and prices so digits never jitter.
- **Haptic Feedback:**
  - Trigger `HapticFeedback.selectionClick()` on picker/segment/toggle changes.
  - Trigger `HapticFeedback.lightImpact()` or `mediumImpact()` on primary CTA taps and alarm toggles.
  - Trigger `HapticFeedback.heavyImpact()` or notification feedback on destructive/completion actions.
- **Dark & Light Mode:**
  - Always support both `Brightness.light` and `Brightness.dark`.
  - In `CupertinoApp.router`, derive `brightness` dynamically from `MediaQuery.platformBrightnessOf(context)` (plus optional user override) rather than hardcoding `Brightness.light`.
  - Use `CupertinoDynamicColor.withBrightness(...)` and `.resolveFrom(context)` instead of calling `.withValues(alpha: ...)` on dynamic colors or hardcoding `Colors.black` / `Colors.white`.
- **Touch Targets & Safe Areas:**
  - Minimum interactive target size: `44x44` logical pixels (Apple HIG).
  - Always respect `SafeArea` around bottom action bars, Dynamic Island / notch, and home indicator.