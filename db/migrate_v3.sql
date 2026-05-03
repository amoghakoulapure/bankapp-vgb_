-- ============================================================
--  BankApp v3 — Add payment_mode + reference_number to transactions
--  Run in Supabase SQL Editor
-- ============================================================

ALTER TABLE transactions ADD COLUMN IF NOT EXISTS payment_mode    VARCHAR(30) DEFAULT 'cash';
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS reference_number VARCHAR(30);

-- Update existing rows with a reference number
UPDATE transactions
SET reference_number = 'TXN-' || LPAD(CAST(id AS TEXT), 8, '0')
WHERE reference_number IS NULL;
