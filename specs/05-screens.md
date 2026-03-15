# TradeVault — Screens & State Management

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
    // Watching activeAccountProvider here means this auto-reloads whenever
    // the user switches accounts from the settings screen. No manual refresh needed.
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
