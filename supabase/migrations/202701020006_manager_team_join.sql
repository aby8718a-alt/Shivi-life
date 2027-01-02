-- SHIVI FIELD PRO: allow Manager accounts to join a team with a valid invite.
-- This does not add an approval workflow. Joining remains self-service by active invite code.
alter table public.shivi_team_members
  drop constraint if exists shivi_team_members_role_check;
alter table public.shivi_team_members
  add constraint shivi_team_members_role_check
  check (role in ('sales_agent','collection_agent','team_leader','manager'));

create or replace function public.shivi_join_team(p_invite_code text)
returns uuid
language plpgsql security definer
set search_path = public, auth
as $$
declare v_team_id uuid; v_role text;
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if length(trim(coalesce(p_invite_code,''))) < 6 then raise exception 'Invalid invite code'; end if;

  select g.role into v_role
  from public.shivi_role_grants g
  where g.user_id=auth.uid() and g.is_active
    and g.role in ('sales_agent','collection_agent','team_leader','manager')
  order by case g.role
    when 'manager' then 1
    when 'team_leader' then 2
    when 'sales_agent' then 3
    else 4
  end
  limit 1;

  if v_role is null then raise exception 'An active field role is required'; end if;

  select t.id into v_team_id
  from public.shivi_teams t
  where t.invite_enabled=true
    and t.invite_code_hash=encode(digest(upper(trim(p_invite_code)),'sha256'),'hex')
  limit 1;

  if v_team_id is null then raise exception 'Invite code is invalid or disabled'; end if;

  insert into public.shivi_team_members(team_id,user_id,role,is_active)
  values(v_team_id,auth.uid(),v_role,true)
  on conflict(team_id,user_id) do update
    set role=excluded.role,is_active=true;

  return v_team_id;
end;
$$;

revoke all on function public.shivi_join_team(text) from public, anon;
grant execute on function public.shivi_join_team(text) to authenticated;
