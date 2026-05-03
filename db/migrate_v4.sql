-- ============================================================
--  BankApp v4 — Migrate ALL account numbers to 12-digit numeric
--  Run in Supabase SQL Editor
-- ============================================================

-- Step 1: Temporarily allow duplicates resolution by migrating with row-number approach
DO $$
DECLARE
  r RECORD;
  new_num BIGINT := 100000000001;
BEGIN
  -- Update all accounts with non-12-digit-numeric numbers
  FOR r IN
    SELECT id FROM accounts
    WHERE account_number !~ '^[0-9]{12}$'
    ORDER BY id
  LOOP
    -- Find next unused 12-digit number
    WHILE EXISTS (
      SELECT 1 FROM accounts WHERE account_number = LPAD(new_num::TEXT, 12, '0')
    ) LOOP
      new_num := new_num + 1;
    END LOOP;
    UPDATE accounts SET account_number = CAST(new_num AS VARCHAR) WHERE id = r.id;
    new_num := new_num + 1;
  END LOOP;
END;
$$;

-- Verify
SELECT id, account_number, holder_name FROM accounts ORDER BY id;
