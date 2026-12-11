-- Muhasabat Al-Nafs (محاسبة النفس) — Initial Supabase Schema (Stage 1 -> Stage 3)
-- Rules:
--   * All timestamps are stored as timestamptz (UTC in Postgres).
--   * Single-user with strict RLS ((select auth.uid()) = user_id) on every synced table.
--   * All unique constraints are partial indexes WHERE deleted_at IS NULL.
--   * 1-level subtask hierarchy enforced at DB level via triggers.
--   * Carryover deduplication enforced via partial unique index on (carried_from_task_id, date).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Trigger helpers
-- ---------------------------------------------------------------------------

-- Force server_updated_at to server UTC clock on every INSERT or UPDATE.
create or replace function public.set_server_updated_at_utc()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.server_updated_at := now();
  if tg_op = 'INSERT' and new.created_at is null then
    new.created_at := now();
  end if;
  if tg_op = 'INSERT' and new.updated_at is null then
    new.updated_at := now();
  end if;
  return new;
end;
$$;

-- Enforce 1-level subtasks on recurring_tasks.
create or replace function public.enforce_single_level_recurring_task()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  parent_parent uuid;
  has_children boolean;
begin
  if new.parent_recurring_id is not null then
    if new.parent_recurring_id = new.id then
      raise exception 'A recurring task cannot be its own parent.';
    end if;

    select parent_recurring_id
      into parent_parent
      from public.recurring_tasks
     where id = new.parent_recurring_id
       and deleted_at is null;

    if parent_parent is not null then
      raise exception 'Subtasks are limited to 1 level only.';
    end if;

    if tg_op = 'UPDATE' then
      select exists (
        select 1
          from public.recurring_tasks
         where parent_recurring_id = new.id
           and deleted_at is null
      ) into has_children;

      if has_children then
        raise exception 'A parent recurring task with children cannot become a subtask.';
      end if;
    end if;
  end if;
  return new;
end;
$$;

-- Enforce 1-level subtasks on tasks.
create or replace function public.enforce_single_level_task()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  parent_parent uuid;
  has_children boolean;
begin
  if new.parent_task_id is not null then
    if new.parent_task_id = new.id then
      raise exception 'A task cannot be its own parent.';
    end if;

    select parent_task_id
      into parent_parent
      from public.tasks
     where id = new.parent_task_id
       and deleted_at is null;

    if parent_parent is not null then
      raise exception 'Subtasks are limited to 1 level only.';
    end if;

    if tg_op = 'UPDATE' then
      select exists (
        select 1
          from public.tasks
         where parent_task_id = new.id
           and deleted_at is null
      ) into has_children;

      if has_children then
        raise exception 'A parent task with children cannot become a subtask.';
      end if;
    end if;
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 1. settings (id = user_id, single row per user)
-- ---------------------------------------------------------------------------
create table if not exists public.settings (
  id uuid primary key default auth.uid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  week_start_day smallint not null default 6 check (week_start_day between 1 and 7),
  day_cutoff_hour smallint not null default 4 check (day_cutoff_hour between 0 and 23),
  reminder_time text not null default '21:30',
  morning_reminder_time text null,
  streak_threshold_default smallint not null default 7 check (streak_threshold_default between 0 and 10),
  pomodoro_focus_min smallint not null default 25 check (pomodoro_focus_min > 0),
  pomodoro_break_min smallint not null default 5 check (pomodoro_break_min > 0),
  monthly_target_percent smallint not null default 80 check (monthly_target_percent between 0 and 100),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null,
  constraint settings_id_equals_user_id check (id = user_id)
);

create unique index if not exists idx_settings_user_active
  on public.settings (user_id)
  where deleted_at is null;

create index if not exists idx_settings_pull
  on public.settings (user_id, server_updated_at);

create trigger trg_settings_server_updated_at
  before insert or update on public.settings
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 2. daily_logs
-- ---------------------------------------------------------------------------
create table if not exists public.daily_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date text not null check (date ~ '^\d{4}-\d{2}-\d{2}$'),
  productivity_score smallint null check (productivity_score between 0 and 10),
  anti_waste_score smallint null check (anti_waste_score between 0 and 10),
  notes_text text not null default '' check (char_length(notes_text) <= 20000),
  extracted_tags text[] not null default '{}',
  highlight text null,
  day_type text not null default 'normal' check (day_type in ('normal', 'off')),
  sleep_hours numeric(4,2) null check (sleep_hours >= 0 and sleep_hours <= 24),
  energy_level smallint null check (energy_level between 0 and 10),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create unique index if not exists idx_daily_logs_user_date_unique
  on public.daily_logs (user_id, date)
  where deleted_at is null;

create index if not exists idx_daily_logs_pull
  on public.daily_logs (user_id, server_updated_at);

create trigger trg_daily_logs_server_updated_at
  before insert or update on public.daily_logs
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 3. recurring_tasks
-- ---------------------------------------------------------------------------
create table if not exists public.recurring_tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  days_of_week smallint[] not null default '{}',
  is_active boolean not null default true,
  parent_recurring_id uuid null references public.recurring_tasks(id) on delete cascade,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_recurring_tasks_pull
  on public.recurring_tasks (user_id, server_updated_at);

create index if not exists idx_recurring_tasks_parent
  on public.recurring_tasks (parent_recurring_id);

create trigger trg_recurring_tasks_server_updated_at
  before insert or update on public.recurring_tasks
  for each row execute function public.set_server_updated_at_utc();

create trigger trg_recurring_tasks_single_level
  before insert or update on public.recurring_tasks
  for each row execute function public.enforce_single_level_recurring_task();

-- ---------------------------------------------------------------------------
-- 4. tasks
-- ---------------------------------------------------------------------------
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  date text not null check (date ~ '^\d{4}-\d{2}-\d{2}$'),
  is_completed boolean not null default false,
  completed_at timestamptz null,
  parent_task_id uuid null references public.tasks(id) on delete cascade,
  recurring_task_id uuid null references public.recurring_tasks(id) on delete set null,
  carried_from_task_id uuid null references public.tasks(id) on delete set null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_tasks_pull
  on public.tasks (user_id, server_updated_at);

create index if not exists idx_tasks_user_date
  on public.tasks (user_id, date);

create index if not exists idx_tasks_parent
  on public.tasks (parent_task_id);

create unique index if not exists idx_tasks_recurring_date_unique
  on public.tasks (recurring_task_id, date)
  where deleted_at is null and recurring_task_id is not null;

-- Prevent carrying over the same task more than once to the same day.
create unique index if not exists idx_tasks_carried_from_date_unique
  on public.tasks (carried_from_task_id, date)
  where deleted_at is null and carried_from_task_id is not null;

create trigger trg_tasks_server_updated_at
  before insert or update on public.tasks
  for each row execute function public.set_server_updated_at_utc();

create trigger trg_tasks_single_level
  before insert or update on public.tasks
  for each row execute function public.enforce_single_level_task();

-- ---------------------------------------------------------------------------
-- 5. challenges
-- ---------------------------------------------------------------------------
create table if not exists public.challenges (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  start_date text not null check (start_date ~ '^\d{4}-\d{2}-\d{2}$'),
  end_date text not null check (end_date ~ '^\d{4}-\d{2}-\d{2}$'),
  is_active boolean not null default true,
  streak_threshold smallint not null default 7 check (streak_threshold between 0 and 10),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null,
  constraint challenges_valid_dates check (end_date >= start_date)
);

create index if not exists idx_challenges_pull
  on public.challenges (user_id, server_updated_at);

create trigger trg_challenges_server_updated_at
  before insert or update on public.challenges
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 6. challenge_logs
-- ---------------------------------------------------------------------------
create table if not exists public.challenge_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  challenge_id uuid not null references public.challenges(id) on delete cascade,
  date text not null check (date ~ '^\d{4}-\d{2}-\d{2}$'),
  score smallint not null check (score between 0 and 10),
  low_score_reason text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create unique index if not exists idx_challenge_logs_unique
  on public.challenge_logs (challenge_id, date)
  where deleted_at is null;

create index if not exists idx_challenge_logs_challenge_date
  on public.challenge_logs (challenge_id, date);

create index if not exists idx_challenge_logs_pull
  on public.challenge_logs (user_id, server_updated_at);

create trigger trg_challenge_logs_server_updated_at
  before insert or update on public.challenge_logs
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 7. weekly_reviews
-- ---------------------------------------------------------------------------
create table if not exists public.weekly_reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  week_start_date text not null check (week_start_date ~ '^\d{4}-\d{2}-\d{2}$'),
  next_week_adjustment text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create unique index if not exists idx_weekly_reviews_user_week_unique
  on public.weekly_reviews (user_id, week_start_date)
  where deleted_at is null;

create index if not exists idx_weekly_reviews_pull
  on public.weekly_reviews (user_id, server_updated_at);

create trigger trg_weekly_reviews_server_updated_at
  before insert or update on public.weekly_reviews
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 8. pomodoro_sessions
-- ---------------------------------------------------------------------------
create table if not exists public.pomodoro_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date text not null check (date ~ '^\d{4}-\d{2}-\d{2}$'),
  started_at timestamptz not null,
  ended_at timestamptz null,
  duration_sec integer not null default 0 check (duration_sec >= 0),
  kind text not null default 'focus' check (kind in ('focus', 'break')),
  task_id uuid null references public.tasks(id) on delete set null,
  completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_pomodoro_sessions_user_date
  on public.pomodoro_sessions (user_id, date);

create index if not exists idx_pomodoro_sessions_pull
  on public.pomodoro_sessions (user_id, server_updated_at);

create trigger trg_pomodoro_sessions_server_updated_at
  before insert or update on public.pomodoro_sessions
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 9. time_waste_entries
-- ---------------------------------------------------------------------------
create table if not exists public.time_waste_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  date text not null check (date ~ '^\d{4}-\d{2}-\d{2}$'),
  reason text not null,
  minutes integer not null check (minutes > 0),
  note text null,
  occurred_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_time_waste_entries_user_date
  on public.time_waste_entries (user_id, date);

create index if not exists idx_time_waste_entries_pull
  on public.time_waste_entries (user_id, server_updated_at);

create trigger trg_time_waste_entries_server_updated_at
  before insert or update on public.time_waste_entries
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- Row Level Security (RLS) across all synced tables
-- ---------------------------------------------------------------------------
do $$
declare
  tbl text;
  tables text[] := array[
    'settings',
    'daily_logs',
    'recurring_tasks',
    'tasks',
    'challenges',
    'challenge_logs',
    'weekly_reviews',
    'pomodoro_sessions',
    'time_waste_entries'
  ];
begin
  foreach tbl in array tables loop
    execute format('alter table public.%I enable row level security;', tbl);
    execute format('drop policy if exists %I on public.%I;', tbl || '_owner_select', tbl);
    execute format('drop policy if exists %I on public.%I;', tbl || '_owner_insert', tbl);
    execute format('drop policy if exists %I on public.%I;', tbl || '_owner_update', tbl);
    execute format('drop policy if exists %I on public.%I;', tbl || '_owner_delete', tbl);

    execute format(
      'create policy %I on public.%I for select using ((select auth.uid()) = user_id);',
      tbl || '_owner_select', tbl
    );
    execute format(
      'create policy %I on public.%I for insert with check ((select auth.uid()) = user_id);',
      tbl || '_owner_insert', tbl
    );
    execute format(
      'create policy %I on public.%I for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);',
      tbl || '_owner_update', tbl
    );
    execute format(
      'create policy %I on public.%I for delete using ((select auth.uid()) = user_id);',
      tbl || '_owner_delete', tbl
    );
  end loop;
end;
$$;
