# TradeVault — Git Workflow & Code Commenting Rules

---

## 14. Git Workflow

Every feature in this app lives on its own branch. Nothing goes directly into `main`. Every branch is finished, committed, and then handed to the owner for review before merging.

---

### 14.1 Branch Naming Convention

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

**Step 1 — Create the branch from main**
```bash
git checkout main
git pull origin main
git checkout -b feature/<feature-name>
```

**Step 2 — Build the feature**

Write all code for this feature. No code from other features touches this branch. Scope is strict.

**Step 3 — Commit when the feature is complete**

```bash
git add .
git commit -m "feat(dashboard): add equity curve with drawdown shading"
```

Commit types: `feat` · `fix` · `refactor` · `chore` · `style`

**Step 4 — Push and ask for review**

```bash
git push origin feature/<feature-name>
```

After pushing, post this message to the owner:

```
Branch `feature/<feature-name>` is ready for your review.

What's in this branch:
- <short plain-English summary of what was built>
- <any decisions made or trade-offs taken>
- <anything you should check or test manually>

When you're happy: git checkout main && git merge feature/<feature-name>
```

**Step 5 — Owner reviews, then merges. Never self-merge to main.**

---

### 14.3 Commit Message Examples

```bash
git commit -m "chore(setup): init Flutter project with clean architecture folders"
git commit -m "chore(setup): add all dependencies to pubspec.yaml"
git commit -m "feat(domain): add Trade entity with computed duration and pip getters"
git commit -m "feat(parser): implement MT5CsvParser with full column mapping"
git commit -m "fix(parser): strip currency symbols from profit and commission fields"
git commit -m "feat(dashboard): wire equity curve to tradesProvider with staggered animation"
git commit -m "feat(trade-history): add filter chips and symbol search with debounce"
git commit -m "fix(csv-import): handle empty rows at end of MT5 export file"
```

---

### 14.4 .gitignore

```gitignore
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
build/
*.g.dart
*.freezed.dart

.env
.env.local
supabase/.env
lib/core/config/supabase_config.dart

.idea/
.vscode/
*.iml

.DS_Store

android/local.properties
android/key.properties

ios/Pods/
ios/.symlinks/

coverage/
```

---

### 14.5 Merge Order (Dependency Sequence)

```
1. feature/project-setup        ← must land first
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

Comments must read like they were written by a developer leaving a note for their future self — not explaining what the code does line by line.

---

### 15.1 The Core Rule

**Comment the *why*, never the *what*.**

```dart
// ❌ AI-style comment — describes the code
// Loop through all trades and calculate the total profit
double total = trades.fold(0, (sum, t) => sum + t.profit);

// ✅ Human comment — explains the why
// Commission and swap are already baked into t.profit from MT5's export format,
// so we don't need to subtract them separately here.
double total = trades.fold(0, (sum, t) => sum + t.profit);
```

---

### 15.2 Where to Comment

**1. Non-obvious business logic**
```dart
// MT5 exports type 0 for buy, 1 for sell — but balance top-up lines
// also appear in the CSV with type 6. We filter those before we ever
// get here, but worth knowing in case the export format changes.
final direction = raw['Type'] == '0' ? TradeDirection.buy : TradeDirection.sell;
```

**2. Workarounds and known quirks**
```dart
// FilePicker on Android returns a content:// URI, not a file path.
// We have to copy it to the app's temp directory before we can read it
// as a string — reading directly from the URI fails silently on some devices.
final tempFile = await _copyUriToTemp(result.files.single);
```

**3. Magic numbers**
```dart
// MT5's date format uses dots, not dashes — this is the only format
// that parses without throwing on every row.
static const _mt5DatePattern = 'yyyy.MM.dd HH:mm:ss';
```

**4. Edge cases you handled**
```dart
// An account with zero trades is valid — the user might have just
// created it. Don't divide by zero trying to calculate win rate.
if (trades.isEmpty) return AccountMetrics.empty();
```

**5. Why a provider watches what it watches**
```dart
// Watching activeAccountProvider here means this auto-reloads whenever
// the user switches accounts from the settings screen. No manual refresh needed.
final accountId = ref.watch(activeAccountProvider).id;
```

**6. Complex class doc comment**
```dart
// Handles the full lifecycle of a CSV import — parsing, deduplication,
// batch insert, and error reporting back to the UI.
class ImportTradesFromCsv {
```

---

### 15.3 Where NOT to Comment — No Exceptions

- Inside `build()` methods
- Obvious getters (`bool get isProfitable => profit > 0`)
- Plain constructors
- Import statements
- Enum values
- Every line of a switch/if-else
- State assignments in Notifiers
- Commented-out dead code — delete it, git has history

---

### 15.4 Comment Style Rules

- **Tone**: Direct. Like a Slack message to a smart teammate.
- **Length**: 1–3 lines maximum inline.
- **Casing**: Sentence case. Capital letter. No period at end.
- **Spacing**: One blank line before a comment block. No blank line between comment and the line it describes.

---

### 15.5 Quick Reference

| Situation | Comment? |
|---|---|
| Non-obvious calculation | ✅ Yes |
| Library workaround | ✅ Yes |
| Magic number | ✅ Yes |
| Edge case handled | ✅ Yes |
| Complex provider dependency | ✅ Yes |
| Complex class responsibility | ✅ Yes |
| Inside `build()` | ❌ Never |
| Obvious getter / property | ❌ Never |
| Import statements | ❌ Never |
| Enum values | ❌ Never |
| Plain constructors | ❌ Never |
| Commented-out code | ❌ Never |
