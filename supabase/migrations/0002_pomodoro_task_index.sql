-- Add covering index for pomodoro_sessions.task_id foreign key.
create index if not exists idx_pomodoro_sessions_task_id
  on public.pomodoro_sessions (task_id);
