# Firestore Schema

## Collections

### `users/{uid}`
```json
{
  "uid": "string",
  "email": "string",
  "displayName": "string",
  "locale": "es",
  "photoURL": "string|null",
  "birthDate": "YYYY-MM-DD",
  "birthTime": "HH:mm",
  "birthPlace": "string",
  "createdAt": "timestamp",
  "status": "active|disabled",
  "role": "user|admin|expert"
}
```

### `entitlements/{uid}`
```json
{
  "subscriptionStatus": "free|premium",
  "previewConsumed": {
    "numerology": true,
    "grabovoi": false,
    "runes": false,
    "complaint": false,
    "yuen": false
  },
  "updatedAt": "timestamp"
}
```

### `categories/{categoryId}` (Global)
```json
{
  "id": "salud|dinero|bienestar|relaciones|trabajo|espiritualidad|proteccion",
  "i18nKey": "category.salud",
  "active": true,
  "order": 1
}
```

### `i18n/{locale}/strings/{key}`
```json
{
  "value": "string"
}
```

## Technique Catalogs

### `techniques/{techniqueId}`
```json
{
  "id": "numerology|grabovoi|runes|complaint|yuen",
  "nameKey": "technique.numerology",
  "active": true,
  "previewEnabled": true,
  "premiumOnly": false
}
```

### `protocolos/{protocolId}`
```json
{
  "nombre": "Protocolo Base: La Esfera...",
  "descripcion": "...",
  "tipo": "grabovoi|runas|yuen",
  "categoria": "general|salud|...",
  "dificultad": "basico|intermedio|avanzado",
  "duracion_minutos": 10,
  "pasos": [
    { "orden": 1, "accion": "...", "descripcion": "..." },
    { "orden": 2, "accion": "...", "descripcion": "..." },
    { "orden": 3, "accion": "...", "descripcion": "..." }
  ],
  "keywords": ["esfera", "limpieza"],
  "source": "grabovoi protocolos.json",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### `grabovoi_sequences/{sequenceId}`
```json
{
  "digits": "1814321",
  "raw": "18 14 321",
  "heading": "Dolor de cabeza",
  "line": "Secuencia para ...",
  "categoryId": "salud",
  "keywords": ["dolor", "cabeza", "salud"],
  "source": "Numeros-que-Curan-Gregori-Grabovoi.pdf",
  "updatedAt": "timestamp"
}
```

### `runes/{runeId}`
```json
{
  "name": "Fehu",
  "symbolUrl": "gs://...",
  "meaningKey": "rune.fehu.meaning",
  "categoryIds": ["dinero", "proteccion"]
}
```

### `yuen_triads/{triadId}`
```json
{
  "categoryId": "salud",
  "nameKey": "yuen.triad.health",
  "steps": ["stringKey1", "stringKey2"]
}
```

### `complaint_templates/{templateId}`
```json
{
  "categoryId": "dinero",
  "promptKey": "complaint.money.prompt",
  "examples": ["stringKey1", "stringKey2"]
}
```

### `numerology_tables/{tableId}`
```json
{
  "type": "letters|destiny|lifePath",
  "data": { "A": 1, "B": 2 }
}
```

## Histories (Per Technique)

### `users/{uid}/numerology_history/{docId}`
```json
{
  "title": "Pilotaje para salud",
  "categoryId": "salud",
  "input": { "fullName": "...", "birthDate": "YYYY-MM-DD" },
  "result": { "destiny": 7, "lifePath": 3, "summary": "..." },
  "createdAt": "timestamp"
}
```

### `users/{uid}/grabovoi_history/{docId}`
```json
{
  "title": "Pilotaje para salud",
  "categoryId": "salud",
  "input": { "intent": "..." },
  "result": { "sequence": "1814321", "instructions": "..." },
  "createdAt": "timestamp"
}
```

### `users/{uid}/runes_history/{docId}`
```json
{
  "title": "Protección",
  "categoryId": "proteccion",
  "input": { "runesSelected": ["Fehu","Algiz"] },
  "result": { "bindruneUrl": "gs://...", "meaning": "..." },
  "createdAt": "timestamp"
}
```

### `users/{uid}/complaint_history/{docId}`
```json
{
  "title": "Abundancia",
  "categoryId": "dinero",
  "input": { "desire": "..." },
  "result": { "complaint": "..." },
  "createdAt": "timestamp"
}
```

### `users/{uid}/yuen_history/{docId}`
```json
{
  "title": "Neutralidad",
  "categoryId": "bienestar",
  "input": { "issue": "...", "triad": {"emotions":"..."} },
  "result": { "steps": ["..."] },
  "createdAt": "timestamp"
}
```
