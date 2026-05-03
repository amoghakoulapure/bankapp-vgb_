-- ============================================================
--  BankApp v6 — Create account_applications table
--  Run in Supabase SQL Editor
-- ============================================================

CREATE TABLE IF NOT EXISTS account_applications (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(150) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  pan VARCHAR(20) NOT NULL,
  address TEXT NOT NULL,
  account_type VARCHAR(50) NOT NULL,
  status VARCHAR(50) DEFAULT 'pending',
  admin_note TEXT,
  assigned_account_number VARCHAR(20),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  reviewed_at TIMESTAMP WITH TIME ZONE
);
