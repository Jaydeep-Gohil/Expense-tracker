-- Migration: 20261230000000_fix_soft_delete_rls.sql
-- Purpose: Fix 42501 ("new row violates row-level security policy") when
-- owners/admins soft-delete rows (`UPDATE ... SET deleted_at = now()`).

-- PostgreSQL evaluates SELECT policy USING expressions on updated rows, so
-- having `deleted_at IS NULL` unconditionally in SELECT policies blocks
-- soft-deletes even for owners and admins. Restricting deleted row visibility
-- to owner/admin fixes soft-deletes while keeping deleted rows hidden from
-- member/viewer roles. All app queries already filter `deleted_at IS NULL`.

-- businesses
DROP POLICY IF EXISTS businesses_read ON public.businesses;
CREATE POLICY businesses_read ON public.businesses
FOR SELECT USING (
  owner_id = auth.uid()
  OR (
    public.is_business_member(id, auth.uid())
    AND (
      deleted_at IS NULL
      OR public.has_business_role(id, auth.uid(), ARRAY['owner','admin'])
    )
  )
);

-- accounts
DROP POLICY IF EXISTS accounts_read ON public.accounts;
CREATE POLICY accounts_read ON public.accounts
FOR SELECT USING (
  public.is_business_member(business_id, auth.uid())
  AND (
    deleted_at IS NULL
    OR public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  )
);

-- categories
DROP POLICY IF EXISTS categories_read ON public.categories;
CREATE POLICY categories_read ON public.categories
FOR SELECT USING (
  public.is_business_member(business_id, auth.uid())
  AND (
    deleted_at IS NULL
    OR public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  )
);

-- projects
DROP POLICY IF EXISTS projects_read ON public.projects;
CREATE POLICY projects_read ON public.projects
FOR SELECT USING (
  public.is_business_member(business_id, auth.uid())
  AND (
    deleted_at IS NULL
    OR public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  )
);

-- parties
DROP POLICY IF EXISTS parties_read ON public.parties;
CREATE POLICY parties_read ON public.parties
FOR SELECT USING (
  public.is_business_member(business_id, auth.uid())
  AND (
    deleted_at IS NULL
    OR public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  )
);

-- transactions
DROP POLICY IF EXISTS transactions_read ON public.transactions;
CREATE POLICY transactions_read ON public.transactions
FOR SELECT USING (
  public.is_business_member(business_id, auth.uid())
  AND (
    deleted_at IS NULL
    OR public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  )
);

-- business_members: owners/admins can remove non-owner members
DROP POLICY IF EXISTS bm_delete ON public.business_members;
CREATE POLICY bm_delete ON public.business_members
FOR DELETE USING (
  public.has_business_role(business_id, auth.uid(), ARRAY['owner','admin'])
  AND role <> 'owner'
);
