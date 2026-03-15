# TradeVault — Implementation Rules, Folder Structure & Dependencies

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

### 11.5 Screen Build Pattern

Every screen follows this structure:

```dart
class TradeHistoryScreen extends StatelessWidget {
  const TradeHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveDisplay(
      mobile: const _MobileLayout(),
      tablet: const _TabletLayout(),
      desktop: const _DesktopLayout(),
    );
  }
}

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
│   │   ├── app_theme.dart
│   │   └── theme_provider.dart
│   └── utils/
│       ├── currency_formatter.dart
│       └── session_resolver.dart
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
│   │   └── drift_database.dart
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
    │   └── index.dart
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

  responsive_display: ^1.0.0

  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  go_router: ^13.2.0

  supabase_flutter: ^2.5.0

  drift: ^2.18.0
  sqlite3_flutter_libs: ^0.5.23

  csv: ^6.0.0

  fl_chart: ^0.68.0

  google_fonts: ^6.2.1

  file_picker: ^8.0.7
  image_picker: ^1.1.2
  path_provider: ^2.1.3

  pdf: ^3.11.0
  printing: ^5.13.1

  flutter_local_notifications: ^17.2.2

  local_auth: ^2.3.0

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
