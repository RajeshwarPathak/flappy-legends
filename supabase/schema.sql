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

create table if not exists public.global_leaderboard (
    user_id uuid primary key references auth.users (id) on delete cascade,
    username text not null default 'player',
    best_score integer not null default 0 check (best_score >= 0),
    highest_level integer not null default 0 check (highest_level >= 0),
    updated_at timestamptz not null default now(),
    constraint global_leaderboard_username_valid check (username ~ '^[a-z0-9_]{3,20}$')
);

create index if not exists global_leaderboard_rank_idx
    on public.global_leaderboard (best_score desc, highest_level desc, updated_at asc);

alter table public.global_leaderboard enable row level security;

revoke all on table public.global_leaderboard from public, anon, authenticated;
grant select on table public.global_leaderboard to anon, authenticated;

drop policy if exists "Anyone can view global leaderboard" on public.global_leaderboard;
create policy "Anyone can view global leaderboard"
    on public.global_leaderboard
    for select
    to anon, authenticated
    using (true);

create or replace function private.sync_global_leaderboard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
    v_username text;
    v_best_score integer;
    v_highest_level integer;
begin
    select lower(coalesce(u.raw_user_meta_data->>'username', ''))
    into v_username
    from auth.users u
    where u.id = new.user_id;

    if v_username is null or v_username !~ '^[a-z0-9_]{3,20}$' then
        v_username := 'player';
    end if;

    v_best_score := case
        when (new.save_data->>'bestScore') ~ '^[0-9]{1,7}$'
            then (new.save_data->>'bestScore')::integer
        else 0
    end;

    v_highest_level := case
        when (new.save_data->>'highestCompletedLevel') ~ '^[0-9]{1,7}$'
            then (new.save_data->>'highestCompletedLevel')::integer
        else 0
    end;

    insert into public.global_leaderboard (user_id, username, best_score, highest_level, updated_at)
    values (new.user_id, v_username, v_best_score, v_highest_level, clock_timestamp())
    on conflict (user_id) do update
    set username = excluded.username,
        best_score = greatest(public.global_leaderboard.best_score, excluded.best_score),
        highest_level = greatest(public.global_leaderboard.highest_level, excluded.highest_level),
        updated_at = case
            when excluded.best_score > public.global_leaderboard.best_score
              or excluded.highest_level > public.global_leaderboard.highest_level
                then clock_timestamp()
            else public.global_leaderboard.updated_at
        end;

    return new;
end;
$$;

revoke execute on function private.sync_global_leaderboard() from public, anon, authenticated;

drop trigger if exists trg_player_saves_sync_leaderboard on public.player_saves;
create trigger trg_player_saves_sync_leaderboard
    after insert or update on public.player_saves
    for each row
    execute function private.sync_global_leaderboard();
