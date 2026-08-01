# Backend

Node.js + Express + TypeScript + Prisma

---

# Architecture

```
Route

↓

Controller

↓

Service

↓

Prisma

↓

PostgreSQL
```

Routes contain no business logic.

Services contain validation and business rules.

Prisma is responsible for persistence.

---

# Modules

```
category

field-definition

listing

listing-image
```

Each module contains

```
controller

routes

schema

service
```

---

# Database Schema

Source of truth: `prisma/schema.prisma` (PostgreSQL via Prisma).

```
Category
  1 ─── * FieldDefinition
  1 ─── * Listing
              1 ─── * ListingImage
```

## Enum

`FieldType`

```
TEXT
TEXTAREA
NUMBER
DATE
SELECT
RADIO
MULTI_SELECT
BOOLEAN
```

## Category

| Column | Type | Notes |
| --- | --- | --- |
| id | UUID | PK |
| name | String | unique |
| slug | String | unique, indexed |
| description | String? | |
| isActive | Boolean | default true (soft delete) |
| createdAt / updatedAt | DateTime | |

## FieldDefinition

Metadata that drives sell forms per category.

| Column | Type | Notes |
| --- | --- | --- |
| id | UUID | PK |
| categoryId | UUID | FK → Category (Restrict) |
| fieldKey | String | unique with categoryId |
| label | String | |
| type | FieldType | |
| required | Boolean | default false |
| placeholder | String? | |
| defaultValue | String? | |
| options | Json? | SELECT / RADIO / MULTI_SELECT |
| validation | Json? | min / max / pattern, etc. |
| dependsOnFieldKey | String? | conditional visibility |
| dependsOnValue | String? | |
| displayOrder | Int | default 0 |
| isActive | Boolean | default true |
| createdAt / updatedAt | DateTime | |

## Listing

| Column | Type | Notes |
| --- | --- | --- |
| id | UUID | PK |
| categoryId | UUID | FK → Category (Restrict), indexed |
| sellerName | String? | |
| title | String | |
| description | String? | |
| price | Decimal(10,2) | |
| condition | String | |
| fieldValues | Json | keys match `FieldDefinition.fieldKey` |
| createdAt / updatedAt | DateTime | |

## ListingImage

| Column | Type | Notes |
| --- | --- | --- |
| id | UUID | PK |
| listingId | UUID | FK → Listing (Cascade), indexed |
| url | String | |
| displayOrder | Int | default 0 |
| createdAt | DateTime | |

---

# Environment

Copy

```
.env.example
```

to

```
.env
```

Required variables

```
DATABASE_URL

DIRECT_URL

NODE_ENV

CORS_ORIGIN
```

PORT defaults to 3000.

---

# Installation

```
npm install
```

---

# Generate Prisma Client

```
npm run db:generate
```

---

# Run Migrations

```
npm run db:migrate
```

---

# Seed Database

```
npm run db:seed
```

---

# Start Development

```
npm run dev
```

---

# Production Build

```
npm run build

npm start
```

---

# Railway

Root Directory

```
backend
```

Build Command

```
npm ci && npm run build
```

Start Command

```
npm start
```

Health Check

```
/api/health
```

Environment

```
DATABASE_URL

DIRECT_URL

NODE_ENV=production

CORS_ORIGIN=*
```

---

# API

Categories

```
GET

POST

PATCH

DELETE
```

Fields

```
GET

POST

PATCH

DELETE
```

Listings

```
GET

POST

PATCH

DELETE
```

Images

```
POST

DELETE
```

---

# Health

```
GET /api/health
```

returns

```json
{
    "status":"ok"
}
```
