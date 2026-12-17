# Bilingual content and ShamCash hardening: deployment and rollback

Branch `feature/bilingual-shamcash-hardening`, based on `dac3f87` (the released
app 2.0.1+11 and plugin), not on `main`. Plugin database version `1.5.0`.

## Status

| Area | Status |
| --- | --- |
| Checkout idempotency, safe POST fallback, stock validation | LOCALLY VERIFIED |
| Payment transition guard, safe cleanup, private proofs | LOCALLY VERIFIED |
| English catalog content, search, language-aware caches | LOCALLY VERIFIED |
| Flutter screens translated (Arabic and English) | LOCALLY VERIFIED (analyze and tests only; not reviewed on a device) |
| Electronic payment engine, routes, Flutter flow, admin refunds | LOCALLY VERIFIED against a fake provider |
| ShamCash provider client and encryption | LOCALLY VERIFIED against the official API document 1.0.0 |
| Performance changes | IMPLEMENTED, not measured |
| `createBill` and `getBillInfo` against ShamCash staging (2026-12-14, `wp/tools/shamcash_check.php` from the server) | STAGING VERIFIED |
| Payment, webhook, refund and listing on ShamCash staging; the plugin on a test copy of the store | NOT STAGING VERIFIED |
| Production | NOT APPROVED |

"Locally verified" means PHP tests with stub WordPress/WooCommerce and SQLite,
plus `flutter analyze` and `flutter test`. No real WordPress, MySQL or
WooCommerce was used.

## Not implemented

- Customer preferred language and order locale; localized push, in-app and email
  notifications; localized invoice snapshots.
- English fields in the Flutter admin merchandising and shipping editors (the
  server accepts them; wp-admin edits product and term translations).
- English `title_en` on creating a home section (update accepts it).
- Admin reconciliation screen and settlement/commission reports (the history API
  returns the ledger).
- A layout pass for left-to-right (padding, alignment, number formats, PDF
  invoices remain right-to-left).
- WooCommerce gateway class.

## Before deploying

1. Back up the database and `wp-content`:

   ```sh
   wp db export lexi-before-bilingual-$(date +%F).sql
   tar czf lexi-content-$(date +%F).tar.gz wp-content/plugins/lexi-api wp-content/uploads
   ```

2. Deploy to a staging copy first and run the checks below.
3. If the web server is nginx, deny direct access to private proofs (the
   `.htaccess` the plugin writes is ignored by nginx):

   ```nginx
   location ^~ /wp-content/uploads/lexi-private/ { deny all; }
   ```

## Deploy the plugin

`scripts/deploy-lexi-api-plugin.ps1` copies only the files it is given. Its
default list is not enough for this change. Every file below must go together,
otherwise the plugin reports missing files:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\deploy-lexi-api-plugin.ps1 -Files "lexi-api.php,includes/class-ai-routes.php,includes/class-checkout-idempotency.php,includes/class-localization.php,includes/class-merch.php,includes/class-order-flow.php,includes/class-payment-guard.php,includes/class-payment-reconciliation.php,includes/class-payment-repository.php,includes/class-plugin.php,includes/class-proof-access.php,includes/class-quick-offers.php,includes/class-routes-admin.php,includes/class-routes-checkout.php,includes/class-routes-delivery.php,includes/class-routes-merch.php,includes/class-routes-notifications.php,includes/class-routes-orders.php,includes/class-routes-public.php,includes/class-routes-shamcash.php,includes/class-routes-wishlist.php,includes/class-settings.php,includes/class-shamcash-crypto.php,includes/class-shamcash-client.php,includes/class-shamcash-payments.php,includes/class-shipping-cities.php,includes/class-translation-admin.php,includes/class-translation-search.php"
```

The script installs file by file, so deploy in a quiet hour. Then open any Lexi
dashboard page once so the database upgrade runs.

## Feature flags

Both default to off (Lexi settings page).

| Option | Effect when off |
| --- | --- |
| `lexi_bilingual_content_enabled` | Server content stays Arabic for every request |
| `lexi_shamcash_electronic_enabled` | No new electronic payments; webhooks and reconciliation keep running |

## ShamCash configuration

The client follows ShamCash's API document version 1.0.0 (2026-06-01,
https://shamcash.sy/sc-epay-doc.pdf). Orders complete from the encrypted webhook.
`getBillInfo` covers a missed webhook 10 minutes after the bill was made, and a
daily `getTransactions` check covers the last three days.

Define in `wp-config.php`, never in Git or the database:

| Constant | Value |
| --- | --- |
| `SHAMCASH_ENV` | `staging` or `production` |
| `SHAMCASH_BASE_URL` | from the credentials sheet |
| `SHAMCASH_AGENT_KEY`, `SHAMCASH_SECRET_KEY` | from the credentials sheet |
| `SHAMCASH_CALLBACK_URL` | `https://SITE/wp-json/lexi/v1/payments/shamcash/electronic/webhook` |
| `SHAMCASH_REDIRECT_URL` | `https://SITE/wp-json/lexi/v1/payments/shamcash/electronic/return` |
| `SHAMCASH_SYP_DIVISOR` | `1`: store prices are in new pounds, and ShamCash's terms quote new pounds. Confirm with the `SYP` check below before enabling. |
| `SHAMCASH_TEST_SITE` | `yes`, only on a test copy. Required with staging keys. |
| `SHAMCASH_PRODUCTION_APPROVED` | `yes`, only after written approval. Required with production keys. |

Staging money is not real. Never define `SHAMCASH_TEST_SITE` on the live store:
customers could receive goods for test payments.

### First check: the API itself

No WordPress needed. From a machine that reaches `dev.shamlogix.tech` (it timed
out from the development machine), with the three values from the credentials
sheet:

```powershell
$env:SHAMCASH_BASE_URL = "https://dev.shamlogix.tech/services"
$env:SHAMCASH_AGENT_KEY = Read-Host "Agent key"
$env:SHAMCASH_SECRET_KEY = Read-Host "Secret key"
php wp/tools/shamcash_check.php 1 USD
```

`createBill OK` and `getBillInfo OK` confirm the address, keys, encryption and
field names. Repeat with `100 SYP`: the payment page must show 100 new pounds. If
it shows another amount, do not enable payments.

## Staging checks

- Cash order from the currently released app build: unchanged behaviour.
- Same checkout sent twice: one order, one stock reduction.
- Real WooCommerce stock reservation (`ReserveStock` is an internal helper).
- Manual ShamCash: order, proof upload from the same device, staff approval.
- Proof image opens from the admin app and not by its direct upload path.
- English on, app in English: product list, product page, search, cart.
- Arabic responses unchanged with the flag on and off.
- Lexi settings page lists why electronic payment is unavailable.
- ShamCash on the test copy: pay a bill and see the order complete through the
  webhook; let one expire (10 minutes); pay with the webhook blocked and see
  reconciliation complete it; refund part of a bill, then the rest.

On the sandbox payment page, the confirmation code `000000` approves a test
payment.

## ShamCash terms to act on

- Send the documents of section 3 and get written approval before production.
- No load tests on production without written approval.
- Keep payment records and API logs at least five years
  (`lexi_payment_*` tables; do not clean them up).
- Tell ShamCash immediately if a key leaks. Do not give keys to third parties.

## Behaviour changes to tell staff

- Manual ShamCash orders now hold stock when created.
- Abandoned ShamCash orders are cancelled, not deleted; orders with a proof
  never expire automatically.
- A phone number alone can no longer replace an existing proof.
- Proofs uploaded earlier stay at their old public URLs.

## Rollback

1. Turn off both flags.
2. Restore the plugin files from the `.backup-<time>` folder the deploy script
   made, and delete the newly added class files.
3. Keep the new tables and order meta; they are additive and unused by the old
   code. Do not restore an old database dump over orders or payments received
   since: reconcile those first.
4. Electronic orders (none exist until a provider client is added) must be
   resolved before removing the engine, because older code does not protect
   them.
