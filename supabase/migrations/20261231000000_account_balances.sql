-- Migration: 20261231000000_account_balances.sql
-- Purpose: Batch account balances in a single query (replaces N+1
-- per-account account_balance RPC calls from the app).
-- SECURITY INVOKER so RLS on accounts and transactions applies.
CREATE OR REPLACE FUNCTION public.account_balances(
  p_business uuid
)
RETURNS TABLE (
  account_id       uuid,
  current_balance  numeric(18,2)
)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public
AS $$
  SELECT
    a.id,
    a.opening_balance + COALESCE(t.signed_sum, 0)
  FROM public.accounts a
  LEFT JOIN (
    SELECT
      acct.id AS account_id,
      SUM(CASE
            WHEN tx.type = 'credit' AND tx.received_in_account_id = acct.id THEN tx.amount
            WHEN tx.type = 'debit'  AND tx.paid_from_account_id = acct.id THEN -tx.amount
            ELSE 0
          END) AS signed_sum
    FROM public.accounts acct
    JOIN public.transactions tx
      ON tx.business_id = acct.business_id
     AND tx.deleted_at IS NULL
     AND (tx.received_in_account_id = acct.id OR tx.paid_from_account_id = acct.id)
    WHERE acct.business_id = p_business
      AND acct.deleted_at IS NULL
    GROUP BY acct.id
  ) t ON t.account_id = a.id
  WHERE a.business_id = p_business
    AND a.deleted_at IS NULL;
$$;
