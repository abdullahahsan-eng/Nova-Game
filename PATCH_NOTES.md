# NovaBank v8.2.0 – Compensation & Payroll Controls Edition

## Release contents
- Extends the v8.0.0 Staff Banking & Payroll foundation.
- Employee self-service is exposed through the employee's existing NovaBank customer login. Only the linked employee can view their own advance requests and payslips.
- Employees can request a salary advance with an amount, a per-payroll adjustment amount, and a reason.
- Super Admin can approve or reject requests. Approval checks Treasury funds, credits the employee's linked active account, records an account ledger entry, Treasury movement, notification and audit event.
- Approved advances are included in the next matching weekly/monthly payroll draft as an adjustment. Outstanding is reduced only when the payroll batch is paid.
- Paid payroll items generate immutable payslip snapshots with employee, period, earnings, deductions, advance adjustment, net pay, payment method/reference and unique payslip number.
- Employees and Super Admins can print payslips or use the browser print dialog's Save as PDF option. The layout is a professional A4 salary slip.
- Super Admin can archive and restore employees. Archived employees are excluded from new payroll batches and employee self-service; historical records remain.
- Payroll Control includes employee archive/restore, advance approvals and payslip archive.
- Customer, Super Admin and Branch Counter footers show v8.2.0.

## Files changed in this release
- `worker.js`
- `public/admin.html`
- `public/admin.js`
- `public/index.html`
- `public/app.js`
- `public/branch.html`
- `public/sw.js`
- `README.md`
- `PATCH_NOTES.md`

## D1 data safety
- No `DROP TABLE`, database reset, or destructive data migration is included.
- `payroll_employees` and `payroll_advances` are extended in place using additive `ensureColumn` migrations.
- `payroll_payslips` is created with `CREATE TABLE IF NOT EXISTS`.
- `schema.sql` and `wrangler.toml` are intentionally unchanged. Do not reset or recreate your D1 database and do not change its binding/database ID.
- Existing customer users, accounts, balances, transaction ledger, loans, cards and audit history are not intentionally rewritten by the schema migration.
- Employee archive is a soft archive. No permanent employee delete endpoint is provided.

## Workflow
1. Super Admin registers an existing customer and links their active savings account.
2. Employee signs in using their existing customer login and sees an Employee Payroll navigation item if an active employee record is linked.
3. Employee submits an advance request. Super Admin approves or rejects it in Payroll Control.
4. Approved advance is credited to the employee's linked active account after a Treasury funds check.
5. The next matching payroll draft includes the configured advance adjustment. Super Admin reviews payment method and reference and approves the batch.
6. On successful payroll execution, the advance outstanding is reduced and an immutable payslip snapshot is generated.
7. Employee or Super Admin selects Print / Save PDF and chooses Save as PDF in the browser dialog.
8. Super Admin can archive or restore an employee. Archiving does not delete payroll, payslip, advance, customer, account, or ledger history.

## Permissions
- Employee: own advance request, own advance status/history, own payslips.
- Super Admin: employee registration, archive/restore, advance approval/rejection, payroll batch creation/approval, all payslips.
- Employee self-service endpoints verify the authenticated user ID against the active employee record. Admin mutations require Super Admin.

## Validation performed
- `node --check` passed for `worker.js`, `public/admin.js`, `public/app.js`, `public/branch.js`, and `public/sw.js`.
- In-memory SQLite smoke test passed for existing `schema.sql`, additive payroll table/column migration, advance request/approval data flow, advance recovery on payroll, payslip snapshot persistence, and archive/restore history retention.
- Live Cloudflare Worker/D1 integration and browser print rendering were not available in this workspace. Test on a staging Worker and a demo employee before deploying broadly.

## Deploy carefully
1. Export/backup your current D1 database and keep a copy of your current repository.
2. Replace only the nine files listed above, preserving the repository folder structure.
3. Keep the existing `schema.sql`, `wrangler.toml`, D1 database ID/binding, secrets and all other environment settings unchanged.
4. Commit/push and deploy using your existing Cloudflare Worker/Assets workflow.
5. Test an advance request, Super Admin approval, linked account credit, payroll deduction, payroll execution, employee payslip PDF, archive and restore.
6. Do not run any database reset or destructive schema command.


## v8.2.0 – Compensation & Payroll Controls
- Added auditable compensation history and Super Admin salary-structure updates.
- Added per-period incentive and deduction controls on draft payroll items with net-pay and batch-total recalculation.
- Compensation changes are blocked while the employee has an open draft payroll item to avoid ambiguous snapshots.
- Additive D1 table only: `payroll_compensation_history`; no database reset or destructive migration.

## v8.2.0 compensation controls
- Recurring salary structure editor for basic salary, default incentive and default deductions, with effective date and mandatory reason.
- Additive `payroll_compensation_history` table with opening snapshot and immutable change history.
- Per-period incentive and deduction editing in draft payroll; net pay and batch totals recalculate.
- Salary structure updates are blocked while an affected employee has a draft payroll item.

## Files changed in this release
- `worker.js`
- `public/admin.html`
- `public/admin.js`
- `public/index.html`
- `public/branch.html`
- `README.md`
- `PATCH_NOTES.md`

## v10.0 / v10.1 — Nova Credit Intelligence & Nova QuickPay (implementation draft)
- Added additive tables for paid Credit Intelligence subscriptions, internal credit report snapshots, QuickPay beneficiaries, and idempotent QuickPay transfers.
- Credit Intelligence plans: ₹1,000 / 30 days, ₹4,500 / 180 days, ₹9,000 / 365 days. Detailed customer report is subscription-gated; score preview remains visible.
- Internal score range is 300–900 and is labelled as a simulator score, not CIBIL or a bureau score.
- Report includes utilization, loans, cards, applications, repayment records, late EMI count and suggested loan/card limits; browser print supports Save as PDF.
- QuickPay beneficiary verification starts a 10-minute cooling period. Transfers over ₹50,000 carry 0.5% on the full transfer amount. Fee is confirmed before payment; receipt is printable.
- QuickPay transfer requests carry a unique idempotency key to reduce duplicate payment risk.
- Existing tables are not dropped or rebuilt. Worker lazily creates feature tables; `migrations/001_credit_intelligence_quickpay.sql` is an optional additive migration for controlled deployment.
- This draft has not been tested against a live Cloudflare D1 database. Back up D1 and validate on a cloned database before deployment.

## Refund Management & Payment Confirmation Hardening (draft patch)
- Added Super Admin Refund Management API and screen for full/partial refunds against supported original debit ledger entries (`transfer_out`, `credit_report_subscription`, `quickpay_transfer_fee`).
- Refunds create separate `refund_credit` ledger entries and immutable refund audit records; original entries are retained.
- Transfer reversals also debit the matching recipient account and are blocked if the matching credit cannot be found or the recipient lacks available balance.
- Added subscription idempotency key storage and duplicate-response handling; customer plan buttons lock while a purchase is processing.
- Added a full-screen customer payment confirmation with print/save-PDF action for normal account transfer, QuickPay, subscription purchase, card-bill payment and loan-payment API success responses.
- Added a QuickPay submit lock and stable request key during retries.
- Added additive `transaction_refunds` table to migration 001. Worker also creates it lazily and adds the subscription idempotency column/index.
- Scope note: refund UI currently lists and processes the supported ledger types above. Loan/card repayment and card-bill reversals are deliberately not offered until linked product-balance reversal logic is implemented and tested.
- Validation completed locally: JavaScript syntax checks and SQLite additive migration smoke test. Live Cloudflare Worker/D1 deployment and end-to-end concurrent transaction tests remain outstanding.


## v11.0 — Vehicle loan and card product foundation (Dec 2026)
- Added an additive, versioned lending product catalogue for New/Used Car and Bike loans plus Silver, Platinum, Signature and Infinite cards.
- Added Super Admin pricing editor with validation, active/inactive controls, audit events and immutable pricing history.
- Added vehicle details and product selection to customer loan applications; product-specific tenure, vehicle condition, down-payment and maximum-finance checks run server-side.
- Added card variant selection and application-time snapshots for joining fee, annual fee, rewards and limit bands. Card joining fee now follows the approved variant snapshot at activation.
- Loan applications retain a pricing snapshot; vehicle-loan processing, file, documentation and valuation charges are calculated at approval and withheld from net disbursement. Treasury records gross principal outflow and fee revenue separately.
- Existing personal/demo loan defaults and legacy card applications retain backward-compatible fallback handling.
- All schema changes are additive and worker migration is guarded with PRAGMA-based column checks. No live D1 changes are performed by this source patch.
- Follow-up scope still required: annual card fee billing/waivers, full customer-facing fee disclosure and card/loan servicing refinements.


## v11.1.0 — Card & Loan Servicing

- Added Super Admin annual credit-card fee billing for eligible cards after the first anniversary. A unique card/year record makes repeat runs idempotent. Annual fees post to card outstanding, card transaction history, Treasury and audit history.
- Added customer principal part-payment for active demo loans. Part-payments debit the linked account, create a ledger/payment record, reduce principal outstanding and recalculate remaining scheduled demo installments.
- Added customer portal action for principal part-payment and Super Admin action to run due annual card fees.
- Updated sanction advice and approved-loan fee display to show saved processing rate, file, documentation and valuation charges.
- Added additive migration `003_card_annual_fee_billing.sql`. No existing customer, account, card, loan or transaction rows are deleted or reset.
- Simulator only: no real credit, money, interest or regulated banking service is provided.


# NovaBank v11.2.0 — Loan Statements & Card Fee Waiver Controls

## Included
- Customer API for a consolidated loan statement: loan snapshot, repayment records, EMI schedule and related account-ledger entries.
- Customer API for a live foreclosure quote showing current outstanding principal and explicitly disclosed configured charges. Current simulator default is zero additional foreclosure charge unless separately configured in a future release.
- Super Admin lending-product pricing editor now supports an annual-fee waiver purchase-spend threshold for each credit-card product.
- Annual card-fee run checks eligible purchase transactions over the trailing 365 days. If the configured threshold is met, it records a unique card/year waiver, sends a customer notification and writes an audit event instead of charging the annual fee.
- Existing annual fee billing remains manually initiated by Super Admin; this release does not silently add a Cron Trigger or automatic scheduled billing.

## Data safety
- Additive table only: `card_annual_fee_waivers`.
- Existing card fee billing table and unique card/year idempotency remain in place.
- No existing rows are deleted or reset. No changes to D1 binding, database ID or `schema.sql`.
- The waiver spend threshold is configured in rupees in Super Admin pricing and stored in the existing versioned `lending_products.pricing_json`.
- Waiver qualification uses `card_transactions.type='purchase'` within the trailing 365 days. Other transaction types are excluded.

## API additions
- `GET /api/loans/:id/statement`
- `GET /api/loans/:id/foreclosure-quote`

## Deployment
1. Back up D1 and test on a cloned/staging database first.
2. Replace only the files listed in the ZIP's `PATCH_NOTES.md`.
3. Preserve `schema.sql`, `wrangler.toml`, D1 binding/database ID and secrets.
4. Deploy the Worker using the existing deployment workflow.
5. Test a loan statement, foreclosure quote, card product threshold update, annual fee run below threshold and above threshold, plus repeat run idempotency.

## Not included in this release
- Scheduled automatic annual-fee execution (manual Super Admin run is retained).
- Foreclosure payment reversal/approval redesign; the existing closure-request workflow remains authoritative.
- New EMI-vs-tenure part-payment selection. Existing part-payment behavior remains the reduce-EMI implementation.
- Customer statement UI and downloadable PDF presentation; statement data API is available for the next UI increment.

Simulator only. NovaBank does not provide real credit, money, interest or regulated banking services.


## v11.3.0 – Loan Closure & Repayment Management
- Added reduce-tenure vs reduce-EMI choice for principal part-payments.
- Reduce-tenure keeps the current EMI and shortens the remaining schedule; unused pending installments are marked cancelled (history is retained).
- Added customer loan statement view using the existing statement API.
- Closed loans remain visible in the customer loan list and expose a closure certificate view after admin approval.
- Added authenticated closure-certificate API for fully closed loans.
- Existing foreclosure quote, full-payment request, Super Admin approval/rejection and reversal workflow retained.
- No schema migration required.


## v11.3.1 – Statement & Certificate UI
- Replaced plain-text loan statement with responsive branded statement layout, repayment history and EMI schedule tables, summary metrics and print-to-PDF support.
- Redesigned loan closure certificate with branded layout, closure seal, structured account details and print-to-PDF support.
- Fixed literal `\n` display in the old statement output by rendering structured HTML.
- Frontend-only update; no Worker, schema, migration or D1 changes.


# v11.4.0 – Advanced Credit & Lending Suite
- Unified extension of the existing v11.3.1 codebase; preserves the existing Worker, D1 binding, ledger and card/loan tables.
- Added Nova Rewards Card with zero annual fee, configurable joining fee and pricing snapshots. Infinite Card defaults to invite-only and its access mode is Super Admin configurable.
- Added customer limit enhancement requests, Super Admin decisions/counter-offers and pre-approved limit offers with customer consent.
- Added card invitations with expiry, pricing snapshots and conversion into a normal application after acceptance.
- Added customer card upgrade/downgrade requests and Super Admin review with lifecycle audit events. Replacement card issuance is not included yet; the existing card is retained.
- Added versioned loan counter-offers, EMI/total repayment calculation, expiry and consent snapshots.
- Added customer offer centre and Super Admin suite panel.
- Migration `004_advanced_credit_lending_suite.sql` creates additive tables only. Worker adds loan snapshot columns using idempotent `ensureColumn`.
- No live Cloudflare deployment or D1 test was performed. Follow the v11.4.0 README staging checklist.


# v12.0.0 – Separate Cards & Loans Dashboard (implementation build)
- Split customer navigation into My Cards and My Loans.
- Added loan/card summary metrics and independent dashboard containers.
- Replaced the always-expanded EMI list in loan cards with a paid/total progress bar; full EMI details remain expandable and stored.
- Added card-specific customer actions for limit enhancement and upgrade/downgrade requests using existing v11.4 API routes.
- No schema migration or database reset required for this UI foundation.
- This is not yet the complete approved scope: AutoPay, Loan Top-up, unified Credit Profile/Utilisation, full Document Centre and dedicated Admin dashboard refinements remain pending.


# v12.1.0 – Credit Hub & Loan Payment Reconciliation
- Dedicated Credit Hub admin tab.
- Reconciliation queue for matching account debit + Treasury credit pairs with missing loan payment history.
- Safe recovery writes only the missing payment-history record; no duplicate debit/Treasury posting.
- Transaction group is stored for new EMI and part-payment records.
- Customer offer widgets moved into card/loan sections; debit card restored in My Cards.
- Closed loans separated into Loan Archive.
- Additive D1 migration: `migrations/005_loan_payment_reconciliation.sql`.

# v12.2.0 – Certificate Fee Controls & PDF Statements (implementation build)
- Added Super Admin controls for enabling/disabling the first free loan-closure-certificate download and setting the subsequent download fee (default ₹500).
- Added per-loan certificate download history with download number, payment method, fee and reference.
- Added certificate fee settlement from the customer's active NovaBank account or active NovaBank credit card. Account payment debits the selected account; card payment increases the selected card's outstanding amount and records a card transaction.
- Added Treasury revenue posting, receipt reference, customer notification and audit event for paid certificate downloads.
- Added an idempotency key to certificate payment requests so a retry with the same key returns the original result rather than charging again.
- Certificate download requires a payment/download entitlement ID returned by the payment step.
- Added account statement Print / Save PDF alongside the existing CSV export. Browser print dialog is used to save a PDF.
- Added additive migration `006_certificate_fee_controls.sql`. Do not rerun `schema.sql` against production.
- This implementation build does not include AutoPay mandate execution, loan top-up disbursement, or a complete all-document aggregation centre. Those remain future work and are not represented as completed.
- No live Cloudflare deployment or production D1 changes were performed. Test on a staging database clone first.


## v12.9.1 — Premium public landing page
- Updated public top navigation to NovaBank, Open Account, Customer Login and Support.
- Moved Forgot Username & Password and Help & Account Access into the Support dropdown while retaining their existing workflows.
- Added a responsive public product showcase for Cards, Personal Loans, Vehicle Loans, Offers & Rewards, Nova QuickPay and Credit Intelligence.
- Added landing-page account/login calls to action and refreshed frontend asset cache versions.
- No Worker API, D1 schema, or migrations changed.


## v12.9.2 — Public landing and customer workspace separation
- Replaced the large hero Open Account CTA with a Schedule of Charges PDF link; the top navigation Open Account action remains available.
- Kept Schedule of Charges in the public footer and removed it from customer dashboard navigation.
- Added a customer Download Centre with shortcuts to existing transaction statements and loan documents.
- Public hero, promotion carousel and product showcase are hidden while authenticated; public navigation actions are hidden and Log out remains available.
- No Worker, D1 schema, or migration changes.
