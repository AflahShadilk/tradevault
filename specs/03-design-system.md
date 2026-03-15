# TradeVault — Design System & Responsive Display

---

## 6. Responsive Display System

The app uses `responsive_display: ^1.0.0` as the single source of layout breakpoints. Every screen and widget queries the display context from this package and adapts its layout accordingly.

### 6.1 Breakpoints

| Name | Width Range | Layout Target |
|---|---|---|
| `mobile` | 0 – 599px | Single column, full-width cards |
| `tablet` | 600 – 1023px | Two-column layouts, side panels |
| `desktop` | 1024px+ | Three-column, persistent nav rail |

### 6.2 Responsive Wrapper Pattern

Every screen wraps its root in `ResponsiveDisplay` from the package. No raw `MediaQuery.of(context).size` calls appear anywhere in the codebase.

```dart
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveDisplay(
      mobile: const _DashboardMobileLayout(),
      tablet: const _DashboardTabletLayout(),
      desktop: const _DashboardDesktopLayout(),
    );
  }
}
```

### 6.3 Responsive Typography

Font sizes scale by display tier, defined once in `AppTypography`:

```dart
class AppTypography {
  static TextStyle headline(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveDisplay.value(context, mobile: 22, tablet: 26, desktop: 30),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );
  }

  static TextStyle metric(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveDisplay.value(context, mobile: 28, tablet: 34, desktop: 40),
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
```

### 6.4 Responsive Spacing

```dart
class Spacing {
  static double screenPadding(BuildContext context) =>
      ResponsiveDisplay.value(context, mobile: 16, tablet: 24, desktop: 40);

  static double cardGap(BuildContext context) =>
      ResponsiveDisplay.value(context, mobile: 12, tablet: 16, desktop: 20);
}
```

---

## 7. Design System (Dark FinTech)

### 7.1 Color Tokens

```dart
abstract class AppColors {
  // Backgrounds
  static const backgroundDeep     = Color(0xFF0B0E14);
  static const backgroundSurface  = Color(0xFF161B22);
  static const backgroundElevated = Color(0xFF1C2330);

  // Brand
  static const accentBlue      = Color(0xFF2979FF);
  static const accentBlueMuted = Color(0xFF1A3A7A);

  // Financial Signals
  static const profitGreen      = Color(0xFF00FF9D);
  static const profitGreenMuted = Color(0xFF003D26);
  static const lossRed          = Color(0xFFFF3B69);
  static const lossRedMuted     = Color(0xFF3D0016);

  // Text
  static const textPrimary   = Color(0xFFF0F4FF);
  static const textSecondary = Color(0xFF8A9BBF);
  static const textMuted     = Color(0xFF4A5568);

  // Borders
  static const borderSubtle = Color(0xFF252D3D);
  static const borderFocus  = Color(0xFF2979FF);

  // Semantic
  static const warning = Color(0xFFFFB547);
  static const info    = Color(0xFF38BDF8);
}
```

### 7.2 Light Theme Token Overrides

```dart
abstract class AppColorsLight {
  static const backgroundDeep     = Color(0xFFF0F4FF);
  static const backgroundSurface  = Color(0xFFFFFFFF);
  static const backgroundElevated = Color(0xFFE8EDF5);
  static const textPrimary        = Color(0xFF0B0E14);
  static const textSecondary      = Color(0xFF4A5568);
  static const borderSubtle       = Color(0xFFDDE3EE);
  // Financial signal colors remain identical — they are semantically fixed.
}
```

### 7.3 Typography Scale

**Font**: `Inter` (fintech standard). Loaded via `google_fonts`.

```dart
abstract class AppTypography {
  // Display — large metric numbers
  static const displayXL = TextStyle(fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1.5);
  static const displayL  = TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.0);

  // Heading
  static const headingL = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const headingM = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3);
  static const headingS = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);

  // Body
  static const bodyL = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);
  static const bodyM = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.6);

  // Label / Caption
  static const labelM  = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.4);
  static const caption = TextStyle(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.3);

  // Monospace — prices, times, ticket IDs
  static const mono       = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, fontWeight: FontWeight.w400);
  static const monoMedium = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, fontWeight: FontWeight.w600);
}
```

### 7.4 Elevation & Shadow System

```dart
abstract class AppShadows {
  static const cardLow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const cardMedium = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 20, offset: Offset(0, 6)),
  ];
  static const neonBlue = [
    BoxShadow(color: Color(0x402979FF), blurRadius: 16, spreadRadius: 1),
  ];
  static const neonGreen = [
    BoxShadow(color: Color(0x4000FF9D), blurRadius: 12, spreadRadius: 1),
  ];
  static const neonRed = [
    BoxShadow(color: Color(0x40FF3B69), blurRadius: 12, spreadRadius: 1),
  ];
}
```

### 7.5 Animation Constants

```dart
abstract class AppMotion {
  static const fast   = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 280);
  static const slow   = Duration(milliseconds: 480);
  static const xSlow = Duration(milliseconds: 800);

  static const enterCurve  = Curves.easeOut;
  static const exitCurve   = Curves.easeIn;
  static const bounceCurve = Curves.elasticOut;
  static const springCurve = Curves.fastOutSlowIn;
}
```
