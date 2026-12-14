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
| Real ShamCash provider client and encryption | BLOCKED: official contract not retrieved |
| Performance changes | IMPLEMENTED, not measured |
| Anything on staging | NOT STAGING VERIFIED |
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
powershell -ExecutionPolicy Bypass -File scripts\deploy-lexi-api-plugin.ps1 -Files "lexi-api.php,includes/class-ai-routes.php,includes/class-checkout-idempotency.php,includes/class-localization.php,includes/class-merch.php,includes/class-order-flow.php,includes/class-payment-guard.php,includes/class-payment-reconciliation.php,includes/class-payment-repository.php,includes/class-plugin.php,includes/class-proof-access.php,includes/class-quick-offers.php,includes/class-routes-admin.php,includes/class-routes-checkout.php,includes/class-routes-delivery.php,includes/class-routes-merch.php,includes/class-routes-notifications.php,includes/class-routes-orders.php,includes/class-routes-public.php,includes/class-routes-shamcash.php,includes/class-routes-wishlist.php,includes/class-settings.php,includes/class-shamcash-client.php,includes/class-shamcash-payments.php,includes/class-shipping-cities.php,includes/class-translation-admin.php,includes/class-translation-search.php"
```

The script installs file by file, so deploy in a quiet hour. Then open any Lexi
dashboard page once so the database upgrade runs.

## Feature flags

Both default to off (Lexi settings page).

| Option | Effect when off |
| --- | --- |
| `lexi_bilingual_content_enabled` | Server content stays Arabic for every request |
| `lexi_shamcash_electronic_enabled` | No new electronic payments; webhooks and reconciliation keep running |

## ShamCash configuration (when a provider client exists)

Define in `wp-config.php` or the server environment, never in Git or the
database: `SHAMCASH_ENV` (`staging` or `production`), `SHAMCASH_BASE_URL`,
`SHAMCASH_AGENT_KEY`, `SHAMCASH_SECRET_KEY`, `SHAMCASH_CALLBACK_URL`
(`.../wp-json/lexi/v1/payments/shamcash/electronic/webhook`),
`SHAMCASH_REDIRECT_URL` (`.../payments/shamcash/electronic/return`).

To unblock: obtain https://shamcash.sy/sc-epay-doc.pdf (the server refused the
connection when this was built), implement `Lexi_ShamCash_Provider`
(`class-shamcash-client.php`) from it, confirm the SYP denomination the provider
expects, test the full lifecycle on staging, then request production approval.

## Staging checks

- Cash order from the currently released app build: unchanged behaviour.
- Same checkout sent twice: one order, one stock reduction.
- Real WooCommerce stock reservation (`ReserveStock` is an internal helper).
- Manual ShamCash: order, proof upload from the same device, staff approval.
- Proof image opens from the admin app and not by its direct upload path.
- English on, app in English: product list, product page, search, cart.
- Arabic responses unchanged with the flag on and off.
- Lexi settings page lists why electronic payment is unavailable.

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
