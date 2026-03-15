# TradeVault — Architecture & Project Overview
> Stack: Flutter · Supabase · responsive_display: ^1.0.0
> Build Target: Android, iOS, Web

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
