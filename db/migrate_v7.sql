-- ============================================================
--  BankApp v7 — Fund Transfer support columns
--  Run in Supabase SQL Editor (or any Postgres console)
-- ============================================================

-- Add beneficiary metadata columns to transactions table
ALTER TABLE transactions
    ADD COLUMN IF NOT EXISTS beneficiary_account VARCHAR(30),
    ADD COLUMN IF NOT EXISTS beneficiary_ifsc    VARCHAR(20),
    ADD COLUMN IF NOT EXISTS beneficiary_name    VARCHAR(150),
    ADD COLUMN IF NOT EXISTS transfer_type       VARCHAR(20); -- 'internal' | 'external' | NULL

-- Index to quickly look up transfers by beneficiary account
CREATE INDEX IF NOT EXISTS idx_txn_beneficiary ON transactions(beneficiary_account);
