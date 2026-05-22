# Account Deletion — Lexi Mega Store

## Current Status

⚠️ **The backend route `POST /wp-json/lexi/v1/auth/delete-account` is documented
but may not be implemented in the WordPress plugin.**

## What the App Does

The app has a "Delete Account" option in the profile/settings page. It calls:

```dart
Endpoints.customerDeleteAccount()  // → '/wp-json/lexi/v1/auth/delete-account'
```

## What Must Happen

Before enabling account deletion for real users:

1. **Backend implementation**: The WordPress plugin must implement the route
   to delete the user's WordPress account, WooCommerce customer data, and
   associated metadata.

2. **Data handling**:
   - Delete or anonymize personal data (GDPR compliance)
   - Delete stored tokens and device registrations
   - Keep order history for legal/accounting purposes (anonymized)

3. **Confirmation flow**: The app should show:
   - Warning that this action is irreversible
   - Confirmation dialog
   - Password re-entry for security

## Testing

```bash
# Test if the endpoint exists (will return 404 if not implemented)
curl -X POST https://leximega.store/wp-json/lexi/v1/auth/delete-account \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"password": "test"}'
```

## Recommended Error Handling

If the backend returns `404` or `405`, the app should display:

> "حذف الحساب غير متوفر حاليًا. يرجى التواصل مع الدعم الفني."
> ("Account deletion is not available yet. Please contact support.")
