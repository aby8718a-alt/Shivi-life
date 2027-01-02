-- SHIVI FIELD PRO: team rooms and self-service invite codes.
-- Apply only after reviewing the live schema. No approval workflow is used.
create extension if not exists pgcrypto;

alter table public.shivi_teams
  add column if not exists invite_code_hash text,
  add column if not exists invite_enabled boolean not null default true,
  add column if not exists updated_at timestamptz not null default now();

create table if not exists public.shivi_team_messages (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.shivi_teams(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (length(trim(body)) between 1 and 4000),
  created_at timestamptz not null default now()
);
create index if not exists shivi_team_messages_team_created_idx
  on public.shivi_team_messages(team_id, created_at desc);

create table if not exists public.shivi_team_reports (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.shivi_teams(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,
  report_date date not null default current_date,
  title text not null check (length(trim(title)) between 1 and 160),
  summary text not null check (length(trim(summary)) between 1 and 6000),
  metrics jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists shivi_team_reports_team_date_idx
  on public.shivi_team_reports(team_id, report_date desc, created_at desc);

alter table public.shivi_team_messages enable row level security;
alter table public.shivi_team_reports enable row level security;

-- Team membership is checked through the membership table; team creators are owners.
create or replace function public.shivi_is_team_member(p_team_id uuid)
returns boolean language sql stable security definer
set search_path = public, auth
as $$
  select exists (
    select 1 from public.shivi_team_members m
    where m.team_id = p_team_id and m.user_id = auth.uid() and m.is_active = true
  ) or exists (
    select 1 from public.shivi_teams t
    where t.id = p_team_id and t.created_by = auth.uid()
  );
$$;

create or replace function public.shivi_is_team_owner(p_team_id uuid)
returns boolean language sql stable security definer
set search_path = public, auth
as $$
  select exists (
    select 1 from public.shivi_teams t
    where t.id = p_team_id and t.created_by = auth.uid()
  );
$$;

drop policy if exists shivi_teams_member_read on public.shivi_teams;
create policy shivi_teams_member_read on public.shivi_teams
  for select to authenticated using (created_by = auth.uid() or public.shivi_is_team_member(id));
drop policy if exists shivi_team_members_member_read on public.shivi_team_members;
create policy shivi_team_members_member_read on public.shivi_team_members
  for select to authenticated using (user_id = auth.uid() or public.shivi_is_team_owner(team_id));
drop policy if exists shivi_team_messages_member_read on public.shivi_team_messages;
create policy shivi_team_messages_member_read on public.shivi_team_messages
  for select to authenticated using (public.shivi_is_team_member(team_id));
drop policy if exists shivi_team_messages_member_insert on public.shivi_team_messages;
create policy shivi_team_messages_member_insert on public.shivi_team_messages
  for insert to authenticated with check (sender_id = auth.uid() and public.shivi_is_team_member(team_id));
drop policy if exists shivi_team_reports_member_read on public.shivi_team_reports;
create policy shivi_team_reports_member_read on public.shivi_team_reports
  for select to authenticated using (public.shivi_is_team_member(team_id));
drop policy if exists shivi_team_reports_member_insert on public.shivi_team_reports;
create policy shivi_team_reports_member_insert on public.shivi_team_reports
  for insert to authenticated with check (author_id = auth.uid() and public.shivi_is_team_member(team_id));

-- TLs/managers can create teams. A user may join directly using a valid active code.
create or replace function public.shivi_create_team(p_name text)
returns table(team_id uuid, invite_code text)
language plpgsql security definer
set search_path = public, auth
as $$
declare v_team_id uuid; v_code text;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if length(trim(coalesce(p_name,''))) not between 2 and 80 then raise exception 'Team name must be 2-80 characters'; end if;
  if not exists (select 1 from public.shivi_role_grants g where g.user_id=auth.uid() and g.is_active and g.role in ('team_leader','manager')) then
    raise exception 'Only a Team Leader or Manager can create a team';
  end if;
  v_code := upper(substr(encode(gen_random_bytes(8),'hex'),1,10));
  insert into public.shivi_teams(name,team_leader_id,created_by,invite_code_hash)
  values(trim(p_name),auth.uid(),auth.uid(),encode(digest(v_code,'sha256'),'hex'))
  returning id into v_team_id;
  insert into public.shivi_team_members(team_id,user_id,role,is_active)
  values(v_team_id,auth.uid(),'team_leader',true)
  on conflict(team_id,user_id) do update set is_active=true, role='team_leader';
  return query select v_team_id,v_code;
end;
$$;

create or replace function public.shivi_join_team(p_invite_code text)
returns uuid
language plpgsql security definer
set search_path = public, auth
as $$
declare v_team_id uuid; v_role text;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if length(trim(coalesce(p_invite_code,''))) < 6 then raise exception 'Invalid invite code'; end if;
  select g.role into v_role from public.shivi_role_grants g
    where g.user_id=auth.uid() and g.is_active
      and g.role in ('sales_agent','collection_agent','team_leader')
    order by case g.role when 'team_leader' then 1 when 'sales_agent' then 2 else 3 end limit 1;
  if v_role is null then raise exception 'An active field-agent role is required'; end if;
  select t.id into v_team_id from public.shivi_teams t
    where t.invite_enabled=true and t.invite_code_hash=encode(digest(upper(trim(p_invite_code)),'sha256'),'hex')
    limit 1;
  if v_team_id is null then raise exception 'Invite code is invalid or disabled'; end if;
  insert into public.shivi_team_members(team_id,user_id,role,is_active)
  values(v_team_id,auth.uid(),v_role,true)
  on conflict(team_id,user_id) do update set role=excluded.role,is_active=true;
  return v_team_id;
end;
$$;

create or replace function public.shivi_rotate_team_invite(p_team_id uuid)
returns text
language plpgsql security definer
set search_path = public, auth
as $$
declare v_code text;
begin
  if auth.uid() is null or not public.shivi_is_team_owner(p_team_id) then raise exception 'Team owner only'; end if;
  v_code := upper(substr(encode(gen_random_bytes(8),'hex'),1,10));
  update public.shivi_teams set invite_code_hash=encode(digest(v_code,'sha256'),'hex'),invite_enabled=true,updated_at=now()
    where id=p_team_id and created_by=auth.uid();
  return v_code;
end;
$$;

create or replace function public.shivi_disable_team_invite(p_team_id uuid)
returns boolean
language plpgsql security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_team_owner(p_team_id) then raise exception 'Team owner only'; end if;
  update public.shivi_teams set invite_enabled=false,updated_at=now() where id=p_team_id and created_by=auth.uid();
  return true;
end;
$$;

create or replace function public.shivi_remove_team_member(p_team_id uuid,p_user_id uuid)
returns boolean
language plpgsql security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_team_owner(p_team_id) then raise exception 'Team owner only'; end if;
  if p_user_id=auth.uid() then raise exception 'Team owner cannot remove themselves'; end if;
  update public.shivi_team_members set is_active=false where team_id=p_team_id and user_id=p_user_id;
  return found;
end;
$$;

revoke all on function public.shivi_create_team(text) from public;
revoke all on function public.shivi_join_team(text) from public;
revoke all on function public.shivi_rotate_team_invite(uuid) from public;
revoke all on function public.shivi_disable_team_invite(uuid) from public;
revoke all on function public.shivi_remove_team_member(uuid,uuid) from public;
grant execute on function public.shivi_create_team(text) to authenticated;
grant execute on function public.shivi_join_team(text) to authenticated;
grant execute on function public.shivi_rotate_team_invite(uuid) to authenticated;
grant execute on function public.shivi_disable_team_invite(uuid) to authenticated;
grant execute on function public.shivi_remove_team_member(uuid,uuid) to authenticated;
