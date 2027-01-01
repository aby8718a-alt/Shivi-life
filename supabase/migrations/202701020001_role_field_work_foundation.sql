-- SHIVI FIELD PRO role and field-work foundation.
-- Review and apply through the Supabase SQL editor only after checking the live schema.
-- Roles are granted by a trusted administrator; the mobile client cannot self-assign roles.

create table if not exists public.shivi_role_grants (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('sales_agent','collection_agent','team_leader','manager')),
  branch_id uuid,
  granted_by uuid references auth.users(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(user_id, role)
);
create index if not exists shivi_role_grants_user_active_idx
  on public.shivi_role_grants(user_id) where is_active;

create table if not exists public.shivi_teams (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  branch_id uuid,
  team_leader_id uuid references auth.users(id),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.shivi_team_members (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.shivi_teams(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('sales_agent','collection_agent','team_leader')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(team_id,user_id)
);

create table if not exists public.shivi_customers (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id),
  assigned_to uuid references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  customer_code text,
  full_name text not null,
  phone text,
  alternate_phone text,
  address text,
  area text,
  city text,
  latitude double precision,
  longitude double precision,
  customer_type text not null default 'lead' check (customer_type in ('lead','sales','collection','both')),
  notes text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists shivi_customers_assigned_idx on public.shivi_customers(assigned_to,created_at desc);
create index if not exists shivi_customers_team_idx on public.shivi_customers(team_id,created_at desc);

create table if not exists public.shivi_field_visits (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.shivi_customers(id) on delete cascade,
  agent_id uuid not null references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  visit_status text not null check (visit_status in ('pending','visited','not_found','rescheduled')),
  remarks text,
  latitude double precision,
  longitude double precision,
  visited_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists shivi_field_visits_agent_idx on public.shivi_field_visits(agent_id,created_at desc);

create table if not exists public.shivi_leads (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references public.shivi_customers(id) on delete set null,
  owner_id uuid not null references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  source text,
  stage text not null default 'new' check (stage in ('new','contacted','qualified','proposal','won','lost')),
  estimated_value numeric(14,2) not null default 0 check (estimated_value >= 0),
  next_follow_up timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.shivi_collection_entries (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.shivi_customers(id),
  agent_id uuid not null references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  amount numeric(14,2) not null check (amount > 0),
  payment_mode text not null check (payment_mode in ('cash','upi','bank_transfer','cheque','other')),
  reference_number text,
  collected_at timestamptz not null default now(),
  remarks text,
  created_at timestamptz not null default now()
);

create table if not exists public.shivi_targets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  target_type text not null check (target_type in ('sales','collection','visits','leads')),
  target_value numeric(14,2) not null check (target_value >= 0),
  period_start date not null,
  period_end date not null,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  check(period_end >= period_start)
);

create table if not exists public.shivi_approval_requests (
  id uuid primary key default gen_random_uuid(),
  requested_by uuid not null references auth.users(id),
  approver_id uuid references auth.users(id),
  team_id uuid references public.shivi_teams(id),
  request_type text not null,
  title text not null,
  details text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  decision_note text,
  decided_at timestamptz,
  created_at timestamptz not null default now()
);

-- RLS is enabled immediately. Policies are deliberately restrictive until
-- organization membership/branch administration is configured by an owner.
alter table public.shivi_role_grants enable row level security;
alter table public.shivi_teams enable row level security;
alter table public.shivi_team_members enable row level security;
alter table public.shivi_customers enable row level security;
alter table public.shivi_field_visits enable row level security;
alter table public.shivi_leads enable row level security;
alter table public.shivi_collection_entries enable row level security;
alter table public.shivi_targets enable row level security;
alter table public.shivi_approval_requests enable row level security;

-- Users may read only their own role grants. No client-side INSERT/UPDATE policy exists.
drop policy if exists shivi_role_grants_read_own on public.shivi_role_grants;
create policy shivi_role_grants_read_own on public.shivi_role_grants
  for select to authenticated using (user_id = auth.uid());

-- Until trusted team/branch admin policies are configured, only a user's own
-- records are visible. These policies are safe defaults, not a substitute for
-- the final team hierarchy policies required before production launch.
drop policy if exists shivi_customers_read_assigned on public.shivi_customers;
create policy shivi_customers_read_assigned on public.shivi_customers
  for select to authenticated using (created_by = auth.uid() or assigned_to = auth.uid());
drop policy if exists shivi_customers_insert_own on public.shivi_customers;
create policy shivi_customers_insert_own on public.shivi_customers
  for insert to authenticated with check (created_by = auth.uid());
drop policy if exists shivi_customers_update_own on public.shivi_customers;
create policy shivi_customers_update_own on public.shivi_customers
  for update to authenticated using (created_by = auth.uid() or assigned_to = auth.uid())
  with check (created_by = auth.uid() or assigned_to = auth.uid());

drop policy if exists shivi_visits_agent_scope on public.shivi_field_visits;
create policy shivi_visits_agent_scope on public.shivi_field_visits
  for all to authenticated using (agent_id = auth.uid()) with check (agent_id = auth.uid());
drop policy if exists shivi_leads_owner_scope on public.shivi_leads;
create policy shivi_leads_owner_scope on public.shivi_leads
  for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists shivi_collection_agent_scope on public.shivi_collection_entries;
create policy shivi_collection_agent_scope on public.shivi_collection_entries
  for all to authenticated using (agent_id = auth.uid()) with check (agent_id = auth.uid());
drop policy if exists shivi_targets_owner_scope on public.shivi_targets;
create policy shivi_targets_owner_scope on public.shivi_targets
  for select to authenticated using (owner_id = auth.uid());
drop policy if exists shivi_approval_request_scope on public.shivi_approval_requests;
create policy shivi_approval_request_scope on public.shivi_approval_requests
  for select to authenticated using (requested_by = auth.uid() or approver_id = auth.uid());
drop policy if exists shivi_approval_request_insert_own on public.shivi_approval_requests;
create policy shivi_approval_request_insert_own on public.shivi_approval_requests
  for insert to authenticated with check (requested_by = auth.uid());

-- No policies are added for team/member administration or target/approval writes:
-- those require trusted manager authorization and must not be self-service.
