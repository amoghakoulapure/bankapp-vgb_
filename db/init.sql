-- ============================================================
--  BankApp — Database Setup Script
--  Run this in your Supabase SQL Editor (or any Postgres console)
-- ============================================================

-- ── accounts table ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS accounts (
    id             SERIAL PRIMARY KEY,
    account_number VARCHAR(20)     UNIQUE NOT NULL,
    holder_name    VARCHAR(100)    NOT NULL,
    email          VARCHAR(100),
    phone          VARCHAR(15),
    balance        NUMERIC(15, 2)  DEFAULT 0.00,
    account_type   VARCHAR(20)     DEFAULT 'savings',  -- savings | current | fixed
    created_at     TIMESTAMP       DEFAULT NOW()
);

-- ── transactions table ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS transactions (
    id          SERIAL PRIMARY KEY,
    account_id  INT             NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    txn_type    VARCHAR(10)     NOT NULL CHECK (txn_type IN ('credit', 'debit')),
    amount      NUMERIC(15, 2)  NOT NULL CHECK (amount > 0),
    description TEXT,
    created_at  TIMESTAMP       DEFAULT NOW()
);

-- ── Indexes for performance ────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_transactions_account ON transactions(account_id);
CREATE INDEX IF NOT EXISTS idx_accounts_number      ON accounts(account_number);

-- ── Sample data (optional — remove before production) ─────────
INSERT INTO accounts (account_number, holder_name, email, phone, balance, account_type) VALUES
    ('ACC-000001', 'Amogha Koulapure', 'amogha@example.com', '9876543210', 50000.00, 'savings'),
    ('ACC-000002', 'Ravi Sharma',      'ravi@example.com',   '9123456789', 25000.00, 'current'),
    ('ACC-000003', 'Priya Nair',       'priya@example.com',  '9012345678', 100000.00, 'fixed')
ON CONFLICT (account_number) DO NOTHING;
