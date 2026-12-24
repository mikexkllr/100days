-- Households become groups, and a group chooses what it shares.
--
-- A household was one thing for one kind of people: whoever cooks and shops
-- together, one per person. But the partner, the flat and the gym buddies
-- are different people, and they share different things. So:
--
--   * someone may be in several groups;
--   * a group says what it shares — the week of meals, the shopping lists,
--     the task plan (`households.shares`);
--   * the task plan is new: chores by day, ticked off by anyone;
--   * whoever cooks can enter a planned meal for the others who ate it.
--
-- The tables keep their names: apps in the field read and write them, and a
-- household is what a group is to them. Everything they call keeps working.
--
-- To share something new: a table with a household_id and the "Members …"
-- policies, its name in the check on `shares`, and its lines in
-- move_group_contents() and clear_group_contents().

-- ---------------------------------------------------------------------------
-- What a group shares
-- ---------------------------------------------------------------------------

alter table public.households
  add column emoji text not null default '🏠' check (char_length(emoji) between 1 and 16),
  add column shares text[] not null default '{meals,shopping,chores}'
    check (cardinality(shares) > 0 and shares <@ '{meals,shopping,chores}'::text[]);

-- Whether the others may enter meals for this member (see meals_logged_for).
-- On by default: it is what people who cook together expect, every entry is
-- marked with who made it, and the member can remove it or switch it off.
alter table public.household_members
  add column log_for_me boolean not null default true;

-- A group of the caller's, for whoever they are about to invite.
create function public.create_group(p_name text, p_emoji text, p_shares text[])
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '28000'; end if;
  insert into public.households (name, emoji, shares, created_by)
  values (left(coalesce(p_name, ''), 60), coalesce(nullif(p_emoji, ''), '🏠'), p_shares, auth.uid())
  returning id into v_id;
  insert into public.household_members (household_id, user_id, role) values (v_id, auth.uid(), 'owner');
  return v_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- The task plan
-- ---------------------------------------------------------------------------

create table public.chores (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 80),
  emoji text not null default '🧹' check (char_length(emoji) between 1 and 16),
  -- The first day it can be due, and when it comes round again: see
  -- ChoreRepeat in hundred_core.
  starts date not null,
  repeat jsonb not null default '{"kind":"once"}'::jsonb check (pg_column_size(repeat) <= 512),
  -- Who does it; empty: whoever gets to it.
  assignees uuid[] not null default '{}' check (cardinality(assignees) <= 50),
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index chores_household_idx on public.chores (household_id);
create trigger chores_touch before update on public.chores
  for each row execute function public.touch_updated_at();

-- That a chore was done on a day. Once per chore and day: two people ticking
-- the same one at the same moment is one tick.
create table public.chore_ticks (
  -- A key of its own, because Realtime hands the key of a deleted row to
  -- every subscriber.
  id uuid primary key default gen_random_uuid(),
  chore_id uuid not null references public.chores (id) on delete cascade,
  -- Denormalised from the chore, so the policy needs no join per row.
  household_id uuid not null references public.households (id) on delete cascade,
  day date not null,
  done_by uuid references auth.users (id) on delete set null,
  done_at timestamptz not null default now(),
  unique (chore_id, day)
);

create index chore_ticks_day_idx on public.chore_ticks (household_id, day);

create function public.check_tick_household()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.chores c where c.id = new.chore_id and c.household_id = new.household_id
  ) then
    raise exception 'tick and chore belong to different groups' using errcode = '23514';
  end if;
  return new;
end;
$$;
create trigger chore_ticks_household before insert or update on public.chore_ticks
  for each row execute function public.check_tick_household();

alter table public.chores enable row level security;
create policy "Members read" on public.chores
  for select to authenticated using (public.is_household_member(household_id));
create policy "Members add" on public.chores
  for insert to authenticated with check (public.is_household_member(household_id));
create policy "Members change" on public.chores
  for update to authenticated
  using (public.is_household_member(household_id))
  with check (public.is_household_member(household_id));
create policy "Members remove" on public.chores
  for delete to authenticated using (public.is_household_member(household_id));

-- A tick says who did it, so it is made in one's own name. Anyone may take
-- one back: a slip of the thumb is not worth asking its owner about.
alter table public.chore_ticks enable row level security;
create policy "Members read" on public.chore_ticks
  for select to authenticated using (public.is_household_member(household_id));
create policy "Members tick for themselves" on public.chore_ticks
  for insert to authenticated
  with check (public.is_household_member(household_id) and done_by = (select auth.uid()));
create policy "Members untick" on public.chore_ticks
  for delete to authenticated using (public.is_household_member(household_id));

revoke all on public.chores, public.chore_ticks from anon, authenticated;
grant select, insert, update, delete on public.chores to authenticated;
grant select, insert, delete on public.chore_ticks to authenticated;

-- ---------------------------------------------------------------------------
-- Meals entered for someone else
-- ---------------------------------------------------------------------------

-- The food diary is private and only its owner's phone writes to it. So
-- "Lena ate too" is a note to Lena: her phone picks it up, puts the meal
-- into her diary — marked with who entered it — and sets taken_at. The
-- group sees that a planned meal was entered for someone, not their diary.
create table public.meals_logged_for (
  -- Also the id of the diary entry it becomes, so taking it twice is once.
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id) on delete cascade,
  -- The planned meal. No reference: the plan may change before it is taken.
  entry_id uuid not null,
  user_id uuid not null references auth.users (id) on delete cascade,
  logged_by uuid not null references auth.users (id) on delete cascade,
  -- The diary entry, as FoodEntry in hundred_core.
  food jsonb not null check (pg_column_size(food) <= 2048),
  -- Taken back by whoever entered it: the phone removes the entry again.
  withdrawn boolean not null default false,
  taken_at timestamptz,
  created_at timestamptz not null default now()
);

create unique index meals_logged_for_once on public.meals_logged_for (entry_id, user_id) where not withdrawn;
create index meals_logged_for_waiting_idx on public.meals_logged_for (user_id) where taken_at is null;
create index meals_logged_for_household_idx on public.meals_logged_for (household_id);

-- Whether [p_user] is in [p_household] and lets the others enter meals.
create function public.accepts_meals(p_household uuid, p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_household_member(p_household) and exists (
    select 1 from public.household_members m
    where m.household_id = p_household and m.user_id = p_user and m.log_for_me
  );
$$;

alter table public.meals_logged_for enable row level security;
create policy "Members and the one it is for read" on public.meals_logged_for
  for select to authenticated
  using (user_id = (select auth.uid()) or public.is_household_member(household_id));
create policy "Members enter meals for those who let them" on public.meals_logged_for
  for insert to authenticated
  with check (
    logged_by = (select auth.uid()) and user_id <> (select auth.uid())
    and taken_at is null and not withdrawn
    and public.accepts_meals(household_id, user_id)
  );
-- Only withdrawn and taken_at, by the grant below.
create policy "The one it is for takes it, whoever entered it withdraws" on public.meals_logged_for
  for update to authenticated
  using ((select auth.uid()) in (user_id, logged_by))
  with check ((select auth.uid()) in (user_id, logged_by));

revoke all on public.meals_logged_for from anon, authenticated;
grant select, insert on public.meals_logged_for to authenticated;
grant update (withdrawn, taken_at) on public.meals_logged_for to authenticated;

-- ---------------------------------------------------------------------------
-- What a group holds
-- ---------------------------------------------------------------------------

drop function public.household_contents(uuid, date);
create function public.household_contents(p_household uuid, p_today date)
returns table (planned integer, recipes integer, lists integer, chores integer)
language sql
stable
security definer
set search_path = ''
as $$
  select
    (select count(*)::integer from public.meal_plan_entries e
     where e.household_id = p_household and e.day >= p_today),
    (select count(*)::integer from public.recipes r where r.household_id = p_household),
    (select count(*)::integer from public.shopping_lists l
     where l.household_id = p_household and l.status = 'open'
       and exists (select 1 from public.shopping_items i where i.list_id = l.id)),
    (select count(*)::integer from public.chores c
     where c.household_id = p_household and (c.starts >= p_today or c.repeat ->> 'kind' <> 'once'));
$$;

drop function public.household_invite_preview(text, date);
create function public.household_invite_preview(p_code text, p_today date default current_date)
returns table (
  household_id uuid,
  name text,
  members jsonb,
  planned integer,
  recipes integer,
  lists integer,
  member boolean,
  chores integer,
  emoji text,
  shares text[]
)
language sql
stable
security definer
set search_path = ''
as $$
  select h.id, h.name,
         (select jsonb_agg(jsonb_build_object('name', p.display_name, 'emoji', p.emoji) order by m.joined_at)
          from public.household_members m join public.profiles p on p.id = m.user_id
          where m.household_id = h.id),
         c.planned, c.recipes, c.lists,
         exists (select 1 from public.household_members m
                 where m.household_id = h.id and m.user_id = auth.uid()),
         c.chores, h.emoji, h.shares
  from public.household_invites i
    join public.households h on h.id = i.household_id
    cross join lateral public.household_contents(h.id, p_today) c
  where i.code = upper(p_code) and not i.revoked and i.expires_at > now() and i.uses < i.max_uses;
$$;

drop function public.households_besides(uuid, date);
create function public.households_besides(p_household uuid, p_today date default current_date)
returns table (
  household_id uuid,
  name text,
  others jsonb,
  planned integer,
  recipes integer,
  lists integer,
  chores integer
)
language sql
stable
security definer
set search_path = ''
as $$
  select h.id, h.name,
         coalesce(
           (select jsonb_agg(jsonb_build_object('name', p.display_name, 'emoji', p.emoji) order by o.joined_at)
            from public.household_members o join public.profiles p on p.id = o.user_id
            where o.household_id = h.id and o.user_id <> auth.uid()),
           '[]'::jsonb),
         c.planned, c.recipes, c.lists, c.chores
  from public.household_members m
    join public.households h on h.id = m.household_id
    cross join lateral public.household_contents(h.id, p_today) c
  where m.user_id = auth.uid() and m.household_id is distinct from p_household
  order by m.joined_at;
$$;

-- ---------------------------------------------------------------------------
-- Moving what a group holds
-- ---------------------------------------------------------------------------

-- Moves what [p_from] holds of [p_things] into [p_into]. Whoever calls this
-- has checked that the caller may: it is not reachable from the API.
--
--   meals     Recipes all come along; a dish [p_into] already has by name
--             stays the one it has. Planned meals land on free slots.
--   shopping  Open lists with something on them, lines and ticks as they are.
--   chores    All of them, with what was ticked.
--
-- What is not moved stays in [p_from].
create function public.move_group_contents(p_from uuid, p_into uuid, p_things text[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_mine uuid;
  v_theirs uuid;
begin
  if 'meals' = any (p_things) then
    for v_mine, v_theirs in
      select r.id, t.id
      from public.recipes r
        cross join lateral (
          select x.id from public.recipes x
          where x.household_id = p_into
            and public.recipe_key(x.title) = public.recipe_key(r.title)
          order by x.created_at, x.id
          limit 1
        ) t
      where r.household_id = p_from and public.recipe_key(r.title) <> ''
    loop
      update public.meal_plan_entries set recipe_id = v_theirs
      where household_id = p_from and recipe_id = v_mine;
      update public.shopping_items set recipe_ids = array_replace(recipe_ids, v_mine, v_theirs)
      where household_id = p_from and v_mine = any (recipe_ids);
      delete from public.recipes where id = v_mine;
    end loop;

    update public.recipes set household_id = p_into where household_id = p_from;

    update public.meal_plan_entries e set household_id = p_into
    where e.household_id = p_from
      and not exists (
        select 1 from public.meal_plan_entries t
        where t.household_id = p_into and t.day = e.day and t.slot = e.slot
      );
  end if;

  if 'shopping' = any (p_things) then
    update public.shopping_lists l set household_id = p_into
    where l.household_id = p_from and l.status = 'open'
      and exists (select 1 from public.shopping_items i where i.list_id = l.id);
    update public.shopping_items i set household_id = p_into
    from public.shopping_lists l
    where l.id = i.list_id and l.household_id = p_into and i.household_id = p_from;
  end if;

  if 'chores' = any (p_things) then
    update public.chores set household_id = p_into where household_id = p_from;
    update public.chore_ticks t set household_id = p_into
    from public.chores c
    where c.id = t.chore_id and c.household_id = p_into and t.household_id = p_from;
  end if;
end;
$$;

-- What an app from before groups calls, by way of settle_households():
-- everything, chores included — the household they were in is deleted next.
create or replace function public.move_household_contents(p_from uuid, p_into uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select public.move_group_contents(p_from, p_into, '{meals,shopping,chores}');
$$;

create function public.clear_group_contents(p_household uuid, p_things text[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if 'meals' = any (p_things) then
    delete from public.meal_plan_entries where household_id = p_household;
    delete from public.recipes where household_id = p_household;
  end if;
  if 'shopping' = any (p_things) then
    delete from public.shopping_lists where household_id = p_household;
  end if;
  if 'chores' = any (p_things) then
    delete from public.chores where household_id = p_household;
  end if;
end;
$$;

-- Hands what [p_from] and [p_into] both share over to [p_into], bringing
-- the contents along or deleting them. [p_from] keeps the rest — joining
-- gym buddies who share a task plan does not cost anyone their meals — and
-- goes when nothing is left of it.
create function public.fold_group(p_from uuid, p_into uuid, p_bring boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_things text[];
  v_left text[];
begin
  select shares into v_things from public.households where id = p_into;
  if p_bring then
    perform public.move_group_contents(p_from, p_into, v_things);
  end if;
  perform public.clear_group_contents(p_from, v_things);

  -- What it still shares, and what it holds of things switched off.
  select array(
    select t from unnest(array['meals', 'shopping', 'chores']) t
    where t <> all (v_things)
      and (t = any (h.shares)
        or (t = 'meals' and exists (select 1 from public.recipes r where r.household_id = h.id))
        or (t = 'shopping' and exists (select 1 from public.shopping_lists l where l.household_id = h.id))
        or (t = 'chores' and exists (select 1 from public.chores c where c.household_id = h.id)))
  ) into v_left
  from public.households h where h.id = p_from;

  if cardinality(v_left) = 0 then
    delete from public.households where id = p_from;
  else
    update public.households set shares = v_left where id = p_from;
  end if;
end;
$$;

create function public.is_alone_in(p_household uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_household_member(p_household) and not exists (
    select 1 from public.household_members m
    where m.household_id = p_household and m.user_id <> auth.uid()
  );
$$;

-- Folds a group the caller is alone in into another they are in.
create function public.merge_group(p_from uuid, p_into uuid, p_bring boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '28000'; end if;
  if p_from = p_into or not public.is_alone_in(p_from) or not public.is_household_member(p_into) then
    raise exception 'not yours to merge' using errcode = '42501';
  end if;
  perform public.fold_group(p_from, p_into, coalesce(p_bring, false));
end;
$$;

-- Joins the group behind an invite, next to the groups the caller is in.
-- [p_mine] is what becomes of what they have alone, as far as the new group
-- shares it too: 'bring' it along, 'drop' it, or 'keep' it as a group of
-- their own. Groups they share with others are not touched.
create function public.join_group(p_code text, p_mine text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_group uuid;
  v_from uuid;
begin
  if auth.uid() is null then raise exception 'not signed in' using errcode = '28000'; end if;
  if p_mine is null or p_mine not in ('keep', 'bring', 'drop') then
    raise exception 'unknown choice for what the caller has' using errcode = '22023';
  end if;
  update public.household_invites set uses = uses + 1
  where code = upper(p_code) and not revoked and expires_at > now() and uses < max_uses
  returning household_id into v_group;
  if v_group is null then raise exception 'invalid invite' using errcode = 'P0002'; end if;

  insert into public.household_members (household_id, user_id) values (v_group, auth.uid())
  on conflict do nothing;

  if p_mine <> 'keep' then
    for v_from in
      select m.household_id from public.household_members m
      where m.user_id = auth.uid() and m.household_id <> v_group and public.is_alone_in(m.household_id)
      order by m.joined_at
    loop
      perform public.fold_group(v_from, v_group, p_mine = 'bring');
    end loop;
  end if;
  return v_group;
end;
$$;

-- ---------------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------------

revoke all on function public.household_contents(uuid, date) from public, anon, authenticated;
revoke all on function public.move_group_contents(uuid, uuid, text[]) from public, anon, authenticated;
revoke all on function public.move_household_contents(uuid, uuid) from public, anon, authenticated;
revoke all on function public.clear_group_contents(uuid, text[]) from public, anon, authenticated;
revoke all on function public.fold_group(uuid, uuid, boolean) from public, anon, authenticated;
revoke all on function public.is_alone_in(uuid) from public, anon, authenticated;

revoke all on function public.create_group(text, text, text[]) from public, anon;
revoke all on function public.accepts_meals(uuid, uuid) from public, anon;
revoke all on function public.household_invite_preview(text, date) from public, anon;
revoke all on function public.households_besides(uuid, date) from public, anon;
revoke all on function public.merge_group(uuid, uuid, boolean) from public, anon;
revoke all on function public.join_group(text, text) from public, anon;
grant execute on function public.create_group(text, text, text[]) to authenticated;
grant execute on function public.accepts_meals(uuid, uuid) to authenticated;
grant execute on function public.household_invite_preview(text, date) to authenticated;
grant execute on function public.households_besides(uuid, date) to authenticated;
grant execute on function public.merge_group(uuid, uuid, boolean) to authenticated;
grant execute on function public.join_group(text, text) to authenticated;

alter publication supabase_realtime add table public.chores;
alter publication supabase_realtime add table public.chore_ticks;
alter publication supabase_realtime add table public.meals_logged_for;
