# TerapIA Backend Overview (Firebase Functions)

## Scope
This documentation defines the REST API catalog, Firestore schema, and operational rules for the TerapIA backend. All calculations are performed in Firebase Functions using data tables in Firestore and assets in Cloud Storage. Auth is mandatory (Firebase Auth: email/password or Gmail).

## Phases
1. **Phase 1**: Numerology calculations (core data engine).
2. **Phase 2**: Protocols (Grabovoi, Runes, “Queja desde deseo cumplido”, Método Yuen).
3. **Phase 3**: Agents IA (therapist chat). *(Deferred)*
4. **Phase 4**: Stripe payments and subscriptions. *(Deferred)*

## Access Model
- All endpoints require authenticated users.
- Each technique has **one preview** per user (no Firestore save; stored locally on device).
- Premium users can generate unlimited protocols and save to Firestore (history per technique).
- Categories are **global** (e.g., salud, dinero, bienestar, relaciones, trabajo).

## Base URL
All REST endpoints are under:
```
/api/v1
```

## Core Modules
- Auth & Profile
- Entitlements/Quota
- Techniques & Protocols
- History (per technique)
- Journals (mood & manifestation) *(Phase 2 or 3)*
- Marketplace / Experts *(Deferred)*
