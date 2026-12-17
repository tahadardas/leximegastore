# Stability & localization hotfix: report, deployment and rollback

Branch `fix/stability-localization-hardening` (local, not pushed, not deployed).

## What changed
| Area | Change |
|---|---|
| CI | Flutter formatting baseline fixed; new `php-checks` job (lint + `wp/tests/*_test.php`). |
| Locale | Immutable `ContentRequestContext` (language + generation); cache `catalog:v3:<ar\|en>:...` with stored locale and schema; legacy content keys quarantined once; `lang` sent per request on localized routes only; stale responses dropped. |
| Riverpod | Categories, products, paginated, search controllers react to the language; home, banners, strip, brands drop stale results. |
| Cart / wishlist | Only display name and variation label refresh; ids, qty, price, coupon, order never change; nothing is cleared. |
| WordPress | `_ar` / `_en` cache namespaces, per-language shipping rate/city name, `content_locale` + `translation_status` in listings, `Vary: Accept-Language`, stable pagination, batched brand fallback (100/batch, 5 min matched-id cache). |
| Payments | Leased `settle()`/`refund()` (idempotent steps, unique ledger keys), reconciliation cursor with lease, exceptions table, fixed-point money. Flutter: history (`hasBeenReceived`) vs current state (`isPaid`), refund states, pending tokens in secure storage with verified migration. |
| UI | WhatsApp FAB reads `support.whatsapp` from `/app/config`, validated, with the approved number as fallback. |

## Verified (run locally)
`dart format` clean; `flutter analyze` no issues; `flutter test` 249 passed; PHP lint clean and 11 PHP test files pass (payment_concurrency 51 checks).

## NOT verified / limits
- GitHub CI has not run (nothing pushed).
- Payment concurrency is simulated in one process on SQLite, not two MySQL processes.
- No staging deployment, no `lang=ar` vs `lang=en` API comparison, no performance measurements.
- Dark mode still uses the `LexiColors` global; moving to `ThemeData`/`ThemeMode` would touch the whole app and was not done. Only independence from language is tested.
- Lightweight list projections and stale-while-revalidate publishing to the visible screen are not done.
- ShamCash repeated idempotency-key behaviour must be confirmed against the provider before production.
- No device test or Android release build for this branch.

## Deployment (staging first, never automatic)
1. Back up `wp-content/plugins/lexi-api` on the server.
2. Upload `wp/lexi-api-deploy/lexi-api` to staging; payment tables upgrade additively to version 3 on first load (new columns/tables only, nothing dropped).
3. Compare `GET /lexi/v1/products?lang=ar` and `?lang=en` (names, `content_locale`, pagination `page` N vs N+1 with no repeats).
4. Run the staging payment lifecycle (pay, duplicate callback, refund, partial refund) before any production ShamCash use.
5. Production only after explicit approval.

## Rollback
- Plugin: restore the backed-up folder. Old unsuffixed Arabic transients expire by TTL; new `_ar` ones are ignored by old code. The added tables/columns are unused by old code and safe to leave.
- App: the previous release; the one-time cache quarantine only removes content cache, never cart, auth, theme, language or pending payments (pending tokens are copied to secure storage first, old copy removed only after read-back match).
