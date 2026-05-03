-- ============================================================
--  BankApp v5 — Create users table for Customer Portal
--  Run in Supabase SQL Editor
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(150) UNIQUE NOT NULL,
  phone VARCHAR(20) NOT NULL,
  pan VARCHAR(20) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Note: In Supabase, you might need to enable RLS (Row Level Security) 
-- if you plan to use this directly from Supabase client, but since we 
-- use a Java backend connecting via JDBC, standard table creation is fine.
