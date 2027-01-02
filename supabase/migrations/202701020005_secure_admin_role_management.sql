-- SHIVI FIELD PRO: secure Admin user and role management.
-- The first Super Admin must be bootstrapped by the Supabase project owner
-- using the SQL editor after verifying the intended auth.users UUID.
-- The mobile client cannot grant or revoke the admin role.

create or replace function public.shivi_is_active_admin()
returns boolean
language sql stable security definer
set search_path = public, auth
as $$
  select exists (
    select 1 from public.shivi_role_grants g
    where g.user_id = auth.uid()
      and g.role = 'admin'
      and g.is_active = true
  );
$$;

create or replace function public.shivi_admin_list_users()
returns table (
  user_id uuid,
  email text,
  display_name text,
  created_at timestamptz,
  active_roles text[]
)
language plpgsql stable security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_active_admin() then
    raise exception 'Active Super Admin access required';
  end if;

  return query
  select u.id,
         u.email::text,
         coalesce(u.raw_user_meta_data->>'display_name', u.raw_user_meta_data->>'full_name', '')::text,
         u.created_at,
         coalesce((
           select array_agg(g.role order by g.role)
           from public.shivi_role_grants g
           where g.user_id = u.id and g.is_active = true
         ), array[]::text[])
  from auth.users u
  order by u.created_at desc
  limit 500;
end;
$$;

create or replace function public.shivi_admin_set_field_role(
  p_user_id uuid,
  p_role text,
  p_is_active boolean
)
returns boolean
language plpgsql security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_active_admin() then
    raise exception 'Active Super Admin access required';
  end if;
  if p_user_id is null then raise exception 'User is required'; end if;
  if p_role is null or p_role not in ('sales_agent','collection_agent','team_leader','manager') then
    raise exception 'Only non-admin field roles can be managed here';
  end if;
  if not exists (select 1 from auth.users u where u.id = p_user_id) then
    raise exception 'User not found';
  end if;

  insert into public.shivi_role_grants(user_id, role, granted_by, is_active)
  values(p_user_id, p_role, auth.uid(), p_is_active)
  on conflict(user_id, role) do update
    set is_active = excluded.is_active,
        granted_by = auth.uid();
  return true;
end;
$$;

revoke all on function public.shivi_is_active_admin() from public, anon;
revoke all on function public.shivi_admin_list_users() from public, anon;
revoke all on function public.shivi_admin_set_field_role(uuid,text,boolean) from public, anon;
grant execute on function public.shivi_is_active_admin() to authenticated;
grant execute on function public.shivi_admin_list_users() to authenticated;
grant execute on function public.shivi_admin_set_field_role(uuid,text,boolean) to authenticated;

-- Bootstrap example for the project owner only (replace with the verified UUID):
-- insert into public.shivi_role_grants(user_id, role, granted_by, is_active)
-- values ('VERIFIED_AUTH_USER_UUID', 'admin', null, true)
-- on conflict(user_id, role) do update set is_active = true;
