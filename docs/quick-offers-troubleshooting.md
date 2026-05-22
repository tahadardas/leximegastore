# Quick Offers — Troubleshooting & Diagnostics

## Endpoint Map

| Operation | Flutter Endpoint | Method | PHP Callback | Auth Required |
|-----------|-----------------|--------|-------------|--------------|
| Fetch active offers | `GET /wp-json/lexi/v1/quick-offers` | GET | `get_active` | Public |
| Fetch admin offers | `GET /wp-json/lexi/v1/quick-offers/admin` | GET | `get_admin` | Admin |
| **Create offer** | `POST /wp-json/lexi/v1/quick-offers` | POST | `create` | Admin |
| Update offer | `PUT /wp-json/lexi/v1/quick-offers/{id}` | PUT | `update` | Admin |
| Delete offer | `DELETE /wp-json/lexi/v1/quick-offers/{id}` | DELETE | `delete` | Admin |
| Activate offer | `POST /wp-json/lexi/v1/quick-offers/{id}/activate` | POST | `activate` | Admin |
| Cancel offer | `POST /wp-json/lexi/v1/quick-offers/{id}/cancel` | POST | `cancel` | Admin |
| Version check | `GET /wp-json/lexi/v1/quick-offers/version` | GET | `version` | Public |

## Create Offer — cURL Test

```bash
# 1. Get JWT token first
TOKEN=$(curl -s -X POST https://leximega.store/wp-json/jwt-auth/v1/token \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"your_password"}' | jq -r '.token')

# 2. Create a quick offer
curl -v -X POST https://leximega.store/wp-json/lexi/v1/quick-offers \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "product_id": 123,
    "regular_price": 100.00,
    "sale_price": 75.00,
    "discount_type": "fixed",
    "discount_value": 25.00,
    "starts_at": 1747891200,
    "ends_at": 1747977600,
    "priority": 1,
    "stock_scope": "all",
    "source": "admin_app"
  }'
```

## Expected Responses

### Success (201)
```json
{
  "success": true,
  "data": {
    "offer": {
      "id": 1,
      "product_id": 123,
      "product_name": "Product Name",
      "product_sku": "SKU123",
      "image_url": "https://...",
      "regular_price": 100.0,
      "sale_price": 75.0,
      "discount_type": "fixed",
      "discount_value": 25.0,
      "starts_at": "2025-05-22 10:00:00",
      "ends_at": "2025-05-23 10:00:00",
      "is_active": true,
      "status": "active",
      "priority": 1,
      "stock_scope": "all",
      "max_quantity_per_user": null,
      "created_by": 1,
      "created_at": "2025-05-22 09:00:00",
      "updated_at": "2025-05-22 09:00:00",
      "source": "admin_app"
    },
    "offer_id": 1,
    "message": "Quick offer created successfully."
  }
}
```

### Error — Validation (400/422)
```json
{
  "success": false,
  "error": {
    "code": "invalid_price",
    "message": "Sale price must be lower than regular price."
  }
}
```

### Error — Permission (401)
```json
{
  "code": "rest_forbidden",
  "message": "بيانات الدخول غير صحيحة.",
  "data": { "status": 401 }
}
```

### Error — Server (500)
```json
{
  "success": false,
  "error": {
    "code": "server_error",
    "message": "تعذر إنشاء العرض السريع. يرجى مراجعة سجلات الخادم."
  }
}
```

## Enabling PHP Debug Logs

Add to `wp-config.php`:

```php
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);
```

Logs are written to: `/wp-content/debug.log`

Quick Offers-specific logs are prefixed with `[Lexi QuickOffers]`.

## Common Causes of 500 Error

| Cause | Symptom | Fix |
|-------|---------|-----|
| **Missing try/catch in route** (fixed) | PHP fatal error → raw 500 | Route methods now have try/catch; check `debug.log` |
| **Missing database table** | `$wpdb->insert` returns false | Deactivate & reactivate the plugin to trigger `create_table()` |
| **Null `max_quantity_per_user`** (fixed) | Edge case in strict MySQL | Flutter now omits the key when null |
| **Product ID not in WooCommerce** | `wc_get_product()` returns false | Verify product exists in WooCommerce |
| **Permission callback failure** | Token missing or expired | Check `is_user_logged_in()` in `class-security.php` |
| **FCM notification hook failure** | `send_fcm_notification` throws | Check `LEXI_FCM_SERVER_KEY` is defined |
| **Date format mismatch** | Flutter sends epoch, PHP expects string | PHP now handles both via `is_numeric()` check |
| **`sale_price >= regular_price`** | Business rule violation | Flutter validates client-side before sending |
| **Undefined variable `$now_expired`** (fixed) | `expire_offers()` references undefined var | Fixed to `$expired` |
| **PHP memory limit** | Fatal error on large datasets | Increase `memory_limit` in `wp-config.php` |

## Flutter-Side Diagnostics

The app now validates all inputs before sending:

- `productId` must be > 0
- `productName` must not be empty
- `regularPrice` must be > 0
- `salePrice` must be > 0
- `salePrice` must be < `regularPrice`
- `discountType` must be `fixed` or `percentage`
- `startsAt` must be before `endsAt`
- `stockScope` must be `all` or `in_stock_only`

If validation fails, the user sees an Arabic SnackBar message and no request is sent.

## Error Messages Reference

| Condition | User Message |
|-----------|-------------|
| Product not found | المنتج المحدد غير موجود في المتجر. |
| Invalid price | السعر المدخل غير صالح. تأكد من أن سعر العرض أقل من السعر الأصلي. |
| Invalid dates | التواريخ المدخلة غير صالحة. |
| Permission denied | ليست لديك صلاحية لإضافة عرض سريع. يرجى تسجيل الدخول كمدير. |
| 404 endpoint | مسار العروض السريعة غير متاح على الخادم. |
| 409 conflict | يوجد عرض متعارض أو مكرر لهذا المنتج. |
| 500+ server | حدث خطأ في الخادم أثناء حفظ العرض. يرجى مراجعة سجلات الخادم. |
| Network/timeout | تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً. |
| Fallback | تعذر حفظ العرض السريع. حاول مرة أخرى. |
