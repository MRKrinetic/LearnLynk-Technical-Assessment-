-- LearnLynk Tech Test - Task 1: Schema
-- Fill in the definitions for leads, applications, tasks as per README.

create extension if not exists "pgcrypto";

-- Leads table
create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  owner_id uuid not null,
  email text,
  phone text,
  full_name text,
  stage text not null default 'new',
  source text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- TODO: add useful indexes for leads:
create index if not exist leadsTenantId on public.leads(tenant_id);
create index if not exist leadsOwnerId on public.leads(owner_id);
create index if not exist leadsStage on public.leads(stage);
create index if not exist leadsCreatedAt on public.leads(created_at);
-- - by tenant_id, owner_id, stage, created_at

-- Applications table
create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  lead_id uuid not null references public.leads(id) on delete cascade,
  program_id uuid,
  intake_id uuid,
  stage text not null default 'inquiry',
  status text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- TODO: add useful indexes for applications:
create index if not exist applicationsTenantId on public.applications(tenant_id);
create index if not exist applicationsLeadId on public.applications(lead_id);
create index if not exist applicationsStage on public.applications(stage);
-- - by tenant_id, lead_id, stage


-- Tasks table
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null,
  application_id uuid not null references public.applications(id) on delete cascade,
  title text,
  type text not null,
  status text not null default 'open',
  due_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint typeCheck check (type in('call', 'email', 'review')),
  constraint dueDateCheck check (due_at >= created_at)
);

-- TODO:
-- - add check constraint for type in ('call','email','review')
-- - add constraint that due_at >= 
create index if not exist tasksTenantId on public.tasks(tenant_id);
create index if not exist tasksDueAt on public.tasks(due_at);
create index if not exist tasksStatus on public.tasks(status);
-- - add indexes for tasks due today by tenant_id, due_at, status
