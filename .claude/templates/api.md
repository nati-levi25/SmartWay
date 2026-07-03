# API Endpoint Specification

**Endpoint:** `[METHOD] /api/v1/[resource]`
**Module:** [NestJS module name]
**Author:** [Name]
**Date:** [YYYY-MM-DD]
**Status:** Draft | Stable | Deprecated

---

## Summary

[One sentence describing what this endpoint does and why it exists.]

---

## Authentication and Authorization

| Requirement     | Value                                            |
|-----------------|--------------------------------------------------|
| Authentication  | Required / Not Required                          |
| Minimum role    | `USER` / `VENUE_STAFF` / `VENUE_ADMIN` / `SUPER_ADMIN` |
| Tenant scoping  | Automatically filtered to `venue_id` from JWT / Cross-tenant (SUPER_ADMIN only) / N/A |

---

## Request

### Path Parameters

| Parameter | Type   | Required | Description                        |
|-----------|--------|----------|------------------------------------|
| `venueId` | UUID   | Yes      | ID of the target venue             |
| `[param]` | [type] | [Yes/No] | [description]                      |

### Query Parameters

| Parameter | Type    | Required | Default | Description                              |
|-----------|---------|----------|---------|------------------------------------------|
| `cursor`  | string  | No       | —       | Pagination cursor (base64 opaque value)  |
| `limit`   | integer | No       | 20      | Results per page; max 100                |
| `[param]` | [type]  | [Yes/No] | [value] | [description]                            |

### Request Body

```json
{
  "fieldName": "value",
  "anotherField": 123,
  "optionalField": "value"
}
```

| Field          | Type    | Required | Validation                                  |
|----------------|---------|----------|---------------------------------------------|
| `fieldName`    | string  | Yes      | Non-empty; max 255 characters               |
| `anotherField` | integer | Yes      | Min 1, max 1000                             |
| `optionalField`| string  | No       | One of: `option_a`, `option_b`, `option_c`  |

---

## Response

### Success — 200 OK

```json
{
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "fieldName": "value",
    "anotherField": 123,
    "createdAt": "2026-07-02T14:30:00Z",
    "updatedAt": "2026-07-02T14:30:00Z"
  },
  "meta": {
    "requestId": "req_abc123",
    "timestamp": "2026-07-02T14:30:00.123Z"
  },
  "error": null
}
```

**For list endpoints — 200 OK:**
```json
{
  "data": [ /* array of resource objects */ ],
  "meta": {
    "cursor": "eyJpZCI6IjU1MGU4NDAwIn0=",
    "hasMore": true,
    "total": 347,
    "requestId": "req_abc123",
    "timestamp": "2026-07-02T14:30:00.123Z"
  },
  "error": null
}
```

**For creation — 201 Created:**
Same shape as 200 but with the created resource in `data`.

**For deletion — 204 No Content:**
Empty body.

### Response Fields

| Field        | Type     | Description                                    |
|--------------|----------|------------------------------------------------|
| `id`         | UUID     | Resource identifier                            |
| `fieldName`  | string   | [description]                                  |
| `createdAt`  | ISO 8601 | UTC timestamp of resource creation             |
| `updatedAt`  | ISO 8601 | UTC timestamp of last modification             |

---

## Error Responses

| HTTP Status | Error Code           | When It Occurs                                      |
|-------------|----------------------|-----------------------------------------------------|
| 400         | `VALIDATION_ERROR`   | Request body fails DTO validation                   |
| 401         | `UNAUTHORIZED`       | Missing or expired access token                     |
| 403         | `FORBIDDEN`          | Token valid but insufficient role or wrong venue    |
| 404         | `[RESOURCE]_NOT_FOUND` | Resource with given ID does not exist or is soft-deleted |
| 409         | `[RESOURCE]_CONFLICT`  | Uniqueness constraint violated (describe the constraint) |
| 422         | `[BUSINESS_ERROR]`   | Input valid but violates business rule              |
| 429         | `RATE_LIMIT_EXCEEDED` | Too many requests from this client                 |
| 500         | `INTERNAL_ERROR`     | Unexpected server error (details not exposed)       |

**Error response shape:**
```json
{
  "data": null,
  "meta": {
    "requestId": "req_abc123",
    "timestamp": "2026-07-02T14:30:00.123Z"
  },
  "error": {
    "code": "VENUE_NOT_FOUND",
    "message": "No venue found with the given ID.",
    "details": null
  }
}
```

**Validation error details:**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Request body contains invalid fields.",
    "details": [
      { "field": "limit", "message": "limit must not be greater than 100" }
    ]
  }
}
```

---

## Rate Limiting

| Limit Type          | Threshold         |
|---------------------|-------------------|
| Per authenticated user | 100 requests/minute |
| Per IP (unauthenticated) | 20 requests/minute |
| [Special limit if applicable] | [value] |

Exceeded limits return 429 with `Retry-After` header in seconds.

---

## Examples

### cURL

```bash
curl -X POST https://api.navismart.app/api/v1/[resource] \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "fieldName": "example value",
    "anotherField": 42
  }'
```

### Dart (Flutter)
```dart
final response = await _dio.post(
  '/api/v1/[resource]',
  data: {
    'fieldName': 'example value',
    'anotherField': 42,
  },
);
```

---

## Notes and Caveats

- [Any non-obvious behavior, side effects, or important implementation notes]
- [e.g., Soft-deleted resources return 404 as if they do not exist]
- [e.g., Calling this endpoint triggers an async background job — the resource may take up to 30 seconds to be fully processed]

---

## Changelog

| Version | Date       | Change                                     |
|---------|------------|--------------------------------------------|
| 1.0     | YYYY-MM-DD | Initial specification                      |
| [1.1]   | [date]     | [Added optional field X; changed error code for Y] |
