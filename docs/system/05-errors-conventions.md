# Error & Response Conventions

## Standard Success Response
```json
{ "ok": true, "data": { } }
```

## Standard Error Response
```json
{ "ok": false, "error": { "code": "string", "message": "string" } }
```

## Error Codes
- `auth/unauthenticated`
- `auth/forbidden`
- `entitlements/premium-required`
- `entitlements/preview-consumed`
- `validation/invalid-argument`
- `not-found`
- `internal`

## HTTP Status
- 200 OK
- 201 Created
- 400 Bad Request
- 401 Unauthorized
- 403 Forbidden
- 404 Not Found
- 500 Internal
