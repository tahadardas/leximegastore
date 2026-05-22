# Backend Contract Checklist — Lexi Mega Store

> **Purpose**: Verify all REST API endpoints required by the Flutter app
> are implemented and working before production launch.

## Authentication (`/wp-json/lexi/v1/auth/*`)

### `POST /auth/login`
| Field | Value |
|-------|-------|
| Method | POST |
| Auth | No |
| Payload | `{ "phone": "09xxxxxxxx", "password": "..." }` |
| Success | `{ "success": true, "data": { "token": "jwt...", "user": {...} } }` |
| Error | `{ "success": false, "error": { "code": "invalid_credentials", "message": "..." } }` |

### `POST /auth/register`
| Field | Value |
|-------|-------|
| Method | POST |
| Auth | No |
| Payload | `{ "phone": "09xxxxxxxx", "password": "...", "name": "..." }` |
| Success | `{ "success": true, "data": { "token": "jwt...", "user": {...} } }` |

### `POST /auth/refresh`
| Field | Value |
|-------|-------|
| Method | POST |
| Auth | Yes (Bearer token) |
| Success | `{ "success": true, "data": { "token": "jwt..." } }` |

### `POST /auth/delete-account`
| Field | Value |
|-------|-------|
| Method | POST/DELETE |
| Auth | Yes |
| Payload | `{ "password": "..." }` |
| Success | `{ "success": true, "data": { "message": "Account deleted." } }` |
| **Note** | ⚠️ Must be implemented before user-facing release |

## Products (`/wp-json/lexi/v1/products*`)

### `GET /products`
| Field | Value |
|-------|-------|
| Method | GET |
| Auth | No |
| Params | `?page=1&per_page=20&category=...` |
| Success | Array or `{ data: [...] }` |

### `GET /products/{id}`
| Field | Value |
|-------|-------|
| Method | GET |
| Auth | No |
| Success | Product object |

## Home Sections

### `GET /home/sections`
| Field | Value |
|-------|-------|
| Method | GET |
| Auth | No |
| Success | Array of sections with `type`, `title_ar`, `items[]` |

## Quick Offers

### `GET /quick-offers`
| Field | Value |
|-------|-------|
| Method | GET |
| Auth | No |
| Success | `{ "success": true, "data": { "offers": [...] }, "meta": {...} }` |

### `GET /quick-offers/version`
| Field | Value |
|-------|-------|
| Method | GET |
| Auth | No |
| Success | `{ "success": true, "data": { "version": "...", "server_time": "...", "count": N } }` |
| Lightweight | ✅ Does NOT load full offers |

## Orders

### `POST /checkout/guest`
| Field | Value |
|-------|-------|
| Method | POST |
| Auth | No |
| Payload | Cart items + customer info + address |

### `POST /checkout/create-order`
| Field | Value |
|-------|-------|
| Method | POST |
| Auth | Yes |

### `GET /my-orders?page=1&per_page=20`
### `GET /my-orders/{id}`

## Other Endpoints

| Endpoint | Method | Auth | Notes |
|----------|--------|------|-------|
| `/categories` | GET | No | |
| `/search` | GET | No | `?q=...` |
| `/shipping/cities` | GET | No | |
| `/shipping/rate` | POST | No | |
| `/coupons/validate` | POST | No | |
| `/payments/shamcash/proof` | POST | Yes | Image upload |
| `/payment-settings` | GET | Yes | |
| `/notifications/register-token` | POST | Optional | FCM token |
| `/support/tickets` | GET/POST | Yes | |
| `/support/tickets/{id}` | GET | Yes | |

## Error Response Format

All endpoints must return consistent errors:

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable message (Arabic preferred)"
  }
}
```

## Verification Script

```bash
# Test basic connectivity
curl -s https://leximega.store/wp-json/lexi/v1/quick-offers/version
# Expected: {"success":true,"data":{"version":"...","server_time":"...","count":0}}
```
