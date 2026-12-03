-- NovaBank v11.0: configurable vehicle-loan and credit-card product catalogue.
-- Additive only: does not drop, rewrite, or reset existing customer or transaction data.
CREATE TABLE IF NOT EXISTS lending_products (
  product_code TEXT PRIMARY KEY,
  category TEXT NOT NULL CHECK(category IN ('vehicle_loan','credit_card')),
  display_name TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1,
  pricing_json TEXT NOT NULL,
  version INTEGER NOT NULL DEFAULT 1,
  updated_by TEXT,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS product_pricing_history (
  id TEXT PRIMARY KEY,
  product_code TEXT NOT NULL,
  version INTEGER NOT NULL,
  pricing_json TEXT NOT NULL,
  actor_user_id TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(product_code,version)
);
