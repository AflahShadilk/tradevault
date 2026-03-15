-- Users are managed by Supabase Auth (`auth.users`).
-- `profiles` extends the `auth.users` table with app-specific preferences.
create table public.profiles (
  id            uuid primary key references auth.users(id) on delete cascade,
  display_name  text,
  currency      text default 'USD',
  theme         text default 'dark',
  created_at    timestamptz default now()
);

-- An account maps to an MT5 trading account or any logical separation context
create table public.accounts (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null references public.profiles(id) on delete cascade,
  label           text not null,           -- e.g. "Main Prop Account"
  broker          text,
  starting_balance decimal(18, 2) not null,
  currency        text default 'USD',
  created_at      timestamptz default now()
);

-- Core Trade entity tracking every ingested/manual trade
create table public.trades (
  id            uuid primary key default gen_random_uuid(),
  account_id    uuid not null references public.accounts(id) on delete cascade,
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

-- Qualitative journal log optionally attached to a trade
create table public.journal_entries (
  id              uuid primary key default gen_random_uuid(),
  trade_id        uuid not null references public.trades(id) on delete cascade,
  notes           text,
  emotion         text check (emotion in ('calm','confident','anxious','fearful','greedy','revengeful')),
  screenshot_urls text[] default '{}',
  created_at      timestamptz default now(),
  updated_at      timestamptz default now(),
  unique (trade_id)
);

-- User-defined custom tags for filtering
create table public.strategy_tags (
  id      uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  label   text not null,
  color   text not null  -- hex color string
);

-- Many-to-many relationship mapping trades to strategy tags
create table public.trade_tags (
  trade_id   uuid references public.trades(id) on delete cascade,
  tag_id     uuid references public.strategy_tags(id) on delete cascade,
  primary key (trade_id, tag_id)
);

-- Monthly goals tracking
create table public.monthly_goals (
  id          uuid primary key default gen_random_uuid(),
  account_id  uuid not null references public.accounts(id) on delete cascade,
  year        int not null,
  month       int not null check (month between 1 and 12),
  target_pnl  decimal(18, 2) not null,
  unique (account_id, year, month)
);

-- =========================================================================
-- INDEXES
-- =========================================================================

create index idx_trades_account_id on public.trades(account_id);
create index idx_trades_open_time on public.trades(open_time);
create index idx_journal_entries_trade_id on public.journal_entries(trade_id);
create index idx_accounts_user_id on public.accounts(user_id);

-- =========================================================================
-- ROW LEVEL SECURITY POLICIES
-- =========================================================================

-- Enable RLS for all tables
alter table public.profiles enable row level security;
alter table public.accounts enable row level security;
alter table public.trades enable row level security;
alter table public.journal_entries enable row level security;
alter table public.strategy_tags enable row level security;
alter table public.trade_tags enable row level security;
alter table public.monthly_goals enable row level security;

-- Profiles: Users can only see and edit their own profile
create policy "Users can view own profile" 
on public.profiles for select using (auth.uid() = id);

create policy "Users can update own profile" 
on public.profiles for update using (auth.uid() = id);

create policy "Users can insert own profile" 
on public.profiles for insert with check (auth.uid() = id);

-- Accounts: Users can only interact with their own accounts
create policy "Users can manage own accounts" 
on public.accounts for all using (user_id = auth.uid());

-- Trades: Interacts via nested relation Account -> User
create policy "Users can manage trades of their accounts" 
on public.trades for all using (
  account_id in (select id from public.accounts where user_id = auth.uid())
);

-- Journal Entries: Inherits trade relation
create policy "Users can manage journal entries of their trades" 
on public.journal_entries for all using (
  trade_id in (
    select t.id from public.trades t
    join public.accounts a on t.account_id = a.id
    where a.user_id = auth.uid()
  )
);

-- Strategy Tags: Owner access only
create policy "Users can manage own strategy tags" 
on public.strategy_tags for all using (user_id = auth.uid());

-- Trade tags: Inherits trade relation
create policy "Users can manage tags on their trades" 
on public.trade_tags for all using (
  trade_id in (
    select t.id from public.trades t
    join public.accounts a on t.account_id = a.id
    where a.user_id = auth.uid()
  )
);

-- Monthly Goals: Inherits account relation
create policy "Users can manage their account goals" 
on public.monthly_goals for all using (
  account_id in (select id from public.accounts where user_id = auth.uid())
);

-- =========================================================================
-- TRIGGERS
-- =========================================================================

-- Trigger to auto-create profile on Auth App Signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, new.raw_user_meta_data->>'full_name');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Trigger for auto-updating journal_entries timestamp
create or replace function public.update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger update_journal_entry_updated_at
  before update on public.journal_entries
  for each row execute procedure public.update_updated_at_column();
