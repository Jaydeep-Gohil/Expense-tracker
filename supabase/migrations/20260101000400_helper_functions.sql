-- Migration: 20260101000400_helper_functions.sql
-- Purpose: Read-side helpers (account balance, business totals) and RLS membership helpers.

-- =========================================================================
-- account_balance: opening_balance + sum(credits) - sum(debits) for an account.
-- SECURITY INVOKER so RLS on accounts and transactions applies.
-- =========================================================================
CREATE OR REPLACE FUNCTION public.account_balance(
  p_business uuid,
  p_account  uuid
)
RETURNS numeric(18,2)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  SELECT
    COALESCE((
      SELECT opening_balance
      FROM public.accounts
      WHERE id = p_account
        AND business_id = p_business
        AND deleted_at IS NULL
    ), 0)
    + COALESCE((
      SELECT
        SUM(CASE
              WHEN type = 'credit' AND received_in_account_id = p_account THEN amount
              WHEN type = 'debit'  AND paid_from_account_id   = p_account THEN -amount
              ELSE 0
            END)
      FROM public.transactions
      WHERE business_id = p_business
        AND deleted_at IS NULL
        AND (received_in_account_id = p_account OR paid_from_account_id = p_account)
    ), 0);
$$;

-- =========================================================================
-- business_totals: income/expense/net for a date range (inclusive).
-- Returns a single row. SECURITY INVOKER so RLS on transactions applies.
-- =========================================================================
CREATE OR REPLACE FUNCTION public.business_totals(
  p_business uuid,
  p_from     date DEFAULT NULL,
  p_to       date DEFAULT NULL
)
RETURNS TABLE (
  total_income  numeric(18,2),
  total_expense numeric(18,2),
  net           numeric(18,2)
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  SELECT
    COALESCE(SUM(CASE WHEN type = 'credit' THEN amount ELSE 0 END), 0) AS total_income,
    COALESCE(SUM(CASE WHEN type = 'debit'  THEN amount ELSE 0 END), 0) AS total_expense,
    COALESCE(SUM(CASE WHEN type = 'credit' THEN amount
                      WHEN type = 'debit'  THEN -amount
                      ELSE 0 END), 0) AS net
  FROM public.transactions
  WHERE business_id = p_business
    AND deleted_at IS NULL
    AND (p_from IS NULL OR occurred_on >= p_from)
    AND (p_to   IS NULL OR occurred_on <= p_to);
$$;

-- =========================================================================
-- Membership/role checks for RLS policies.
-- SECURITY DEFINER prevents infinite recursion when policies on
-- public.business_members check membership in public.business_members.
-- =========================================================================
CREATE OR REPLACE FUNCTION public.is_business_member(
  p_business uuid,
  p_user     uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.business_members
    WHERE business_id = p_business
      AND user_id = p_user
      AND (p_user = auth.uid() OR current_setting('role', true) = 'service_role')
  );
$$;

CREATE OR REPLACE FUNCTION public.has_business_role(
  p_business uuid,
  p_user     uuid,
  p_roles    text[]
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.business_members
    WHERE business_id = p_business
      AND user_id = p_user
      AND role = ANY (p_roles)
      AND (p_user = auth.uid() OR current_setting('role', true) = 'service_role')
  );
$$;

-- =========================================================================
-- shares_business_with: true when the caller and target user belong to at
-- least one common business. Used by profiles SELECT policy so team member
-- lists can display co-member names/emails without exposing other users.
-- =========================================================================
CREATE OR REPLACE FUNCTION public.shares_business_with(
  p_other_user uuid
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.business_members me
    JOIN public.business_members them
      ON them.business_id = me.business_id
    WHERE me.user_id = auth.uid()
      AND them.user_id = p_other_user
  );
$$;

-- add_business_member_by_email: allows an owner/admin to add an existing
-- user (by email) to a business without exposing auth.users to clients.

CREATE OR REPLACE FUNCTION public.add_business_member_by_email(
  p_business uuid,
  p_email    text,
  p_role     text DEFAULT 'member'
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_target_user uuid;
  v_member_id   uuid;
  v_clean_email text := lower(trim(p_email));
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF NOT public.has_business_role(p_business, auth.uid(), ARRAY['owner', 'admin']) THEN
    RAISE EXCEPTION 'Only business owners and admins can add members';
  END IF;

  IF p_role NOT IN ('admin', 'member', 'viewer') THEN
    RAISE EXCEPTION 'Invalid role: %. Allowed roles are admin, member, viewer.', p_role;
  END IF;

  SELECT u.id INTO v_target_user
  FROM auth.users u
  WHERE lower(u.email) = v_clean_email
  LIMIT 1;

  IF v_target_user IS NULL THEN
    RAISE EXCEPTION 'No registered user found with email %', v_clean_email;
  END IF;

  INSERT INTO public.profiles (id, email)
  VALUES (v_target_user, v_clean_email)
  ON CONFLICT (id) DO UPDATE
    SET email = COALESCE(public.profiles.email, EXCLUDED.email);

  INSERT INTO public.business_members (business_id, user_id, role, invited_by)
  VALUES (p_business, v_target_user, p_role, auth.uid())
  ON CONFLICT (business_id, user_id) DO NOTHING
  RETURNING id INTO v_member_id;

  IF v_member_id IS NULL THEN
    RAISE EXCEPTION 'User % is already a member of this business', v_clean_email;
  END IF;

  RETURN v_member_id;
END;
$$;
