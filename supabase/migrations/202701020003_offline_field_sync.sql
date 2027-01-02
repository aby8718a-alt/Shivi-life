-- SHIVI FIELD PRO: idempotent offline field-write queue support.
-- Review against the live schema before applying; this migration is not auto-applied.
alter table public.shivi_customers
  add column if not exists client_ref text;
alter table public.shivi_leads
  add column if not exists client_ref text;
alter table public.shivi_collection_entries
  add column if not exists client_ref text,
  add column if not exists verification_status text not null default 'unconfirmed';
alter table public.shivi_field_visits
  add column if not exists client_ref text;

create unique index if not exists shivi_customers_client_ref_uidx
  on public.shivi_customers(client_ref) where client_ref is not null;
create unique index if not exists shivi_leads_client_ref_uidx
  on public.shivi_leads(client_ref) where client_ref is not null;
create unique index if not exists shivi_collection_entries_client_ref_uidx
  on public.shivi_collection_entries(client_ref) where client_ref is not null;
create unique index if not exists shivi_field_visits_client_ref_uidx
  on public.shivi_field_visits(client_ref) where client_ref is not null;

alter table public.shivi_collection_entries
  drop constraint if exists shivi_collection_verification_status_check;
alter table public.shivi_collection_entries
  add constraint shivi_collection_verification_status_check
  check (verification_status in ('unconfirmed','verified','rejected'));
