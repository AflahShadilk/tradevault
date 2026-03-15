# TradeVault — Professional Trading Journal
### Complete Product Specification Document
> **Stack**: Flutter · Antigravity · Supabase · `responsive_display: ^1.0.0`
> **Version**: 1.0.0 · **Build Target**: Android, iOS, Web

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Full Feature Set](#2-full-feature-set)
3. [App Architecture](#3-app-architecture-clean-architecture)
4. [Data Architecture](#4-data-architecture-supabase--postgresql)
5. [MT5 CSV Import Pipeline](#5-mt5-csv-import-pipeline)
6. [Responsive Display System](#6-responsive-display-system)
7. [Design System](#7-design-system-dark-fintech)
8. [Widget Library](#8-widget-library)
9. [Screen Breakdown](#9-screen-breakdown)
10. [State Management](#10-state-management-riverpod)
11. [Implementation Rules](#11-implementation-rules)
12. [Folder Structure](#12-folder-structure)
13. [Dependency Manifest](#13-dependency-manifest)
14. [Git Workflow](#14-git-workflow)
15. [Code Commenting Rules](#15-code-commenting-rules)

---

## 1. Project Overview

**TradeVault** is a production-grade, offline-capable mobile and web trading journal built for serious retail and professional traders. The app ingests MT5 trade history via CSV, provides deep analytics, and lets traders attach written reflections, screenshots, and emotional context to every trade — all within a unified dark FinTech aesthetic.

### Design Philosophy

| Principle | Description |
|---|---|
| **Zero AI-Looking Code** | Every class, method, and variable reads as if written by a senior Flutter engineer with a decade of fintech experience. No generated names, no redundant comments. |
| **Stateless by Default** | Every widget is `StatelessWidget` unless interactivity explicitly demands local state. Global state lives in Riverpod. |
| **One Design Language** | From micro-animations to color tokens to button press curves — one system, everywhere. |
| **Responsive First** | Every screen adapts between mobile, tablet, and desktop using `responsive_display: ^1.0.0`. |
| **Professional Grade** | The codebase can be handed to any senior Flutter developer and understood in under 20 minutes. |

---

## 2. Full Feature Set

### 2.1 Core Features

| # | Feature | Description |
|---|---|---|
| 1 | **MT5 CSV Import** | Parse and ingest the standard MT5 `Statement.csv` export with robust error handling. |
| 2 | **Manual Trade Entry** | Full form to log trades without CSV: symbol, type, lot, open/close price, time, P&L. |
| 3 | **Equity Curve** | Animated line chart showing account growth over time with drawdown shading. |
| 4 | **Dashboard Analytics** | Total P&L, win rate, profit factor, avg RRR, max drawdown, best/worst trades at a glance. |
| 5 | **Trade History Log** | Filterable, searchable, sortable list of all trades with inline profit chips. |
| 6 | **Trade Detail & Journal** | Per-trade detail screen with rich-text journal notes, emotion tagging, and photo attachment. |

### 2.2 Extended Features

| # | Feature | Description |
|---|---|---|
| 7 | **Performance Calendar** | Monthly heatmap view — each day coloured by net P&L. Tap a day to see its trades. |
| 8 | **Symbol Breakdown** | Per-symbol win rate, total profit, average holding time, and trade count. |
| 9 | **Session Tracker** | Identify London, New York, Tokyo, and Sydney overlap sessions per trade automatically. |
| 10 | **Risk Calculator** | Built-in lot-size calculator: account balance × risk% → lot size for a given stop-loss in pips. |
| 11 | **Drawdown Monitor** | Real-time running max drawdown, duration, and depth visualised as a dedicated widget. |
| 12 | **Streak Tracker** | Consecutive wins and losses shown on the dashboard for psychological awareness. |
| 13 | **Strategy Tags** | Tag trades with custom strategies (e.g., "Breakout", "Mean Reversion") and filter by tag. |
| 14 | **Emotion Logger** | Per-trade emotion scale (Calm → FOMO → Revenge) to surface psychological patterns. |
| 15 | **Trade Screenshot Attach** | Attach chart screenshots to individual trades stored in Supabase Storage. |
| 16 | **Weekly & Monthly Reports** | Auto-generated summary: P&L, best symbol, worst day, win rate — exportable as PDF. |
| 17 | **Goal Setting** | Set monthly profit targets. Progress ring shown on dashboard. |
| 18 | **Multi-Account Support** | Track multiple MT5 accounts separately with per-account analytics. |
| 19 | **Trade Replay Mode** | Step through trades chronologically to review decision-making in sequence. |
| 20 | **Dark / Light Theme Toggle** | Persist user theme preference locally. Both themes share the same token system. |
| 21 | **Notification Reminders** | Daily end-of-session reminder to log trades. |
| 22 | **Offline Mode** | Full read access when offline; writes queue and sync when connection is restored. |
| 23 | **CSV Export** | Export filtered trade data to a clean CSV for external spreadsheet analysis. |
| 24 | **Biometric Lock** | Optional Face ID / Fingerprint lock for privacy. |

---

## 3. App Architecture (Clean Architecture)

The codebase follows Uncle Bob's Clean Architecture adapted for Flutter with Riverpod. Three strict layers — Domain, Data, Presentation — communicate only through defined contracts.

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                       │
│         Screens · Widgets · Riverpod Notifiers              │
├─────────────────────────────────────────────────────────────┤
│                      DOMAIN LAYER                           │
│         Entities · Use Cases · Repository Interfaces        │
├─────────────────────────────────────────────────────────────┤
│                       DATA LAYER                            │
│      Models · Repository Impls · CSV Parser · Supabase      │
└─────────────────────────────────────────────────────────────┘
```

### 3.1 Domain Layer

Pure Dart. Zero Flutter imports. Zero external dependencies.

**Entities:**

```dart
/// A single closed trade from any MT5 account.
class Trade {
  final String id;
  final int ticketId;
  final String symbol;
  final TradeDirection direction;
  final double volume;
  final double openPrice;
  final double closePrice;
  final DateTime openTime;
  final DateTime closeTime;
  final double profit;
  final String? journalEntryId;

  const Trade({ ... });

  Duration get holdingDuration => closeTime.difference(openTime);
  bool get isProfitable => profit > 0;
  double get pipsGained => (closePrice - openPrice) * (direction == TradeDirection.buy ? 1 : -1);
}

enum TradeDirection { buy, sell }

/// Written reflection attached to a single trade.
class JournalEntry {
  final String id;
  final String tradeId;
  final String notes;
  final TradeEmotion emotion;
  final List<String> strategyTags;
  final List<String> screenshotUrls;
  final DateTime createdAt;

  const JournalEntry({ ... });
}

enum TradeEmotion { calm, confident, anxious, fearful, greedy, revengeful }
```

**Repository Interfaces:**

```dart
abstract class TradeRepository {
  Future<List<Trade>> fetchAll(String accountId);
  Future<Trade> fetchById(String id);
  Future<void> insertTrade(Trade trade);
  Future<void> insertMany(List<Trade> trades);
  Future<void> updateTrade(Trade trade);
  Future<void> deleteTrade(String id);
}

abstract class JournalRepository {
  Future<JournalEntry?> fetchForTrade(String tradeId);
  Future<void> saveEntry(JournalEntry entry);
  Future<void> deleteEntry(String id);
}
```

**Use Cases:**

```dart
class ImportTradesFromCsv {
  final TradeRepository repository;
  const ImportTradesFromCsv(this.repository);
  Future<int> execute(String csvContent, String accountId) async { ... }
}

class ComputeAccountMetrics {
  const ComputeAccountMetrics();
  AccountMetrics execute(List<Trade> trades) { ... }
}

class FilterAndSortTrades {
  const FilterAndSortTrades();
  List<Trade> execute(List<Trade> trades, TradeFilter filter) { ... }
}
```

### 3.2 Data Layer

```dart
/// Converts between Trade entity, Supabase JSON map, and MT5 CSV row.
class TradeModel extends Trade {
  factory TradeModel.fromCsvRow(Map<String, String> row) { ... }
  factory TradeModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
}
```

### 3.3 Presentation Layer

- **Screens**: Compose widgets. Call providers. Zero business logic.
- **Notifiers**: Extend `AsyncNotifier<T>`. Own state transitions.
- **Widgets**: Purely compositional. Accept typed parameters. No `ref.read` inside widgets unless top-level.

---

## 4. Data Architecture (Supabase / PostgreSQL)

### 4.1 Schema

```sql
-- Users are managed by Supabase Auth.
-- Profile extends the auth.users table.

create table profiles (
  id            uuid primary key references auth.users(id),
  display_name  text,
  currency      text default 'USD',
  theme         text default 'dark',
  created_at    timestamptz default now()
);

create table accounts (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references profiles(id) on delete cascade,
  label           text not null,           -- e.g. "Main Prop Account"
  broker          text,
  starting_balance decimal(18, 2) not null,
  currency        text default 'USD',
  created_at      timestamptz default now()
);

create table trades (
  id            uuid primary key default gen_random_uuid(),
  account_id    uuid not null references accounts(id) on delete cascade,
  ticket_id     bigint not null,
  symbol        text not null,
  direction     text not null check (direction in ('buy', 'sell')),
  volume        decimal(10, 2) not null,
  open_price    decimal(18, 5) not null,
  close_price   decimal(18, 5) not null,
  open_time     timestamptz not null,
  close_time    timestamptz not null,
  profit        decimal(18, 2) not null,
  commission    decimal(18, 2) default 0,
  swap          decimal(18, 2) default 0,
  created_at    timestamptz default now(),
  unique (account_id, ticket_id)
);

create table journal_entries (
  id              uuid primary key default gen_random_uuid(),
  trade_id        uuid not null references trades(id) on delete cascade,
  notes           text,
  emotion         text check (emotion in ('calm','confident','anxious','fearful','greedy','revengeful')),
  screenshot_urls text[] default '{}',
  created_at      timestamptz default now(),
  updated_at      timestamptz default now()
);

create table strategy_tags (
  id    uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  label text not null,
  color text not null  -- hex color string
);

create table trade_tags (
  trade_id   uuid references trades(id) on delete cascade,
  tag_id     uuid references strategy_tags(id) on delete cascade,
  primary key (trade_id, tag_id)
);

create table monthly_goals (
  id          uuid primary key default gen_random_uuid(),
  account_id  uuid not null references accounts(id) on delete cascade,
  year        int not null,
  month       int not null check (month between 1 and 12),
  target_pnl  decimal(18, 2) not null,
  unique (account_id, year, month)
);
```

### 4.2 Row-Level Security

```sql
-- All tables: users only access their own data.
alter table accounts enable row level security;
create policy "User owns account" on accounts
  using (user_id = auth.uid());

alter table trades enable row level security;
create policy "User owns trades" on trades
  using (account_id in (select id from accounts where user_id = auth.uid()));
```

### 4.3 Realtime & Offline Strategy

- **Supabase Realtime** subscribed on the `trades` table for cross-device sync.
- **SQLite (drift)** local database mirrors the schema for full offline read/write.
- A `SyncQueue` processes pending writes when connectivity is restored.

---

## 5. MT5 CSV Import Pipeline

### 5.1 MT5 Column Mapping

| MT5 Export Header | App Field | Parsing Logic |
|---|---|---|
| `Ticket` | `ticket_id` | `int.parse(value)` |
| `Open Time` | `open_time` | Format: `yyyy.MM.dd HH:mm:ss` |
| `Type` | `direction` | `0` → `buy`, `1` → `sell` |
| `Volume` | `volume` | `double.parse(value)` |
| `Item` | `symbol` | Trim whitespace |
| `Open Price` | `open_price` | `double.parse(value)` |
| `Close Price` | `close_price` | `double.parse(value)` |
| `Close Time` | `close_time` | Format: `yyyy.MM.dd HH:mm:ss` |
| `Profit` | `profit` | Strip `$`, `€`, `,` before parsing |
| `Commission` | `commission` | Strip currency symbols |
| `Swap` | `swap` | Strip currency symbols |

### 5.2 Parser Implementation

```dart
class MT5CsvParser {
  static const _dateFormat = DateFormat('yyyy.MM.dd HH:mm:ss');

  List<TradeModel> parse(String csvContent) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvContent);
    final headers = rows.first.map((h) => h.toString().trim()).toList();

    return rows.skip(1)
        .where(_isClosedTradeRow)
        .map((row) => _rowToModel(headers, row))
        .toList();
  }

  bool _isClosedTradeRow(List<dynamic> row) {
    // MT5 exports include balance lines; exclude them.
    return row.length > 3 && row[2].toString().trim() != 'balance';
  }

  TradeModel _rowToModel(List<String> headers, List<dynamic> row) {
    final map = Map.fromIterables(headers, row.map((v) => v.toString()));
    return TradeModel.fromCsvRow(map);
  }

  double _parseDecimal(String raw) {
    return double.parse(raw.replaceAll(RegExp(r'[^\d.\-]'), ''));
  }

  DateTime _parseDateTime(String raw) {
    return _dateFormat.parse(raw.trim());
  }
}
```

### 5.3 Import UX Flow

```
User taps "Import CSV"
        │
        ▼
   FilePicker opens
        │
        ▼
 File validated (extension, size < 10MB)
        │
  ┌─────┴────────┐
  │ Invalid file │
  └──────────────┘
        │  Valid
        ▼
 MT5CsvParser.parse(content)
        │
        ▼
 Preview screen: shows count of trades,
 date range, estimated P&L. User confirms.
        │
        ▼
 ImportTradesFromCsv.execute(content, accountId)
        │
        ▼
 Duplicate tickets silently skipped
        │
        ▼
 Success toast with trade count inserted
```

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
// ✅ Correct usage throughout the app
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
  // ── Backgrounds ─────────────────────────────────────────
  static const backgroundDeep   = Color(0xFF0B0E14); // Page background
  static const backgroundSurface = Color(0xFF161B22); // Card / sheet surface
  static const backgroundElevated = Color(0xFF1C2330); // Input, elevated card

  // ── Brand ───────────────────────────────────────────────
  static const accentBlue      = Color(0xFF2979FF); // Primary action, links
  static const accentBlueMuted = Color(0xFF1A3A7A); // Disabled / muted button

  // ── Financial Signals ───────────────────────────────────
  static const profitGreen     = Color(0xFF00FF9D); // Profit values, up arrows
  static const profitGreenMuted = Color(0xFF003D26); // Profit chip background
  static const lossRed         = Color(0xFFFF3B69); // Loss values, down arrows
  static const lossRedMuted    = Color(0xFF3D0016);  // Loss chip background

  // ── Text ────────────────────────────────────────────────
  static const textPrimary     = Color(0xFFF0F4FF); // Headings, main values
  static const textSecondary   = Color(0xFF8A9BBF); // Labels, captions
  static const textMuted       = Color(0xFF4A5568); // Placeholder, disabled

  // ── Borders & Dividers ──────────────────────────────────
  static const borderSubtle    = Color(0xFF252D3D); // Card border, divider
  static const borderFocus     = Color(0xFF2979FF); // Input focus ring

  // ── Semantic ────────────────────────────────────────────
  static const warning         = Color(0xFFFFB547);
  static const info            = Color(0xFF38BDF8);
}
```

### 7.2 Light Theme Token Overrides

```dart
abstract class AppColorsLight {
  static const backgroundDeep    = Color(0xFFF0F4FF);
  static const backgroundSurface = Color(0xFFFFFFFF);
  static const backgroundElevated = Color(0xFFE8EDF5);
  static const textPrimary       = Color(0xFF0B0E14);
  static const textSecondary     = Color(0xFF4A5568);
  static const borderSubtle      = Color(0xFFDDE3EE);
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
  static const headingL  = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const headingM  = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3);
  static const headingS  = TextStyle(fontSize: 17, fontWeight: FontWeight.w600);

  // Body
  static const bodyL     = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);
  static const bodyM     = TextStyle(fontSize: 13, fontWeight: FontWeight.w400, height: 1.6);

  // Label / Caption
  static const labelM    = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.4);
  static const caption   = TextStyle(fontSize: 11, fontWeight: FontWeight.w400, letterSpacing: 0.3);

  // Monospace — prices, times, ticket IDs
  static const mono      = TextStyle(fontFamily: 'JetBrainsMono', fontSize: 13, fontWeight: FontWeight.w400);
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
  static const fast    = Duration(milliseconds: 150);
  static const normal  = Duration(milliseconds: 280);
  static const slow    = Duration(milliseconds: 480);
  static const xSlow  = Duration(milliseconds: 800);

  static const enterCurve  = Curves.easeOut;
  static const exitCurve   = Curves.easeIn;
  static const bounceCurve = Curves.elasticOut;
  static const springCurve = Curves.fastOutSlowIn;
}
```

---

## 8. Widget Library

All widgets live in `lib/presentation/widgets/`. Every widget is `const`-constructible, `StatelessWidget` by default, and named after what it **is** — not what it does internally.

> **Naming rule**: No method or helper inside a widget class may be prefixed with `_build`, `_show`, `_render`, or `_make`. Name them for what they produce: `profitChip()`, `headerRow()`, `emptyState()`, etc.

---

### 8.1 GlassCard

The fundamental surface container used everywhere in the app.

```dart
/// A frosted-glass surface card with optional neon border accent.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accentBorderColor;
  final double borderRadius;
  final List<BoxShadow>? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.accentBorderColor,
    this.borderRadius = 16,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentBorderColor ?? AppColors.borderSubtle,
          width: accentBorderColor != null ? 1.5 : 1.0,
        ),
        boxShadow: shadow ?? AppShadows.cardLow,
      ),
      child: child,
    );
  }
}
```

---

### 8.2 MetricBox

Displays a single KPI: a label and a prominent value with optional trend arrow.

```dart
/// A KPI tile: label on top, large metric value below, optional trend indicator.
class MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final TrendDirection? trend;
  final String? subtext;

  const MetricBox({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
    this.trend,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelM.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(value, style: AppTypography.displayL.copyWith(color: valueColor)),
              if (trend != null) ...[
                const SizedBox(width: 8),
                trendIndicator(),
              ],
            ],
          ),
          if (subtext != null) ...[
            const SizedBox(height: 4),
            Text(subtext!, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget trendIndicator() {
    final isUp = trend == TrendDirection.up;
    return Icon(
      isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
      color: isUp ? AppColors.profitGreen : AppColors.lossRed,
      size: 18,
    );
  }
}

enum TrendDirection { up, down }
```

---

### 8.3 ProfitChip

Inline coloured badge for displaying profit or loss values.

```dart
/// A compact colour-coded chip that shows a profit or loss figure.
class ProfitChip extends StatelessWidget {
  final double amount;
  final String currencySymbol;

  const ProfitChip({
    super.key,
    required this.amount,
    this.currencySymbol = '\$',
  });

  bool get _isProfit => amount >= 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _isProfit ? AppColors.profitGreenMuted : AppColors.lossRedMuted,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (_isProfit ? AppColors.profitGreen : AppColors.lossRed).withOpacity(0.3),
        ),
      ),
      child: Text(
        '${_isProfit ? '+' : ''}$currencySymbol${amount.toStringAsFixed(2)}',
        style: AppTypography.monoMedium.copyWith(
          color: _isProfit ? AppColors.profitGreen : AppColors.lossRed,
        ),
      ),
    );
  }
}
```

---

### 8.4 TradeDirectionBadge

Small badge showing BUY or SELL with colour and icon.

```dart
/// Displays a trade direction (BUY/SELL) as a colour-coded pill badge.
class TradeDirectionBadge extends StatelessWidget {
  final TradeDirection direction;

  const TradeDirectionBadge({super.key, required this.direction});

  bool get _isBuy => direction == TradeDirection.buy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _isBuy
            ? AppColors.accentBlue.withOpacity(0.15)
            : AppColors.lossRed.withOpacity(0.15),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 11,
            color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
          ),
          const SizedBox(width: 4),
          Text(
            _isBuy ? 'BUY' : 'SELL',
            style: AppTypography.labelM.copyWith(
              color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### 8.5 PrimaryButton

The main call-to-action button with a press-scale animation.

```dart
/// The primary action button. Press animates a 0.95x scale for tactile feedback.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isDisabled;
  final IconData? leadingIcon;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.width,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.springCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void handleTap() {
    if (widget.isLoading || widget.isDisabled) return;
    _controller.forward().then((_) {
      _controller.reverse();
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isDisabled
                ? AppColors.accentBlueMuted
                : AppColors.accentBlue,
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isDisabled ? null : AppShadows.neonBlue,
          ),
          child: Row(
            mainAxisSize: widget.width != null ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textPrimary,
                  ),
                )
              else ...[
                if (widget.leadingIcon != null) ...[
                  Icon(widget.leadingIcon, size: 18, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                ],
                Text(widget.label, style: AppTypography.headingS.copyWith(
                  color: AppColors.textPrimary,
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### 8.6 GhostButton

Secondary / destructive action button with border only.

```dart
/// A borderline button for secondary and destructive actions.
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? borderColor;
  final Color? labelColor;
  final IconData? leadingIcon;

  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.borderColor,
    this.labelColor,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBorder = borderColor ?? AppColors.borderSubtle;
    final resolvedLabel = labelColor ?? AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: resolvedBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 16, color: resolvedLabel),
              const SizedBox(width: 6),
            ],
            Text(label, style: AppTypography.headingS.copyWith(color: resolvedLabel)),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.7 AppDatePicker

A custom date-picker input that uses the app's theme — no default Material calendar styling.

```dart
/// A tappable date field that opens a styled bottom-sheet calendar.
class AppDatePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String placeholder;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const AppDatePicker({
    super.key,
    required this.onDateSelected,
    this.selectedDate,
    this.placeholder = 'Select date',
    this.firstDate,
    this.lastDate,
  });

  String formattedDate() {
    if (selectedDate == null) return placeholder;
    return DateFormat('dd MMM yyyy').format(selectedDate!);
  }

  Future<void> openCalendar(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.backgroundSurface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) onDateSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openCalendar(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedDate(),
              style: AppTypography.bodyM.copyWith(
                color: selectedDate != null ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.8 AppTimePicker

```dart
/// A tappable time field that opens a themed time picker dialog.
class AppTimePicker extends StatelessWidget {
  final TimeOfDay? selectedTime;
  final ValueChanged<TimeOfDay> onTimeSelected;
  final String placeholder;

  const AppTimePicker({
    super.key,
    required this.onTimeSelected,
    this.selectedTime,
    this.placeholder = 'Select time',
  });

  String formattedTime() {
    if (selectedTime == null) return placeholder;
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> openTimePicker(BuildContext context) async {
    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.backgroundSurface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) onTimeSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openTimePicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_outlined, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedTime(),
              style: AppTypography.mono.copyWith(
                color: selectedTime != null ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.9 AppTextField

Consistent text input for all forms in the app.

```dart
/// A styled text field consistent with the app's dark surface language.
class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final IconData? trailingIcon;
  final bool obscureText;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.trailingIcon,
    this.obscureText = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelM.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          obscureText: obscureText,
          maxLines: maxLines,
          style: AppTypography.bodyL.copyWith(color: AppColors.textPrimary),
          cursorColor: AppColors.accentBlue,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyM.copyWith(color: AppColors.textMuted),
            suffixIcon: trailingIcon != null
                ? Icon(trailingIcon, color: AppColors.textSecondary, size: 18)
                : null,
            filled: true,
            fillColor: AppColors.backgroundElevated,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.borderFocus, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.lossRed),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.lossRed, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          ),
        ),
      ],
    );
  }
}
```

---

### 8.10 TradeLogTile

The list item used in the Trade History screen.

```dart
/// A single row in the trade history list. Shows symbol, direction, time held, and P&L.
class TradeLogTile extends StatelessWidget {
  final Trade trade;
  final VoidCallback onTap;

  const TradeLogTile({super.key, required this.trade, required this.onTap});

  String holdingLabel() {
    final duration = trade.holdingDuration;
    if (duration.inDays > 0) return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    if (duration.inHours > 0) return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            symbolAvatar(),
            const SizedBox(width: 12),
            Expanded(child: tradeInfo()),
            ProfitChip(amount: trade.profit),
          ],
        ),
      ),
    );
  }

  Widget symbolAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      alignment: Alignment.center,
      child: Text(
        trade.symbol.length > 3 ? trade.symbol.substring(0, 3) : trade.symbol,
        style: AppTypography.labelM.copyWith(
          color: AppColors.textPrimary,
          letterSpacing: 0,
        ),
      ),
    );
  }

  Widget tradeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(trade.symbol, style: AppTypography.headingS.copyWith(color: AppColors.textPrimary)),
            const SizedBox(width: 8),
            TradeDirectionBadge(direction: trade.direction),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Text(
              DateFormat('dd MMM · HH:mm').format(trade.openTime),
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(width: 8),
            Text(
              '· ${ holdingLabel()}',
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
```

---

### 8.11 CsvDropZone

The file-import target area.

```dart
/// A dashed-border drop zone for MT5 CSV file imports.
class CsvDropZone extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDragging;

  const CsvDropZone({super.key, required this.onTap, this.isDragging = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enterCurve,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: isDragging
              ? AppColors.accentBlue.withOpacity(0.08)
              : AppColors.backgroundSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDragging ? AppColors.accentBlue : AppColors.borderSubtle,
            width: isDragging ? 1.5 : 1.0,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.upload_file_outlined,
              size: 40,
              color: isDragging ? AppColors.accentBlue : AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Import MT5 Statement',
              style: AppTypography.headingM.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to browse or drop your CSV file here',
              style: AppTypography.bodyM.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### 8.12 EmotionSelector

Horizontal scrollable chip row for selecting trade emotion.

```dart
/// A horizontally scrollable set of emotion chips for per-trade annotation.
class EmotionSelector extends StatelessWidget {
  final TradeEmotion? selected;
  final ValueChanged<TradeEmotion> onSelected;

  const EmotionSelector({super.key, required this.onSelected, this.selected});

  static const _options = [
    (TradeEmotion.calm,       '😌 Calm'),
    (TradeEmotion.confident,  '💪 Confident'),
    (TradeEmotion.anxious,    '😰 Anxious'),
    (TradeEmotion.fearful,    '😨 Fearful'),
    (TradeEmotion.greedy,     '🤑 Greedy'),
    (TradeEmotion.revengeful, '😤 Revenge'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _options.map((option) {
          final (emotion, label) = option;
          final isActive = selected == emotion;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(emotion),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.accentBlue.withOpacity(0.15) : AppColors.backgroundElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? AppColors.accentBlue : AppColors.borderSubtle,
                    width: isActive ? 1.5 : 1.0,
                  ),
                ),
                child: Text(label, style: AppTypography.bodyM.copyWith(
                  color: isActive ? AppColors.accentBlue : AppColors.textSecondary,
                )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
```

---

### 8.13 ProgressRing

Used for the monthly goal tracker on the dashboard.

```dart
/// A circular progress ring that animates to a completion percentage.
class ProgressRing extends StatelessWidget {
  final double progress;  // 0.0 → 1.0
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color fillColor;
  final Widget? center;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 80,
    this.strokeWidth = 6,
    this.trackColor = AppColors.borderSubtle,
    this.fillColor = AppColors.accentBlue,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress.clamp(0.0, 1.0)),
            duration: AppMotion.slow,
            curve: AppMotion.springCurve,
            builder: (context, value, _) => CustomPaint(
              size: Size(size, size),
              painter: _RingPainter(
                progress: value,
                strokeWidth: strokeWidth,
                trackColor: trackColor,
                fillColor: fillColor,
              ),
            ),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color fillColor;

  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()
      ..color = fillColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
```

---

### 8.14 SectionHeader

Consistent section title row with optional action button.

```dart
/// A section heading row with an optional trailing action link.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTypography.headingM.copyWith(color: AppColors.textPrimary)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionLabel!,
              style: AppTypography.labelM.copyWith(color: AppColors.accentBlue),
            ),
          ),
      ],
    );
  }
}
```

---

### 8.15 AppSnackBar (Toast Utility)

Centralised snack bar caller — used everywhere instead of raw `ScaffoldMessenger`.

```dart
/// Displays a globally consistent snack bar. Call from anywhere in the app.
abstract class AppSnackBar {
  static void success(BuildContext context, String message) {
    _show(context, message, AppColors.profitGreen, Icons.check_circle_outline);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, AppColors.lossRed, Icons.error_outline);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, AppColors.accentBlue, Icons.info_outline);
  }

  static void _show(BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: AppTypography.bodyM.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        backgroundColor: AppColors.backgroundSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withOpacity(0.4)),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
```

---

## 9. Screen Breakdown

### 9.1 Screen Inventory

| Screen | Route | Description |
|---|---|---|
| `SplashScreen` | `/` | Animated logo splash with auth check |
| `OnboardingScreen` | `/onboarding` | 3-step onboarding for new users |
| `AuthScreen` | `/auth` | Email/password + Google sign-in |
| `DashboardScreen` | `/dashboard` | KPI cards, equity curve, goal ring |
| `TradeHistoryScreen` | `/trades` | Filterable, searchable list of all trades |
| `TradeDetailScreen` | `/trades/:id` | Full trade details + journal entry form |
| `ManualTradeScreen` | `/trades/new` | Form to manually log a trade |
| `ImportScreen` | `/import` | CSV drop zone + import progress |
| `CalendarScreen` | `/calendar` | Monthly P&L heatmap |
| `SymbolsScreen` | `/symbols` | Per-symbol analytics breakdown |
| `RiskCalculatorScreen` | `/calculator` | Lot-size risk calculator |
| `ReportsScreen` | `/reports` | Weekly/monthly report viewer + PDF export |
| `GoalsScreen` | `/goals` | Set and track monthly profit targets |
| `SettingsScreen` | `/settings` | Theme, account, notifications, biometrics |

### 9.2 Navigation

- **Mobile**: `BottomNavigationBar` with 5 tabs (Dashboard, Trades, Calendar, Reports, Settings).
- **Tablet / Desktop**: Persistent `NavigationRail` on the left side with labels.
- **Router**: `go_router` with typed routes. No `Navigator.push` calls directly in widgets.

---

## 10. State Management (Riverpod)

All state is managed through **Riverpod 2** with `AsyncNotifier`.

### 10.1 Provider Map

```dart
// Authenticated user
final sessionProvider = StreamProvider<User?>((ref) {
  return supabase.auth.onAuthStateChange.map((e) => e.session?.user);
});

// All trades for the active account
final tradesProvider = AsyncNotifierProvider<TradesNotifier, List<Trade>>(
  TradesNotifier.new,
);

// Active filter applied to trade list
final tradeFilterProvider = StateProvider<TradeFilter>((ref) => TradeFilter.empty());

// Filtered + sorted trades — derived
final filteredTradesProvider = Provider<List<Trade>>((ref) {
  final trades = ref.watch(tradesProvider).valueOrNull ?? [];
  final filter = ref.watch(tradeFilterProvider);
  return const FilterAndSortTrades().execute(trades, filter);
});

// Computed account metrics
final accountMetricsProvider = Provider<AccountMetrics?>((ref) {
  final trades = ref.watch(tradesProvider).valueOrNull;
  if (trades == null) return null;
  return const ComputeAccountMetrics().execute(trades);
});
```

### 10.2 Notifier Example

```dart
class TradesNotifier extends AsyncNotifier<List<Trade>> {
  @override
  Future<List<Trade>> build() async {
    final accountId = ref.watch(activeAccountProvider).id;
    return ref.read(tradeRepositoryProvider).fetchAll(accountId);
  }

  Future<void> importFromCsv(String csvContent) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final accountId = ref.read(activeAccountProvider).id;
      await ref.read(importTradesProvider).execute(csvContent, accountId);
      return ref.read(tradeRepositoryProvider).fetchAll(accountId);
    });
  }

  Future<void> deleteTrade(String id) async {
    await ref.read(tradeRepositoryProvider).deleteTrade(id);
    state = AsyncData(state.valueOrNull?.where((t) => t.id != id).toList() ?? []);
  }
}
```

---

## 11. Implementation Rules

### 11.1 The Stateless Build Contract

Every `Widget.build()` method must follow these laws without exception:

1. **No variable declaration inside `build`** — all values come from constructor parameters, inherited theme, or watched providers.
2. **No logic inside `build`** — no arithmetic, no list filtering, no string formatting beyond `DateFormat`. All of this belongs in the Notifier or Use Case.
3. **No anonymous functions for complex operations** — extract to named methods on the class.
4. **No raw colour literals** — always use `AppColors.*`.
5. **No raw `TextStyle` literals** — always use `AppTypography.*`.
6. **No raw `Duration` literals** — always use `AppMotion.*`.

### 11.2 Widget Naming Rules

| ❌ Forbidden | ✅ Required |
|---|---|
| `_buildHeader()` | `headerRow()` |
| `_showProfitChip()` | `profitChip()` |
| `_renderEmptyState()` | `emptyState()` |
| `_makeAvatar()` | `symbolAvatar()` |
| `buildCard(trade)` | `tradeCard(trade)` |

### 11.3 File Naming Convention

All files use `snake_case`. One class per file. Barrel exports via `index.dart` per folder.

```
trade_log_tile.dart         ✅
TradeLogTile.dart           ❌
trade_log_tile_widget.dart  ❌
```

### 11.4 Responsive Rules

- **Never** call `MediaQuery.of(context).size` directly in any widget.
- **Always** use `ResponsiveDisplay.value(context, mobile: ..., tablet: ..., desktop: ...)` from `responsive_display: ^1.0.0`.
- Layout decisions (column count, padding, font size) resolve at the `ResponsiveDisplay` level only.

### 11.5 Antigravity Build Pattern

Every screen using Antigravity follows this structure:

```dart
class TradeHistoryScreen extends StatelessWidget {
  const TradeHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Antigravity layout context
    return ResponsiveDisplay(
      mobile: const _MobileLayout(),
      tablet: const _TabletLayout(),
      desktop: const _DesktopLayout(),
    );
  }
}

// Private layout classes — one per breakpoint
class _MobileLayout extends ConsumerWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trades = ref.watch(filteredTradesProvider);
    return ListView.separated(
      padding: EdgeInsets.all(Spacing.screenPadding(context)),
      itemCount: trades.length,
      separatorBuilder: (_, __) => SizedBox(height: Spacing.cardGap(context)),
      itemBuilder: (context, i) => TradeLogTile(
        trade: trades[i],
        onTap: () => context.go('/trades/${trades[i].id}'),
      ),
    );
  }
}
```

---

## 12. Folder Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── app_shadows.dart
│   │   └── app_motion.dart
│   ├── extensions/
│   │   ├── datetime_ext.dart
│   │   └── double_ext.dart
│   ├── theme/
│   │   ├── app_theme.dart         # ThemeData builder for dark + light
│   │   └── theme_provider.dart
│   └── utils/
│       ├── currency_formatter.dart
│       └── session_resolver.dart  # Determines trading session per trade
│
├── domain/
│   ├── entities/
│   │   ├── trade.dart
│   │   ├── journal_entry.dart
│   │   ├── account_metrics.dart
│   │   └── monthly_goal.dart
│   ├── repositories/
│   │   ├── trade_repository.dart
│   │   ├── journal_repository.dart
│   │   └── account_repository.dart
│   └── usecases/
│       ├── import_trades_from_csv.dart
│       ├── compute_account_metrics.dart
│       ├── filter_and_sort_trades.dart
│       └── compute_equity_curve.dart
│
├── data/
│   ├── models/
│   │   ├── trade_model.dart
│   │   └── journal_entry_model.dart
│   ├── parsers/
│   │   └── mt5_csv_parser.dart
│   ├── repositories/
│   │   ├── trade_repository_impl.dart
│   │   ├── journal_repository_impl.dart
│   │   └── account_repository_impl.dart
│   ├── local/
│   │   └── drift_database.dart    # SQLite via drift
│   └── remote/
│       └── supabase_client.dart
│
└── presentation/
    ├── widgets/
    │   ├── glass_card.dart
    │   ├── metric_box.dart
    │   ├── profit_chip.dart
    │   ├── trade_direction_badge.dart
    │   ├── primary_button.dart
    │   ├── ghost_button.dart
    │   ├── app_date_picker.dart
    │   ├── app_time_picker.dart
    │   ├── app_text_field.dart
    │   ├── trade_log_tile.dart
    │   ├── csv_drop_zone.dart
    │   ├── emotion_selector.dart
    │   ├── progress_ring.dart
    │   ├── section_header.dart
    │   ├── app_snack_bar.dart
    │   └── index.dart             # Barrel export
    │
    ├── providers/
    │   ├── trades_notifier.dart
    │   ├── journal_notifier.dart
    │   └── session_provider.dart
    │
    └── screens/
        ├── splash/
        ├── onboarding/
        ├── auth/
        ├── dashboard/
        ├── trade_history/
        ├── trade_detail/
        ├── manual_trade/
        ├── import/
        ├── calendar/
        ├── symbols/
        ├── risk_calculator/
        ├── reports/
        ├── goals/
        └── settings/
```

---

## 13. Dependency Manifest

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Responsiveness
  responsive_display: ^1.0.0

  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^13.2.0

  # Backend
  supabase_flutter: ^2.5.0

  # Local Database (Offline)
  drift: ^2.18.0
  sqlite3_flutter_libs: ^0.5.23

  # CSV Parsing
  csv: ^6.0.0

  # Charts
  fl_chart: ^0.68.0

  # Typography
  google_fonts: ^6.2.1

  # File Handling
  file_picker: ^8.0.7
  image_picker: ^1.1.2
  path_provider: ^2.1.3

  # PDF Export
  pdf: ^3.11.0
  printing: ^5.13.1

  # Notifications
  flutter_local_notifications: ^17.2.2

  # Biometrics
  local_auth: ^2.3.0

  # Utilities
  intl: ^0.19.0
  uuid: ^4.4.0
  equatable: ^2.0.5
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.0
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  drift_dev: ^2.18.0
  flutter_lints: ^4.0.0
```

---

## 14. Git Workflow

Every feature in this app lives on its own branch. Nothing goes directly into `main`. Every branch is finished, committed, and then handed to the owner for review before merging. This section is the exact contract Antigravity follows when building each feature.

---

### 14.1 Branch Naming Convention

Branches follow a flat, readable naming pattern. No slashes inside the feature name itself. Lowercase only. Hyphens for spaces.

```
feature/<feature-name>
fix/<short-description>
chore/<task-name>
```

**Full branch list — one per feature:**

| Branch Name | Feature |
|---|---|
| `feature/project-setup` | Flutter project init, folder structure, pubspec, theme tokens |
| `feature/supabase-schema` | All SQL migrations, RLS policies, storage buckets |
| `feature/domain-layer` | Trade, JournalEntry entities + all repository interfaces |
| `feature/data-layer` | TradeModel, MT5CsvParser, TradeRepositoryImpl, drift database |
| `feature/auth-screen` | Email/password + Google sign-in screens |
| `feature/onboarding` | 3-step onboarding flow for new users |
| `feature/widget-library` | All 15 shared widgets: GlassCard, MetricBox, PrimaryButton, etc. |
| `feature/dashboard-screen` | KPI cards, equity curve chart, goal ring, streak tracker |
| `feature/trade-history-screen` | Filterable/searchable trade list, filter chips, sort |
| `feature/trade-detail-screen` | Trade stats, journal notes, emotion selector, screenshot attach |
| `feature/manual-trade-entry` | Manual trade form with validation |
| `feature/csv-import` | CsvDropZone, MT5 parser, import preview, duplicate handling |
| `feature/performance-calendar` | Monthly P&L heatmap calendar view |
| `feature/symbol-breakdown` | Per-symbol analytics with horizontal bar charts |
| `feature/session-tracker` | Auto-detect London/NY/Tokyo/Sydney session per trade |
| `feature/risk-calculator` | Lot-size calculator screen |
| `feature/drawdown-monitor` | Running drawdown widget and depth visualisation |
| `feature/streak-tracker` | Win/loss streak widget on dashboard |
| `feature/strategy-tags` | Custom tag creation, trade tagging, tag filter |
| `feature/emotion-logger` | Per-trade emotion chip selector and storage |
| `feature/screenshot-attach` | Image picker + Supabase Storage upload per trade |
| `feature/weekly-monthly-reports` | Auto-generated reports + PDF export |
| `feature/goal-setting` | Monthly target form + progress ring on dashboard |
| `feature/multi-account` | Account switcher, per-account data isolation |
| `feature/trade-replay` | Chronological trade replay mode |
| `feature/theme-toggle` | Dark/light theme switch, persisted preference |
| `feature/notifications` | Daily reminder notification setup |
| `feature/offline-mode` | Drift sync queue, offline read, write buffering |
| `feature/csv-export` | Filtered trade data export to CSV |
| `feature/biometric-lock` | Face ID / fingerprint lock on app open |

---

### 14.2 The Exact Workflow — Step by Step

When Antigravity starts any feature, it follows this sequence without exception:

**Step 1 — Create the branch from main**
```bash
git checkout main
git pull origin main
git checkout -b feature/<feature-name>
```

**Step 2 — Build the feature**

Write all code for this feature. No code from other features touches this branch. Scope is strict.

**Step 3 — Commit when the feature is complete**

Commit message format: `type(scope): short description in plain English`

```bash
git add .
git commit -m "feat(dashboard): add equity curve with drawdown shading"
```

Commit types:
- `feat` — new feature code
- `fix` — bug fix
- `refactor` — restructuring without behaviour change
- `chore` — config, pubspec, tooling
- `style` — formatting only, no logic change

**Step 4 — Push and ask for review**

```bash
git push origin feature/<feature-name>
```

After pushing, Antigravity posts this message:

```
Branch `feature/<feature-name>` is ready for your review.

What's in this branch:
- <short plain-English summary of what was built>
- <any decisions made or trade-offs taken>
- <anything you should check or test manually>

When you're happy: git checkout main && git merge feature/<feature-name>
Or raise a PR on GitHub and merge from there.
```

**Step 5 — Owner reviews, then merges**

The owner (you) reviews the diff, tests on device, and merges. Antigravity never self-merges to main.

---

### 14.3 Commit Message Examples

These are the exact style of commits Antigravity writes. Plain, direct, no fluff.

```bash
# Setting up the project
git commit -m "chore(setup): init Flutter project with clean architecture folders"
git commit -m "chore(setup): add all dependencies to pubspec.yaml"
git commit -m "chore(setup): configure app colors, typography, and motion constants"

# Domain layer
git commit -m "feat(domain): add Trade entity with computed duration and pip getters"
git commit -m "feat(domain): add JournalEntry entity with emotion enum"
git commit -m "feat(domain): define TradeRepository and JournalRepository interfaces"

# CSV parser
git commit -m "feat(parser): implement MT5CsvParser with full column mapping"
git commit -m "feat(parser): skip balance lines and deduplicate by ticket_id"
git commit -m "fix(parser): strip currency symbols from profit and commission fields"

# Screens
git commit -m "feat(dashboard): wire equity curve to tradesProvider with staggered animation"
git commit -m "feat(trade-history): add filter chips and symbol search with debounce"
git commit -m "feat(trade-detail): attach emotion tag and save to journal_entries table"

# Fixes
git commit -m "fix(csv-import): handle empty rows at end of MT5 export file"
git commit -m "fix(risk-calc): correct pip value calculation for JPY pairs"
```

---

### 14.4 .gitignore

This lives at the project root. Commit it on the `feature/project-setup` branch.

```gitignore
# Flutter / Dart
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
build/
*.g.dart
*.freezed.dart

# Environment — never commit these
.env
.env.local
supabase/.env
lib/core/config/supabase_config.dart

# IDE
.idea/
.vscode/
*.iml

# macOS
.DS_Store

# Android
android/local.properties
android/key.properties

# iOS
ios/Pods/
ios/.symlinks/

# Test coverage
coverage/
```

---

### 14.5 Merge Order (Dependency Sequence)

Some branches depend on earlier ones being in main first. Antigravity respects this order:

```
1. feature/project-setup        ← must land first, everything else depends on it
2. feature/supabase-schema      ← backend schema before any data layer code
3. feature/domain-layer         ← entities + interfaces before implementations
4. feature/data-layer           ← models + repos before screens
5. feature/widget-library       ← shared widgets before any screen that uses them
6. feature/auth-screen          ─┐
7. feature/onboarding           ─┤ can go in any order after #5
8. feature/dashboard-screen     ─┤
9. feature/trade-history-screen ─┤
...all remaining features        ─┘
```

---

## 15. Code Commenting Rules

Comments in this codebase must read like they were written by a developer who has worked on the feature, knows the codebase, and is leaving a note for their future self or a teammate — not explaining what the code does line by line.

---

### 15.1 The Core Rule

**Comment the *why*, never the *what*.**

The code already says what it does. A comment that repeats it is noise. A comment that explains *why* a decision was made, *why* a workaround exists, or *why* something that looks wrong is actually correct — that's signal.

```dart
// ❌ This is what AI comments look like — describes the code
// Loop through all trades and calculate the total profit
double total = trades.fold(0, (sum, t) => sum + t.profit);

// ✅ This is what a developer comment looks like — explains the why
// Commission and swap are already baked into t.profit from MT5's export format,
// so we don't need to subtract them separately here.
double total = trades.fold(0, (sum, t) => sum + t.profit);
```

---

### 15.2 Where to Comment

**Comment these:**

**1. Non-obvious business logic**
When the calculation or decision isn't immediately obvious from reading the variable names.

```dart
// MT5 exports type 0 for buy, 1 for sell — but balance top-up lines
// also appear in the CSV with type 6. We filter those before we ever
// get here, but worth knowing in case the export format changes.
final direction = raw['Type'] == '0' ? TradeDirection.buy : TradeDirection.sell;
```

**2. Workarounds and known quirks**
When you had to do something ugly because of a library bug, platform quirk, or edge case.

```dart
// FilePicker on Android returns a content:// URI, not a file path.
// We have to copy it to the app's temp directory before we can read it
// as a string — reading directly from the URI fails silently on some devices.
final tempFile = await _copyUriToTemp(result.files.single);
```

**3. Magic numbers that aren't obvious**
When a raw number would confuse anyone reading it cold.

```dart
// MT5's date format uses dots, not dashes — DateFormat('yyyy.MM.dd HH:mm:ss')
// is the only format that parses without throwing on every row.
static const _mt5DatePattern = 'yyyy.MM.dd HH:mm:ss';
```

**4. Edge cases you explicitly handled**
When you checked for something that most people would forget.

```dart
// An account with zero trades is valid — the user might have just
// created it. Don't divide by zero trying to calculate win rate.
if (trades.isEmpty) return AccountMetrics.empty();
```

**5. Why a provider watches what it watches**
When the dependency chain isn't obvious.

```dart
// Watching activeAccountProvider here means this auto-reloads whenever
// the user switches accounts from the settings screen. No manual refresh needed.
final accountId = ref.watch(activeAccountProvider).id;
```

**6. File-level doc comments on complex classes**
One short sentence at the top of a class that isn't self-evident from the name.

```dart
// Handles the full lifecycle of a CSV import — parsing, deduplication,
// batch insert, and error reporting back to the UI.
class ImportTradesFromCsv {
```

---

### 15.3 Where NOT to Comment

These areas get zero comments. No exceptions.

**1. Inside `build` methods** — the widget tree speaks for itself. If you feel the urge to explain a widget, rename it instead.

```dart
// ❌ Never do this
Widget build(BuildContext context) {
  // Return a column with the header and the trade list
  return Column(
    children: [
      // The section header widget
      SectionHeader(title: 'Recent Trades'),
      // The trade list
      TradeList(trades: trades),
    ],
  );
}
```

**2. Obvious getters and simple constructors**

```dart
// ❌ Don't comment obvious things
// Returns true if profit is greater than zero
bool get isProfitable => profit > 0;

// ❌ Don't comment plain constructors
// Constructor that takes required parameters
const Trade({required this.id, required this.symbol, ...});
```

**3. Every line of a switch or if/else**

```dart
// ❌ This is noise
switch (emotion) {
  // When emotion is calm
  case TradeEmotion.calm:
    return '😌 Calm';
  // When emotion is confident
  case TradeEmotion.confident:
    return '💪 Confident';
}
```

**4. Imports, enum values, and `const` definitions that name themselves**

```dart
// ❌ Don't explain what the import is
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Riverpod state management

// ❌ Don't explain self-evident enums
enum TradeDirection {
  buy,  // The buy direction
  sell, // The sell direction
}
```

**5. State transitions that are clear from the Riverpod notifier structure**

```dart
// ❌ Don't narrate state assignments
state = const AsyncLoading(); // Set state to loading
state = await AsyncValue.guard(() => ...); // Guard the async operation
```

---

### 15.4 Comment Style Rules

These govern how comments are physically written.

**Tone:** Write like you're leaving a slack message for a teammate who is smart but hasn't looked at this file before. Direct, no corporate-speak, no exclamation marks.

**Length:** One to three lines maximum for inline comments. If you need more than that, the logic probably needs to be extracted into a named method with a doc comment.

**Casing:** Sentence case. Start with a capital letter. No period at the end of single-line comments.

**Spacing:** One blank line before a comment block if it's preceded by code. No blank line between the comment and the line it describes.

```dart
// ✅ Correct spacing
final rawProfit = row['Profit'] ?? '0';

// Strip any currency symbols MT5 might have added before parsing.
// We've seen $, €, and £ appear depending on account currency settings.
final profit = _parseDecimal(rawProfit);
```

**No commented-out code in commits.** Dead code goes in the trash, not in a `//` block. If you need to preserve something for reference, that's what git history is for.

```dart
// ❌ Never commit this
// final oldParser = LegacyCsvParser();
// return oldParser.parse(content);
return MT5CsvParser().parse(content);
```

---

### 15.5 Quick Reference Card

| Situation | Comment? | Example note |
|---|---|---|
| Non-obvious calculation | ✅ Yes | Why this formula, not the obvious one |
| Library workaround | ✅ Yes | What broke and why this fixes it |
| Magic number | ✅ Yes | Where the number comes from |
| Edge case you handled | ✅ Yes | What would break if this wasn't here |
| Complex provider dependency | ✅ Yes | Why it watches this specific provider |
| Class with non-obvious responsibility | ✅ Yes | One-line doc comment at top |
| Inside `build()` method | ❌ Never | Rename the widget instead |
| Obvious getter / property | ❌ Never | The name is the comment |
| Import statements | ❌ Never | |
| Enum values | ❌ Never | |
| Plain constructors | ❌ Never | |
| State assignments in Notifiers | ❌ Never | |
| Commented-out code | ❌ Never | Delete it, git has history |

---

> **Document Version**: 1.0.0
> **Last Updated**: March 2026
> **Owner**: TradeVault Engineering
> *This document is the single source of truth. All AI-assisted code generation, all code reviews, and all architectural decisions defer to the contracts defined here.*
