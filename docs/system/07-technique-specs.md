# Technique Specifications (Calculation Inputs/Outputs)

## Numerology
**Inputs**: `fullName`, `birthDate`
**Data**: `numerology_tables` (letters mapping, destiny, lifePath)
**Output**: `{ destinyNumber, lifePathNumber, summaryKey }`

## Grabovoi
**Inputs**: `category`, `intent`
**Data**: `grabovoi_sequences`
**Output**: `{ sequence, instructionsKey }`

## Runes / Bindrunes
**Inputs**: `category`, `runesSelected[]`
**Data**: `runes` + Storage assets
**Output**: `{ bindruneUrl, meaningKey }`

## Complaint from Fulfilled Desire
**Inputs**: `category`, `desire`, `tone?`
**Data**: `complaint_templates`
**Output**: `{ complaintText }`

## Método Yuen
**Inputs**: `category`, `issue`, `triad?`
**Data**: `yuen_triads`
**Output**: `{ steps[] }`
