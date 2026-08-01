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
