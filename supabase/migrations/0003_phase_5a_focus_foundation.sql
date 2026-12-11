-- Muhasabat Al-Nafs (محاسبة النفس) — Phase 5A Focus & Foundation Migration
-- Rules:
--   * All timestamps stored as timestamptz (UTC).
--   * Strict RLS ((select auth.uid()) = user_id) on every synced table.
--   * Covering indexes on all foreign keys and (user_id, server_updated_at) pull indexes.
--   * schema_version bumped to 2 for Phase 5A compatibility guard.

-- ---------------------------------------------------------------------------
-- 1. projects (New — LWW synced, 1-level, archive instead of hard delete)
-- ---------------------------------------------------------------------------
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  color_hex text not null default '#1F4E43',
  icon text not null default 'folder',
  sort_order integer not null default 0,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_projects_pull
  on public.projects (user_id, server_updated_at);

create trigger trg_projects_server_updated_at
  before insert or update on public.projects
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 2. inbox_items (New — LWW synced, undated inbox tasks)
-- ---------------------------------------------------------------------------
create table if not exists public.inbox_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  project_id uuid null references public.projects(id) on delete set null,
  estimated_minutes integer not null default 0 check (estimated_minutes >= 0),
  priority smallint not null default 0 check (priority between 0 and 3),
  note text null check (note is null or char_length(note) <= 2000),
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at timestamptz null
);

create index if not exists idx_inbox_items_pull
  on public.inbox_items (user_id, server_updated_at);

create index if not exists idx_inbox_items_project_id
  on public.inbox_items (project_id);

create trigger trg_inbox_items_server_updated_at
  before insert or update on public.inbox_items
  for each row execute function public.set_server_updated_at_utc();

-- ---------------------------------------------------------------------------
-- 3. tasks (Update — keep date NOT NULL, add project/estimate/priority/note)
-- ---------------------------------------------------------------------------
alter table public.tasks
  add column if not exists project_id uuid null references public.projects(id) on delete set null,
  add column if not exists estimated_minutes integer not null default 0 check (estimated_minutes >= 0),
  add column if not exists custom_pomodoro_min smallint null check (custom_pomodoro_min is null or (custom_pomodoro_min between 1 and 180)),
  add column if not exists priority smallint not null default 0 check (priority between 0 and 3),
  add column if not exists note text null check (note is null or char_length(note) <= 2000);

create index if not exists idx_tasks_project_id
  on public.tasks (project_id);

-- ---------------------------------------------------------------------------
-- 4. pomodoro_sessions (Update — Append-Only + Soft Delete)
-- ---------------------------------------------------------------------------
alter table public.pomodoro_sessions
  add column if not exists project_id uuid null references public.projects(id) on delete set null,
  add column if not exists mode text not null default 'countdown' check (mode in ('countdown', 'stopwatch')),
  add column if not exists planned_duration_sec integer not null default 0 check (planned_duration_sec >= 0),
  add column if not exists actual_duration_sec integer not null default 0 check (actual_duration_sec >= 0),
  add column if not exists was_interrupted boolean not null default false,
  add column if not exists is_manual boolean not null default false;

create index if not exists idx_pomodoro_sessions_user_date_project
  on public.pomodoro_sessions (user_id, date, project_id);

create index if not exists idx_pomodoro_sessions_project_id
  on public.pomodoro_sessions (project_id);

-- ---------------------------------------------------------------------------
-- 5. daily_logs (Update — closed_at for day freeze)
-- ---------------------------------------------------------------------------
alter table public.daily_logs
  add column if not exists closed_at timestamptz null;

-- ---------------------------------------------------------------------------
-- 6. settings (Update — break & alert automation columns)
-- ---------------------------------------------------------------------------
alter table public.settings
  add column if not exists short_break_min smallint not null default 5 check (short_break_min > 0),
  add column if not exists long_break_min smallint not null default 15 check (long_break_min > 0),
  add column if not exists long_break_interval smallint not null default 4 check (long_break_interval >= 1),
  add column if not exists auto_start_pomodoro boolean not null default false,
  add column if not exists auto_start_break boolean not null default false,
  add column if not exists disable_breaks boolean not null default false,
  add column if not exists ending_soon_alert_min smallint not null default 1 check (ending_soon_alert_min >= 0);

-- ---------------------------------------------------------------------------
-- 7. app_metadata (schema_version guard)
-- ---------------------------------------------------------------------------
create table if not exists public.app_metadata (
  key text primary key,
  schema_version integer not null,
  updated_at timestamptz not null default now()
);

insert into public.app_metadata (key, schema_version)
values ('sync', 2)
on conflict (key) do update
  set schema_version = excluded.schema_version,
      updated_at = now();

alter table public.app_metadata enable row level security;

drop policy if exists app_metadata_read_authenticated on public.app_metadata;
create policy app_metadata_read_authenticated
  on public.app_metadata
  for select
  to authenticated
  using ((select auth.uid()) is not null);

-- ---------------------------------------------------------------------------
-- 8. Row Level Security (RLS) on new synced tables
-- ---------------------------------------------------------------------------
do $$
declare
  tbl text;
  tables text[] := array['projects', 'inbox_items'];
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
