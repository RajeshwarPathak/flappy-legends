create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists public.player_saves (
    user_id uuid primary key references auth.users (id) on delete cascade,
    save_data jsonb not null default '{}'::jsonb,
    updated_at timestamptz not null default now(),
    constraint player_saves_save_data_object check (jsonb_typeof(save_data) = 'object'),
    constraint player_saves_save_data_size check (pg_column_size(save_data) <= 16384)
);

create or replace function private.set_player_saves_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
    new.updated_at := clock_timestamp();
    return new;
end;
$$;

revoke execute on function private.set_player_saves_updated_at() from public, anon, authenticated;

drop trigger if exists trg_player_saves_updated_at on public.player_saves;
create trigger trg_player_saves_updated_at
    before update on public.player_saves
    for each row
    execute function private.set_player_saves_updated_at();

alter table public.player_saves enable row level security;

revoke all on table public.player_saves from public, anon, authenticated;
grant select on table public.player_saves to authenticated;
grant insert (user_id, save_data) on table public.player_saves to authenticated;
grant update (user_id, save_data) on table public.player_saves to authenticated;

drop policy if exists "Players can read their own save" on public.player_saves;
create policy "Players can read their own save"
    on public.player_saves
    for select
    to authenticated
    using (
        (select auth.uid()) = user_id
        and coalesce((((select auth.jwt())->>'is_anonymous')::boolean), false) = false
    );

drop policy if exists "Players can create their own save" on public.player_saves;
create policy "Players can create their own save"
    on public.player_saves
    for insert
    to authenticated
    with check (
        (select auth.uid()) = user_id
        and coalesce((((select auth.jwt())->>'is_anonymous')::boolean), false) = false
    );

drop policy if exists "Players can update their own save" on public.player_saves;
create policy "Players can update their own save"
    on public.player_saves
    for update
    to authenticated
    using (
        (select auth.uid()) = user_id
        and coalesce((((select auth.jwt())->>'is_anonymous')::boolean), false) = false
    )
    with check (
        (select auth.uid()) = user_id
        and coalesce((((select auth.jwt())->>'is_anonymous')::boolean), false) = false
    );
