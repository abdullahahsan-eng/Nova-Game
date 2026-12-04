-- v12.1.0: link loan payment records to the originating account/Treasury transaction group.
ALTER TABLE loan_payment_records ADD COLUMN transaction_group TEXT;
CREATE UNIQUE INDEX IF NOT EXISTS idx_loan_payment_transaction_group
ON loan_payment_records(transaction_group) WHERE transaction_group IS NOT NULL;
