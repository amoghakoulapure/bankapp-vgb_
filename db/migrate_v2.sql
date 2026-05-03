-- ============================================================
--  BankApp v2 — New tables for customer portal + applications
--  Run this in Supabase SQL Editor
-- ============================================================

-- ── users (customer accounts) ─────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id            SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(15),
    pan           VARCHAR(10),
    password_hash TEXT         NOT NULL,
    created_at    TIMESTAMP    DEFAULT NOW()
);

-- ── account_applications ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS account_applications (
    id                      SERIAL PRIMARY KEY,
    user_id                 INT          REFERENCES users(id) ON DELETE CASCADE,
    full_name               VARCHAR(100) NOT NULL,
    email                   VARCHAR(100) NOT NULL,
    phone                   VARCHAR(15)  NOT NULL,
    pan                     VARCHAR(10)  NOT NULL,
    address                 TEXT         NOT NULL,
    account_type            VARCHAR(20)  NOT NULL, -- savings | current | student | fixed
    status                  VARCHAR(20)  DEFAULT 'pending', -- pending | approved | rejected
    admin_note              TEXT,
    assigned_account_number VARCHAR(12),           -- 12-digit e.g. 100000000001
    created_at              TIMESTAMP    DEFAULT NOW(),
    reviewed_at             TIMESTAMP
);

-- ── Indexes ────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_applications_user   ON account_applications(user_id);
CREATE INDEX IF NOT EXISTS idx_applications_status ON account_applications(status);
CREATE INDEX IF NOT EXISTS idx_users_email         ON users(email);

-- ── Update existing accounts to 12-digit numbers ──────────────
-- (Only run if you want to migrate existing sample data)
-- UPDATE accounts SET account_number = LPAD(CAST(id AS TEXT), 12, '1') WHERE LENGTH(account_number) < 12;
