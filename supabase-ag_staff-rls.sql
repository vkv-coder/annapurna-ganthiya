-- Documentation-only commit, 2026-12-18 daily audit. manage-staff.html's staff
-- toggle/add actions do plain .from('ag_staff').update(...)/.insert(...) relying
-- entirely on RLS, and this repo has zero committed .sql files anywhere -- flagged
-- "unverified from source" by the audit.
--
-- Pulled live via `supabase db query --linked` against jqqnnkzozjskziaizajg and
-- confirmed real, server-side protection: every write requires the caller's own
-- auth.uid() to match an APPROVED restaurant owner's row in ag_restaurant_profile
-- -- not just a client-side check. This app is single-tenant by design (see
-- project_darsham_ganthiya memory, confirmed 2026-08-12), so there's no second
-- owner for a cross-tenant scoping gap to matter in practice. Already live and
-- correct; this commit changes nothing, it just gives this repo a matching
-- source-of-truth so the audit stops re-flagging it as unverified.

-- drop-then-create for idempotency, since CREATE POLICY has no OR REPLACE form
drop policy if exists "approved owner can add staff" on ag_staff;
create policy "approved owner can add staff" on ag_staff
  for insert
  with check (exists (
    select 1 from ag_restaurant_profile p
    where p.owner_user_id = auth.uid() and p.approval_status = 'approved'
  ));

drop policy if exists "approved owner can read staff" on ag_staff;
create policy "approved owner can read staff" on ag_staff
  for select
  using (
    exists (
      select 1 from ag_restaurant_profile p
      where p.owner_user_id = auth.uid() and p.approval_status = 'approved'
    )
    or staff_user_id = auth.uid()
  );

drop policy if exists "approved owner can update staff" on ag_staff;
create policy "approved owner can update staff" on ag_staff
  for update
  using (exists (
    select 1 from ag_restaurant_profile p
    where p.owner_user_id = auth.uid() and p.approval_status = 'approved'
  ));
