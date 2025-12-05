-- LearnLynk Tech Test - Task 2: RLS Policies on leads

alter table public.leads enable row level security;

-- Example helper: assume JWT has tenant_id, user_id, role.
-- You can use: current_setting('request.jwt.claims', true)::jsonb

-- TODO: write a policy so:
-- - counselors see leads where they are owner_id OR in one of their teams
-- - admins can see all leads of their tenant


-- Example skeleton for SELECT (replace with your own logic):

create policy "leads_select_policy"
on public.leads
for select
using (
  -- TODO: add real RLS logic here, refer to README instructions
  (
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'admin' -- role='admin'
    AND tenant_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'tenant_id') -- leads.tenanat_id = user.tenant_id
  )
  OR
  (
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'counselor' -- role ='counselor'
    AND tenant_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'tenant_id') -- leads.tenant_id = user.tenant_id
    AND (
      owner_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'user_id')::uuid
      OR
      team_id IN (
        SELECT team_id
        FROM public.team_members
        WHERE user_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'user_id')::uuid
      )
    )
  )
);

-- TODO: add INSERT policy that:
-- - allows counselors/admins to insert leads for their tenant
-- - ensures tenant_id is correctly set/validated

create policy "leads_insert_policy"
on public.leads
for insert
with check (
  tenant_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'tenant_id') -- prevention from inserting into other tenant

  AND (
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'admin'
    OR
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'counselor'
  )
);

