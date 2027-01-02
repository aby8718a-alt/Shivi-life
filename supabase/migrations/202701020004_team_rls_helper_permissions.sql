-- SHIVI FIELD PRO: tighten execution permissions for team RLS helpers.
-- These helpers are intended to be called only by authenticated users through RLS policies.
revoke all on function public.shivi_is_team_member(uuid) from public;
revoke all on function public.shivi_is_team_owner(uuid) from public;
grant execute on function public.shivi_is_team_member(uuid) to authenticated;
grant execute on function public.shivi_is_team_owner(uuid) to authenticated;

-- Keep direct table access aligned with the intended team-room workflow.
-- Memberships may be read by active team members and team owners; message/report
-- writes remain restricted by the existing policies to the authenticated author.
