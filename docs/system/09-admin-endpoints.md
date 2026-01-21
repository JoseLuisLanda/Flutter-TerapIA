# Admin Endpoints (Catalog Management)

All admin endpoints require `requireRole('admin')`.

## Categories
- **POST** `/admin/categories`
- **PUT** `/admin/categories/:id`
- **DELETE** `/admin/categories/:id`

## Technique Catalogs
- **POST** `/admin/grabovoi`
- **POST** `/admin/runes`
- **POST** `/admin/complaints`
- **POST** `/admin/yuen-triads`
- **POST** `/admin/numerology-tables`

## i18n
- **POST** `/admin/i18n/:locale`
- **PUT** `/admin/i18n/:locale/:key`
