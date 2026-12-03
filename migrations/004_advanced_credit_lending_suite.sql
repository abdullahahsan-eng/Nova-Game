-- NovaBank v11.4.0 Advanced Credit & Lending Suite (additive only)
CREATE TABLE IF NOT EXISTS card_limit_requests (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),card_id TEXT NOT NULL REFERENCES virtual_cards(id),
 requested_limit INTEGER NOT NULL CHECK(requested_limit>0),monthly_income INTEGER NOT NULL DEFAULT 0,
 employment_type TEXT NOT NULL DEFAULT '',income_proof_note TEXT NOT NULL DEFAULT '',existing_obligations INTEGER NOT NULL DEFAULT 0,
 reason TEXT NOT NULL DEFAULT '',status TEXT NOT NULL DEFAULT 'pending',offered_limit INTEGER,
 admin_note TEXT NOT NULL DEFAULT '',created_at TEXT NOT NULL DEFAULT (datetime('now')),reviewed_at TEXT,reviewed_by TEXT);
CREATE TABLE IF NOT EXISTS card_limit_offers (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),card_id TEXT NOT NULL REFERENCES virtual_cards(id),
 offered_limit INTEGER NOT NULL CHECK(offered_limit>0),expires_at TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'pending',
 message TEXT NOT NULL DEFAULT '',created_by TEXT,created_at TEXT NOT NULL DEFAULT (datetime('now')),responded_at TEXT);
CREATE TABLE IF NOT EXISTS card_upgrade_requests (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),card_id TEXT NOT NULL REFERENCES virtual_cards(id),
 request_type TEXT NOT NULL CHECK(request_type IN ('upgrade','downgrade')),target_product TEXT NOT NULL,
 fee_snapshot_json TEXT NOT NULL DEFAULT '{}',status TEXT NOT NULL DEFAULT 'pending',admin_note TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT (datetime('now')),reviewed_at TEXT,reviewed_by TEXT);
CREATE TABLE IF NOT EXISTS card_invitations (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),product_code TEXT NOT NULL,offered_limit INTEGER NOT NULL,
 fee_snapshot_json TEXT NOT NULL DEFAULT '{}',expires_at TEXT NOT NULL,message TEXT NOT NULL DEFAULT '',
 status TEXT NOT NULL DEFAULT 'sent',created_by TEXT,created_at TEXT NOT NULL DEFAULT (datetime('now')),responded_at TEXT);
CREATE TABLE IF NOT EXISTS loan_counter_offers (
 id TEXT PRIMARY KEY,application_id TEXT NOT NULL REFERENCES loan_applications(id),user_id TEXT NOT NULL REFERENCES users(id),
 version INTEGER NOT NULL,offered_amount INTEGER NOT NULL,interest_rate REAL NOT NULL DEFAULT 0,tenure_months INTEGER NOT NULL,
 processing_fee INTEGER NOT NULL DEFAULT 0,expires_at TEXT NOT NULL,notes TEXT NOT NULL DEFAULT '',
 status TEXT NOT NULL DEFAULT 'pending',created_by TEXT,created_at TEXT NOT NULL DEFAULT (datetime('now')),
 responded_at TEXT,consent_snapshot_json TEXT NOT NULL DEFAULT '{}',emi_amount INTEGER NOT NULL DEFAULT 0,total_repayment INTEGER NOT NULL DEFAULT 0,UNIQUE(application_id,version));
CREATE TABLE IF NOT EXISTS offer_acceptance_records (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL,offer_type TEXT NOT NULL,offer_id TEXT NOT NULL,
 decision TEXT NOT NULL,terms_snapshot_json TEXT NOT NULL,created_at TEXT NOT NULL DEFAULT (datetime('now')));
CREATE TABLE IF NOT EXISTS card_lifecycle_events (
 id TEXT PRIMARY KEY,user_id TEXT NOT NULL,card_id TEXT NOT NULL,event_type TEXT NOT NULL,details_json TEXT NOT NULL DEFAULT '{}',
 actor_user_id TEXT,created_at TEXT NOT NULL DEFAULT (datetime('now')));
CREATE INDEX IF NOT EXISTS idx_card_limit_status ON card_limit_requests(status,created_at);
CREATE INDEX IF NOT EXISTS idx_loan_counter_status ON loan_counter_offers(user_id,status,expires_at);

-- Worker adds counter_offer_* columns to loan_applications idempotently via ensureColumn().
