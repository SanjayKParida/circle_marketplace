# Architecture notes

## Data path

```
Flutter (Dio)
    ↓
Node + Express
    ↓
Prisma
    ↓
Supabase PostgreSQL
```

## Supabase usage

**Used:** managed PostgreSQL (+ Studio for inspection). Prisma talks to Postgres only — no Docker, no local DB provisioning.

**Not used:** Auth, Storage, Realtime, Edge Functions — they are out of scope for an assignment focused on architecture, dynamic forms, and database design.

**Interview note:** Supabase was chosen for managed Postgres so effort stays on the domain model and metadata-driven forms. Prisma keeps the app portable to any PostgreSQL provider with a connection-string change.

## Vendor independence

Prisma is the only database access layer. Swapping Supabase for another Postgres host is a connection-string change, not an application rewrite.

## Domain modules

Admin is a UI role, not a backend domain. Categories, field-definitions, listings, and listing-images are the domains; an Admin UI calls those same endpoints.

```
Controller → Service → Prisma
```

Controllers never call Prisma directly.
