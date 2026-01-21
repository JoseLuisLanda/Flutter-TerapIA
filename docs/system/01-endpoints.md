# API Catalog by Screen (REST)

All endpoints require `Authorization: Bearer <FirebaseIdToken>`.

## Auth & Onboarding
**Screen: Registro / Login**
- **POST** `/auth/register`
  - Create user in Firebase Auth + Firestore profile.
  - Body: `{ email, password, displayName }`
- **POST** `/auth/google`
  - Exchange Google ID token for Firebase session or validate ID token.
  - Body: `{ idToken }`
  - Server verifies token via Firebase Admin and ensures user profile exists.

**Screen: Perfil inicial (Datos personales)**
- **PUT** `/profile`
  - Update birth data, name, locale, preferences.

## Entitlements / Quota
**Screen: Estado de suscripción / Preview**
- **GET** `/entitlements`
  - Returns preview status per technique and subscription state.
- **POST** `/entitlements/consume-preview`
  - Consume preview for a technique (once in lifetime).
  - Body: `{ techniqueId }`

## Protocolos (unificado)
**Screen: Protocolos base / generación**
- **GET** `/protocols`
  - Lista protocolos base (colección `protocolos`).
- **GET** `/protocols/:id`
  - Obtiene protocolo base por id.
- **POST** `/protocols/generate`
  - Genera protocolo unificado por técnica.
  - Body mínimo: `{ tecnica }` donde `tecnica` ∈ `grabovoi | runas | yuen`.
  - Opcional: `{ keyword }` (solo grabovoi hoy) para buscar secuencias por palabra clave y reemplazar paso 3 con la lista encontrada.
  - Comportamiento:
    - Admin o premium → protocolo completo. Si envías `keyword` en grabovoi, paso 3 se rellena con lista de secuencias coincidentes (`sequences`).
    - Usuario free → preview: devuelve solo paso 3 del protocolo general, sin modificaciones.
  - Ejemplo (general): `{ "tecnica": "grabovoi" }`
  - Ejemplo (grabovoi con keyword): `{ "tecnica": "grabovoi", "keyword": "dolor" }`

## Techniques (Per Technique Screens)
### Numerología
**Screen: Numerología (calcular y ver resultados)**
- **POST** `/numerology/preview`
  - One-time preview (no Firestore save).
  - Body: `{ fullName, birthDate }`
- **POST** `/numerology/generate`
  - Premium: generates & saves to history.
  - Body: `{ fullName, birthDate, category }`
- **GET** `/numerology/history?from=YYYY-MM-DD&to=YYYY-MM-DD&category=salud` 
- **GET** `/numerology/history/:id`
- **DELETE** `/numerology/history/:id`

### Grabovoi
**Screen: Protocolos Energéticos (Grabovoi)**
- **POST** `/grabovoi/preview`
  - Body: `{ category, intent }`
- **POST** `/grabovoi/generate`
  - Body: `{ category, intent }`
- **GET** `/grabovoi/history?from&to&category`
- **GET** `/grabovoi/history/:id`
- **DELETE** `/grabovoi/history/:id`

### Runas
**Screen: Guía de Runas / Bindrunes**
- **GET** `/runes/catalog`
- **POST** `/runes/preview`
  - Body: `{ category, runesSelected[] }`
- **POST** `/runes/generate`
  - Body: `{ category, runesSelected[] }`
- **GET** `/runes/history?from&to&category`
- **GET** `/runes/history/:id`
- **DELETE** `/runes/history/:id`

### Queja desde el Deseo Cumplido
**Screen: Queja guiada**
- **POST** `/complaint/preview`
  - Body: `{ category, desire, tone? }`
- **POST** `/complaint/generate`
  - Body: `{ category, desire, tone? }`
- **GET** `/complaint/history?from&to&category`
- **GET** `/complaint/history/:id`
- **DELETE** `/complaint/history/:id`

### Método Yuen
**Screen: Método Yuen**
- **POST** `/yuen/preview`
  - Body: `{ category, issue, triad?: { emotions, thoughts, feelings } }`
- **POST** `/yuen/generate`
  - Body: `{ category, issue, triad?: { emotions, thoughts, feelings } }`
- **GET** `/yuen/history?from&to&category`
- **GET** `/yuen/history/:id`
- **DELETE** `/yuen/history/:id`

## Journals (Phase 2/3)
**Screen: Diario de Estado de Ánimo**
- **POST** `/mood/journal`
- **GET** `/mood/journal?from&to`

**Screen: Diario de Manifestación**
- **POST** `/manifest/journal`
- **GET** `/manifest/journal?from&to`

## Astrology (Deferred but listed)
**Screen: Carta Natal / Tránsitos**
- **POST** `/astro/natal` (premium)
- **GET** `/astro/natal/:id`
- **POST** `/astro/transits` (premium)

## Experts / Marketplace (Deferred)
- **GET** `/experts`
- **POST** `/experts/book`

## Notes
- Every `preview` endpoint checks `entitlements.previewConsumed[techniqueId]`.
- Every `generate` endpoint requires `entitlements.subscriptionStatus == "premium"`.
