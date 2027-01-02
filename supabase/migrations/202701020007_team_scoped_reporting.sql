-- SHIVI FIELD PRO: team-scoped read access and safe aggregate reporting.
-- A TL/Manager sees only records explicitly linked to a team they actively belong to.
create index if not exists shivi_customers_team_scope_idx on public.shivi_customers(team_id);
create index if not exists shivi_field_visits_team_scope_idx on public.shivi_field_visits(team_id, visited_at desc);
create index if not exists shivi_leads_team_scope_idx on public.shivi_leads(team_id, created_at desc);
create index if not exists shivi_collection_team_scope_idx on public.shivi_collection_entries(team_id, collected_at desc);

drop policy if exists shivi_customers_team_read on public.shivi_customers;
create policy shivi_customers_team_read on public.shivi_customers
  for select to authenticated
  using (team_id is not null and public.shivi_is_team_member(team_id));

drop policy if exists shivi_visits_team_read on public.shivi_field_visits;
create policy shivi_visits_team_read on public.shivi_field_visits
  for select to authenticated
  using (team_id is not null and public.shivi_is_team_member(team_id));

drop policy if exists shivi_leads_team_read on public.shivi_leads;
create policy shivi_leads_team_read on public.shivi_leads
  for select to authenticated
  using (team_id is not null and public.shivi_is_team_member(team_id));

drop policy if exists shivi_collection_team_read on public.shivi_collection_entries;
create policy shivi_collection_team_read on public.shivi_collection_entries
  for select to authenticated
  using (team_id is not null and public.shivi_is_team_member(team_id));

create or replace function public.shivi_team_activity_summary(
  p_team_id uuid,
  p_from timestamptz,
  p_to timestamptz
)
returns table (
  lead_count bigint,
  visit_count bigint,
  collection_count bigint,
  collection_total numeric
)
language plpgsql stable security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.shivi_is_team_member(p_team_id) then
    raise exception 'Active team membership required';
  end if;
  if p_from is null or p_to is null or p_to <= p_from then
    raise exception 'Valid reporting period required';
  end if;

  return query
  select
    (select count(*) from public.shivi_leads l
      where l.team_id=p_team_id and l.created_at>=p_from and l.created_at<p_to),
    (select count(*) from public.shivi_field_visits v
      where v.team_id=p_team_id and v.created_at>=p_from and v.created_at<p_to),
    (select count(*) from public.shivi_collection_entries c
      where c.team_id=p_team_id and c.collected_at>=p_from and c.collected_at<p_to),
    coalesce((select sum(c.amount) from public.shivi_collection_entries c
      where c.team_id=p_team_id and c.collected_at>=p_from and c.collected_at<p_to),0);
end;
$$;

revoke all on function public.shivi_team_activity_summary(uuid,timestamptz,timestamptz) from public, anon;
grant execute on function public.shivi_team_activity_summary(uuid,timestamptz,timestamptz) to authenticated;
