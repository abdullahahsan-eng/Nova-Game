-- Additive migration for configurable loan closure certificate fees and download history.
-- Existing customer balances, ledger rows and Treasury history are not modified.
CREATE TABLE IF NOT EXISTS loan_certificate_settings (
  id TEXT PRIMARY KEY CHECK(id='global'),
  first_free_enabled INTEGER NOT NULL DEFAULT 1,
  fee_amount INTEGER NOT NULL DEFAULT 50000,
  updated_by TEXT,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
INSERT OR IGNORE INTO loan_certificate_settings(id) VALUES('global');
CREATE TABLE IF NOT EXISTS loan_certificate_downloads (
  id TEXT PRIMARY KEY,
  loan_id TEXT NOT NULL REFERENCES demo_loans(id),
  user_id TEXT NOT NULL REFERENCES users(id),
  download_number INTEGER NOT NULL,
  fee_amount INTEGER NOT NULL DEFAULT 0,
  payment_method TEXT NOT NULL CHECK(payment_method IN ('free','account','credit_card')),
  payment_reference TEXT UNIQUE,
  transaction_group TEXT UNIQUE,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(loan_id,download_number)
);
CREATE INDEX IF NOT EXISTS idx_loan_certificate_downloads_user ON loan_certificate_downloads(user_id,created_at DESC);
ALTER TABLE loan_certificate_downloads ADD COLUMN idempotency_key TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS idx_certificate_download_idem ON loan_certificate_downloads(idempotency_key) WHERE idempotency_key IS NOT NULL;
