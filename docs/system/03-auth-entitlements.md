# Auth, Entitlements, and Preview Rules

## Auth
- Firebase Auth required for all endpoints.
- Supported sign-in:
  - Email/Password (client-side with Firebase SDK).
  - Google Sign-In (Gmail) via Firebase SDK.
- Backend only verifies Firebase ID token (Admin SDK).

## Entitlements
- `subscriptionStatus`: `free | premium`
- `previewConsumed`: map `{ techniqueId: true|false }`

## Preview Rule
- Each technique offers **one preview per user**.
- Preview results are **not saved** to Firestore.
- The client stores preview results locally.

## Premium Rule
- Premium users can generate unlimited protocols and save in Firestore history.
- Each technique has its own history collection.

## Endpoints
- `GET /entitlements` -> returns `subscriptionStatus` and `previewConsumed`.
- `POST /entitlements/consume-preview` -> consumes preview for a technique.

## Error Responses
- `403` when unauthenticated or unauthorized.
- `402` (or `403`) for premium-required endpoints.
