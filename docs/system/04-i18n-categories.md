# i18n and Categories

## Locale Handling
- Every request can include `locale` header or query param (default `es`).
- API returns localized strings when `i18nKey` references are present.

## i18n Collection
`i18n/{locale}/strings/{key}`
- Keys should be stable and referenced in catalog documents.
- Example: `technique.numerology`, `category.salud`.

## Global Categories
`categories/{categoryId}`
- Global list used across all techniques.
- Example IDs: `salud`, `dinero`, `bienestar`, `relaciones`, `trabajo`, `espiritualidad`, `proteccion`.

## Response Strategy
- For catalog endpoints, return both `key` and resolved `value` if available.
- If value not found, fallback to key.
