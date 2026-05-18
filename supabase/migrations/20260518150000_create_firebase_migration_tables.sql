-- Migration: Convert Firebase Firestore collections to PostgreSQL tables
-- Creates tables for: blockers, influencers, contacts, companies, templates

-- 1. ops_blockers (was: campaigns/{campaignId}/blockers subcollection)
create table if not exists public.ops_blockers (
  id uuid primary key default gen_random_uuid(),
  campaign_id text not null references public.ops_campaigns(id) on delete cascade,
  issue text not null,
  severity text not null default 'Medium' check (severity in ('Critical', 'High', 'Medium')),
  status text not null default 'Active' check (status in ('Active', 'Resolved')),
  reported_at timestamptz not null default now(),
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists ops_blockers_campaign_id_idx on public.ops_blockers (campaign_id);
create index if not exists ops_blockers_status_idx on public.ops_blockers (status);

alter table public.ops_blockers enable row level security;

drop policy if exists "Authenticated users can read blockers" on public.ops_blockers;
create policy "Authenticated users can read blockers"
  on public.ops_blockers for select to authenticated using (true);

drop policy if exists "Authenticated users can insert blockers" on public.ops_blockers;
create policy "Authenticated users can insert blockers"
  on public.ops_blockers for insert to authenticated with check (true);

drop policy if exists "Authenticated users can update blockers" on public.ops_blockers;
create policy "Authenticated users can update blockers"
  on public.ops_blockers for update to authenticated using (true) with check (true);

drop policy if exists "Authenticated users can delete blockers" on public.ops_blockers;
create policy "Authenticated users can delete blockers"
  on public.ops_blockers for delete to authenticated using (true);

grant select, insert, update, delete on public.ops_blockers to authenticated;

-- 2. ops_influencers (was: campaigns/{campaignId}/influencers subcollection)
create table if not exists public.ops_influencers (
  id uuid primary key default gen_random_uuid(),
  campaign_id text not null references public.ops_campaigns(id) on delete cascade,
  influencer_id text,
  name text not null,
  username text,
  status text not null default 'List Preparation',
  invitation_wave integer not null default 0,
  visit_completed boolean not null default false,
  coverage_received boolean not null default false,
  coverage_link text,
  qa_status text not null default 'Pending' check (qa_status in ('Pending', 'Passed', 'Failed')),
  added_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists ops_influencers_campaign_id_idx on public.ops_influencers (campaign_id);
create index if not exists ops_influencers_coverage_received_idx on public.ops_influencers (coverage_received);
create index if not exists ops_influencers_qa_status_idx on public.ops_influencers (qa_status);

alter table public.ops_influencers enable row level security;

drop policy if exists "Authenticated users can read influencers" on public.ops_influencers;
create policy "Authenticated users can read influencers"
  on public.ops_influencers for select to authenticated using (true);

drop policy if exists "Authenticated users can insert influencers" on public.ops_influencers;
create policy "Authenticated users can insert influencers"
  on public.ops_influencers for insert to authenticated with check (true);

drop policy if exists "Authenticated users can update influencers" on public.ops_influencers;
create policy "Authenticated users can update influencers"
  on public.ops_influencers for update to authenticated using (true) with check (true);

drop policy if exists "Authenticated users can delete influencers" on public.ops_influencers;
create policy "Authenticated users can delete influencers"
  on public.ops_influencers for delete to authenticated using (true);

grant select, insert, update, delete on public.ops_influencers to authenticated;

-- 3. ops_contacts (was: contacts root collection - community database)
create table if not exists public.ops_contacts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text,
  platform_handle text,
  niche text,
  follower_range text,
  city text,
  country text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists ops_contacts_name_idx on public.ops_contacts (name);

alter table public.ops_contacts enable row level security;

drop policy if exists "Authenticated users can read contacts" on public.ops_contacts;
create policy "Authenticated users can read contacts"
  on public.ops_contacts for select to authenticated using (true);

drop policy if exists "Authenticated users can insert contacts" on public.ops_contacts;
create policy "Authenticated users can insert contacts"
  on public.ops_contacts for insert to authenticated with check (true);

drop policy if exists "Authenticated users can update contacts" on public.ops_contacts;
create policy "Authenticated users can update contacts"
  on public.ops_contacts for update to authenticated using (true) with check (true);

drop policy if exists "Authenticated users can delete contacts" on public.ops_contacts;
create policy "Authenticated users can delete contacts"
  on public.ops_contacts for delete to authenticated using (true);

grant select, insert, update, delete on public.ops_contacts to authenticated;

-- 4. ops_companies (was: companies root collection)
create table if not exists public.ops_companies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null check (type in ('Client', 'Brand')),
  country text,
  city text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists ops_companies_type_idx on public.ops_companies (type);

alter table public.ops_companies enable row level security;

drop policy if exists "Authenticated users can read companies" on public.ops_companies;
create policy "Authenticated users can read companies"
  on public.ops_companies for select to authenticated using (true);

drop policy if exists "Authenticated users can insert companies" on public.ops_companies;
create policy "Authenticated users can insert companies"
  on public.ops_companies for insert to authenticated with check (true);

drop policy if exists "Authenticated users can update companies" on public.ops_companies;
create policy "Authenticated users can update companies"
  on public.ops_companies for update to authenticated using (true) with check (true);

drop policy if exists "Authenticated users can delete companies" on public.ops_companies;
create policy "Authenticated users can delete companies"
  on public.ops_companies for delete to authenticated using (true);

grant select, insert, update, delete on public.ops_companies to authenticated;

-- 5. ops_templates (was: templates root collection)
create table if not exists public.ops_templates (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null default 'Invitation'
    check (category in ('Invitation', 'Reminder', 'Chase', 'Confirmation', 'Other')),
  content_en text not null default '',
  content_ar text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists ops_templates_category_idx on public.ops_templates (category);

alter table public.ops_templates enable row level security;

drop policy if exists "Authenticated users can read templates" on public.ops_templates;
create policy "Authenticated users can read templates"
  on public.ops_templates for select to authenticated using (true);

drop policy if exists "Authenticated users can insert templates" on public.ops_templates;
create policy "Authenticated users can insert templates"
  on public.ops_templates for insert to authenticated with check (true);

drop policy if exists "Authenticated users can update templates" on public.ops_templates;
create policy "Authenticated users can update templates"
  on public.ops_templates for update to authenticated using (true) with check (true);

drop policy if exists "Authenticated users can delete templates" on public.ops_templates;
create policy "Authenticated users can delete templates"
  on public.ops_templates for delete to authenticated using (true);

grant select, insert, update, delete on public.ops_templates to authenticated;
grant select on public.ops_templates to anon;

-- 6. Seed initial companies
insert into public.ops_companies (name, type, country, city) values
  ('Grand Community', 'Client', 'Saudi Arabia', 'Riyadh'),
  ('TryGC', 'Brand', 'UAE', 'Dubai'),
  ('Loreal', 'Client', 'France', 'Paris'),
  ('Nike', 'Brand', 'USA', 'Beaverton')
on conflict do nothing;