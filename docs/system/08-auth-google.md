# Google Sign-In (Gmail) Flow

## Client
- Use Firebase Auth SDK to sign in with Google.
- Obtain Firebase ID token from current user.

## Backend
- Validate `Authorization: Bearer <idToken>` for all endpoints.
- For `POST /auth/google`, accept `{ idToken }`, verify it, and ensure user profile exists in Firestore.

## Purpose of /auth/google
- Normalizes onboarding and guarantees user profile doc creation.
- Returns profile data to the client.
