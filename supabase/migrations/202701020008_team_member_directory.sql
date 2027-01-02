-- SHIVI FIELD PRO: expose safe team member display details to active team members.
create or replace function public.shivi_team_member_directory(p_team_id uuid)
returns table (
  member_id uuid,
  user_id uuid,
  role text,
  display_name text,
  email text,
  joined_at timestamptz
)
language plpgsql stable security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_team_member(p_team_id) then
    raise exception 'Active team membership required';
  end if;

  return query
  select m.id,
         m.user_id,
         m.role,
         coalesce(u.raw_user_meta_data->>'display_name',u.raw_user_meta_data->>'full_name','SHIVI Member')::text,
         coalesce(u.email,'')::text,
         m.created_at
  from public.shivi_team_members m
  join auth.users u on u.id=m.user_id
  where m.team_id=p_team_id and m.is_active=true
  order by m.created_at asc;
end;
$$;

revoke all on function public.shivi_team_member_directory(uuid) from public, anon;
grant execute on function public.shivi_team_member_directory(uuid) to authenticated;
