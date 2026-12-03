-- NovaBank v11.1: card annual-fee idempotency ledger.
-- Additive only. Existing customers, cards, balances and transactions are preserved.
CREATE TABLE IF NOT EXISTS card_annual_fee_billing (
  id TEXT PRIMARY KEY,
  card_id TEXT NOT NULL REFERENCES virtual_cards(id),
  billing_year INTEGER NOT NULL,
  amount INTEGER NOT NULL CHECK(amount > 0),
  transaction_group TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(card_id, billing_year)
);
CREATE INDEX IF NOT EXISTS idx_card_annual_fee_year ON card_annual_fee_billing(billing_year, created_at DESC);
