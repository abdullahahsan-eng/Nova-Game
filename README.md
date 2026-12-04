# NovaBank v8.2.0 – Compensation & Payroll Controls Edition

Fictional banking simulator built on Cloudflare Workers and D1. This release adds employee self-service salary advances, Super Admin approvals, advance recovery through payroll, immutable payslip snapshots with professional browser PDF/print output, and employee archive/restore.

## Employee workflow
1. Super Admin registers an existing active NovaBank customer as an employee and links their active savings account.
2. The employee signs in through the existing customer portal. The **Employee Payroll** navigation item appears only when an active employee record is linked to that signed-in customer.
3. Employee submits a salary advance request with amount, per-payroll adjustment and reason.
4. Super Admin approves/rejects in Payroll Control. Approval checks Treasury funds and credits the employee's linked active account.
5. The next matching weekly/monthly payroll draft includes the configured advance adjustment.
6. Super Admin reviews payment method/reference and executes the payroll batch.
7. The paid payroll item generates an immutable payslip snapshot. Employee and Super Admin can select Print / Save PDF and choose Save as PDF in the browser print dialog.
8. Super Admin can archive/restore employees. Archived employees are excluded from new payroll runs; historical data is retained.

## Data and deployment safety
- Preserve your existing Cloudflare D1 database, database ID and binding.
- Do not drop, recreate, reset or reseed D1.
- `schema.sql` and `wrangler.toml` are unchanged in this patch.
- Worker applies additive payroll migrations with `CREATE TABLE IF NOT EXISTS` and `ensureColumn`.
- Replace only the nine files listed in `PATCH_NOTES.md`; keep all other repository files and Cloudflare settings.
- Back up D1 and test on a staging Worker before broad deployment.

## Access control
- Employee self-service is tied to the existing customer login and can access only the authenticated employee's own payroll records.
- Only Super Admin can approve/reject advances, archive/restore employees, create/approve payroll batches and access the full payslip archive.

## Validation limitations
JavaScript syntax checks and local SQLite migration/workflow smoke tests passed. Live Cloudflare D1 integration and browser print rendering were not available in this environment; verify those in your staging deployment.


## v8.2.0 – Compensation & Payroll Controls
- Super Admin can revise recurring basic salary, incentive and deductions with effective date and reason; changes are audited and apply to future payroll drafts.
- Draft payroll items support period-specific one-time incentive and deduction edits; batch totals recalculate.
- Compensation history is stored in an additive table. Existing customer, account, ledger and payroll history is preserved.

## Compensation controls (v8.2.0)
- Super Admin can revise recurring basic salary, incentive and deductions from each active employee card. Each change requires an effective date (not later than today) and a reason.
- Changes are blocked while the employee has an open draft payroll item, and apply to future drafts only.
- A compensation audit history preserves opening salary values and each later revision.
- During draft payroll review, Super Admin can set period-specific one-time incentive and deduction values per employee. Net pay and the batch total recalculate before approval.

## Nova Credit Intelligence & QuickPay (v10 draft)
- Customer Credit Intelligence score preview is visible without a subscription; detailed report access is subscription-gated.
- Subscription pricing: ₹1,000 / 30 days, ₹4,500 / 180 days, ₹9,000 / 365 days.
- Internal simulator score range: 300–900. Loan/card application submission captures an immutable score snapshot for staff review.
- QuickPay beneficiary verification uses a 10-minute cooling period. Transfers above ₹50,000 charge 0.5% on the full transfer amount.
- Feature tables are created additively by the Worker. An optional additive SQL file is in `migrations/001_credit_intelligence_quickpay.sql`; worker-managed score columns are added idempotently.
- Before production deployment: take a D1 backup, test against a cloned D1 database, and verify all transaction paths in the deployed Worker. This package has not been live-tested against Cloudflare D1.

### Refund Management & payment confirmations (draft patch)
The Super Admin portal now includes a Refund Management tab for full or partial refunds against supported debit entries. Refunds are recorded as separate ledger/audit entries; source transactions are never deleted. Customer payment flows show a full-screen confirmation after a successful API response. Before production deployment, take a D1 backup, test on a cloned D1 database, and run concurrency and reversal regression tests. The refund module currently supports account transfers, Credit Intelligence subscriptions, and QuickPay fee entries; it intentionally excludes loan/card repayments and card-bill reversal until their linked product accounting is implemented.


### v11.1 Card & Loan Servicing
- Apply migration `migrations/003_card_annual_fee_billing.sql` after the existing v11.0 migrations.
- Super Admin → Products & Pricing → **Run due annual card fees**. Only active/blocked cards past their first anniversary with a positive annual fee are considered; each card is billed at most once per calendar year.
- Customers can make a principal part-payment from Cards & Loans. The simulator recalculates the remaining 0% demo installment schedule.
- Take a D1 backup before applying migrations. Never reset production D1 or rerun `schema.sql` over an existing production database.


## v11.2.0
See `PATCH_NOTES.md` for the loan statement, foreclosure quote and annual card-fee waiver controls included in this release.


### v11.3.0 Loan servicing
This release adds customer-facing loan statement and closure-certificate views, and allows a principal part-payment to either reduce the EMI or retain the EMI and reduce the remaining tenure. Closed loans remain visible in the customer loan list. The existing foreclosure payment, admin approval/rejection and reversal flow is retained. No database migration is required.


## v11.4.0 – Advanced Credit & Lending Suite (unified release)
This release extends the existing v11.3.1 Worker/D1 architecture. It is a fictional banking simulator, not a real credit decision or bank offer.

### Included
- Adds the Nova Rewards Card product to the existing credit-card catalogue. Its annual fee is fixed at zero by the Super Admin pricing endpoint; issued cards retain their fee snapshots. Infinite Card defaults to invite-only; Super Admin can switch its access mode to open.
- Customer credit-limit enhancement requests with income, employment, obligations, proof reference and reason; Super Admin review can approve, reject or issue a lower-limit counter-offer.
- Super Admin pre-approved limit offers. Customer acceptance applies the offered limit only to an active card when outstanding does not exceed the offered limit.
- Premium card invitations with expiry and fee snapshot. Acceptance converts the invitation into a normal card application for eligibility review; invitation acceptance is not card approval.
- Customer upgrade/downgrade requests with pricing snapshot; Super Admin review checks the card is active and outstanding is cleared. Approval records the lifecycle decision; replacement-card issuance remains a separate step and the old card is intentionally retained.
- Versioned loan counter-offers with amount, interest rate, tenure, processing fee, expiry, EMI and total-repayment estimate. Customer consent is recorded; accepted terms are snapshotted on the loan application.
- Customer Credit & Lending Offers Centre and Super Admin Advanced Credit & Lending panel.
- Additive D1 tables and idempotent Worker-managed columns. Existing ledger entries and card/loan records are not deleted.

### New API surfaces
- `GET /api/credit-offers`
- `POST /api/cards/limit-enhancement`
- `POST /api/card-offers/respond`
- `POST /api/cards/lifecycle-request`
- `GET /api/admin/credit-suite`
- `POST /api/admin/credit-suite/action`

### Important limitations
- Card upgrade/downgrade approval records the decision and lifecycle event but does not yet issue the replacement virtual card. Existing card remains active until issuance is completed.
- Invitation acceptance creates a standard card application; normal verification and Super Admin approval are still required.
- Loan counter-offer interest/EMI/total repayment are stored as accepted terms. Verify downstream sanction/disbursement and customer statement displays on staging before enabling the workflow for demo users.
- Income-proof attachment upload is not implemented; the customer can enter a proof reference/note.
- This package has not been deployed to Cloudflare or live D1-tested in this workspace.

### Deployment
1. Back up the existing D1 database and test against a cloned/staging database.
2. Apply `migrations/004_advanced_credit_lending_suite.sql` once using your existing database binding. Do not run `schema.sql` over the existing database.
3. Deploy the updated Worker and public assets using the current Wrangler configuration; keep the existing D1 database ID, binding, secrets and auth settings.
4. Sign in as Super Admin and verify the Advanced Credit & Lending Suite panel. Test customer limit request, pre-approved offer consent, card invitation conversion, upgrade/downgrade request review, pricing edits and loan counter-offer consent.
5. Verify the original card outstanding, ledger, loan schedule and audit history remain intact. Do not reset or recreate D1.


# v12.0.0 – Separate Cards & Loans Dashboard (implementation build)
- Customer navigation now separates **My Cards** and **My Loans** into independent dashboard views.
- Loan dashboard shows portfolio summary metrics and individual loan cards.
- Loan cards use a compact `paid / total EMIs` progress indicator. Detailed EMI schedule remains available under an expandable section; the underlying EMI schedule and payment history are retained.
- Card dashboard shows credit limit, outstanding, available credit, active card count, card-specific actions, recent card transactions and links to the existing Credit & Offers Centre.
- Customer limit enhancement and card upgrade/downgrade request actions are now available directly from each active card.
- Existing card, loan, repayment, statement, foreclosure and approval endpoints are reused. No D1 schema or migration changes are required for this dashboard foundation.

## v12.0.0 implementation status
This ZIP is the first implementation build of the approved v12.0.0 scope, not the completed full release. The following approved items still require implementation and verification before calling the release complete:
- Full AutoPay mandate and debit execution workflow.
- Loan top-up request, admin review, consent and disbursement workflow.
- Unified Credit Profile and credit utilisation analytics in the new dashboard.
- Complete Document Centre aggregation for sanction letters, statements, receipts and certificates.
- Admin-side dedicated Card and Loan management dashboard refinements.
- Full workflow, accessibility, responsive layout and live staging regression tests.

No live Cloudflare deployment or production D1 change was performed. Preserve the current D1 database and test on a cloned staging database.


# v12.1.0 – Credit Hub & Loan Payment Reconciliation
- Added a dedicated Super Admin Credit Hub tab and moved the Advanced Credit & Lending Suite controls into it.
- Added a Super Admin-only Loan Payment Reconciliation queue.
- The queue matches an existing customer-account ledger debit and Treasury loan-repayment credit by the same transaction group and amount.
- Recovery restores only the missing `loan_payment_records` history row; it does not debit the customer, post Treasury again, or change loan outstanding.
- Added `transaction_group` to loan payment records through additive migration `005_loan_payment_reconciliation.sql`; new EMI and part-payment records persist their source group.
- Customer credit offers are now placed in My Cards and My Loans rather than injected into the general dashboard.
- Restored the debit card preview inside My Cards.
- Closed loans are separated into a Loan Archive with statement and closure-certificate actions.
- No live Cloudflare deployment or production D1 data change was performed.

## v12.2.0 – Certificate fees and statement PDF

1. Back up the current D1 database and deploy to a staging Worker first.
2. Apply the additive migration `migrations/006_certificate_fee_controls.sql` after migration 005. Do not run the full `schema.sql` against an existing database.
3. Deploy the updated Worker and `public/` assets together.
4. In the Super Admin portal, open Credit Hub → Loan Closure Certificate Controls. The default is first eligible download free per loan and ₹500 for subsequent downloads. Change these controls only after testing.
5. Test a closed demo loan: first certificate download, second download paid from an account, second download paid from a credit card, insufficient balance/available credit, blocked/closed card, duplicate payment request with the same idempotency key, and the download history.
6. Confirm the account-payment path reduces the account balance and adds one account ledger row; the card-payment path increases card outstanding and adds one card transaction; both create one Treasury revenue row and one download entitlement.
7. Test account statement Print / Save PDF and CSV export using date/type filters.
8. Review `PATCH_NOTES.md` for scope and remaining work. This build has not been deployed to the live Cloudflare Worker or tested against production D1.

The certificate fee system is a fictional simulator feature. It does not process real bank/card payments.
