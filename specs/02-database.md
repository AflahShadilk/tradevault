# TradeVault — Database & CSV Pipeline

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
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references profiles(id) on delete cascade,
  label            text not null,
  broker           text,
  starting_balance decimal(18, 2) not null,
  currency         text default 'USD',
  created_at       timestamptz default now()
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
  id      uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  label   text not null,
  color   text not null
);

create table trade_tags (
  trade_id uuid references trades(id) on delete cascade,
  tag_id   uuid references strategy_tags(id) on delete cascade,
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
