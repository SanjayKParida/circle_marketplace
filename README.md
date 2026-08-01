# Circle Marketplace

A secondhand marketplace (Flutter mobile + Node API) where categories define their own listing fields at runtime. Sellers fill a dynamic form driven by field definitions — no hard-coded per-category screens.

## Tech stack

| Layer | Choice |
|-------|--------|
| Client | Flutter (mobile), Riverpod, go_router, Dio |
| API | Node.js, TypeScript, Express |
| Validation | Zod (API) + client-side checks on the form |
| ORM | Prisma |
| Database | Supabase-managed PostgreSQL |

Supabase is used as managed Postgres only (no Auth, Storage, or Realtime). Prisma keeps the backend portable to any PostgreSQL host.

## Folder structure

```
circle_marketplace/
├── frontend/                 # Flutter mobile client
│   └── lib/
│       ├── app/              # Router, theme, MaterialApp
│       ├── core/             # Env, Dio, ApiException
│       ├── features/         # home, sell, listing_detail, admin
│       └── shared/           # models, repositories, dynamic_form, widgets
├── backend/
│   ├── prisma/
│   └── src/modules/          # category, field-definition, listing, listing-image
├── docs/
└── README.md
```

Backend modules follow **Controller → Service → Prisma**. Flutter follows **Screen → Riverpod → Repository → Dio**.

## How the dynamic category / field system works

Categories are not hard-coded forms. Each category owns `FieldDefinition` rows that describe seller inputs — type (`TEXT`, `NUMBER`, `SELECT`, …), required flag, options, validation, display order, and optional dependency rules (`dependsOnFieldKey` / `dependsOnValue`). Admin (or seed data) can add or soft-delete fields without shipping a new sell screen.

The Flutter sell flow loads those definitions and renders them through one shared dynamic form. On submit, the API re-validates `fieldValues` against the same metadata. Detail views use enriched field values (label + type + value) so PDP copy also stays metadata-driven.

## Design decisions (short)

- **Metadata over code:** new categories/fields are data, not Flutter widgets.
- **Common vs category-specific:** title, price, condition, description are shared; everything else lives in `fieldValues` JSON.
- **Image URLs:** assignment accepts a URL instead of full upload; Supabase Storage can replace this later.
- **Mobile demo:** submission demo is a Loom of the iOS/Android app (not a hosted web build).

## Backend setup

From `backend/`, copy `.env.example` → `.env` and fill Supabase URLs (pooler → `DATABASE_URL`, direct → `DIRECT_URL`).

```bash
npm install
npm run db:migrate          # prisma migrate dev
npm run db:seed
npm run dev                 # hot reload
```

Production-style local check:

```bash
npm run build
npm start                   # node dist/server.js — uses PORT from env (default 3000)
```

Health check: `GET http://localhost:<PORT>/api/health` → `{ "status": "ok" }`.

Useful scripts: `db:generate`, `db:migrate`, `db:deploy` (Railway), `db:seed`, `studio`.

Sample data (seed): Mobile Phone, Laptop, Sofa + field definitions (including conditional warranty expiry) + five published listings with images.

### Railway deploy (API)

| Setting | Value |
|---------|--------|
| Root Directory | `backend` |
| Build Command | `npm ci && npm run build` |
| Start Command | `npm start` |
| Health Check | `/api/health` |

Variables: `DATABASE_URL`, `DIRECT_URL`, `NODE_ENV=production`, `CORS_ORIGIN=*` — **do not** set `PORT` (Railway injects it). On deploy, migrations: add a release step `npm run db:deploy` or run it once from CI/shell against the same DB.

## Flutter setup

Requires Flutter SDK, a running backend, and an iOS Simulator / Android emulator / physical device.

```bash
cd frontend
flutter pub get
```

### API base URL

Defaults:

| Target | Default `API_BASE_URL` |
|--------|------------------------|
| Android emulator | `http://10.0.2.2:4000` |
| iOS simulator | `http://localhost:4000` |
| Physical device | your machine’s LAN IP, e.g. `http://192.168.1.10:4000` |

Run:

```bash
# iOS simulator (default localhost)
flutter run

# Android emulator (default 10.0.2.2)
flutter run

# Physical device — replace with your LAN IP
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000
```

### Screens

| Route | Screen |
|-------|--------|
| `/` | Home — paginated listing cards |
| `/sell` | Pick category |
| `/sell/:categoryId` | Dynamic listing form |
| `/listings/:id` | Product detail |
| `/admin` | Manage categories |
| `/admin/categories/:id/fields` | Manage field definitions |

## Demo (Loom script)

Record ~2–3 minutes covering:

1. **Home** — scroll seed listings; open a card → PDP (common + category fields + images).
2. **Sell** — Sell → Mobile Phone → fill common fields + brand/model/storage/RAM; set Under Warranty = Yes and show Warranty Expiry; publish → land on PDP.
3. **Admin** — open Admin → Mobile Phone fields → add a new text field (e.g. `color`); return to Sell → Mobile Phone and show the new field without a code change.
4. Optional: deactivate a field and confirm it disappears from the sell form.

Paste the Loom URL at the top of your submission / here when ready:

> **Demo link:** _(add Loom URL)_

## API endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/health` | Liveness check |
| GET | `/api/categories` | List active categories |
| POST | `/api/categories` | Create a category |
| GET | `/api/categories/:id` | Get a category with its active fields |
| PATCH | `/api/categories/:id` | Update a category name/description |
| DELETE | `/api/categories/:id` | Soft-delete a category (`isActive: false`) |
| GET | `/api/categories/:categoryId/fields` | List active field definitions for a category |
| POST | `/api/categories/:categoryId/fields` | Create a field definition on a category |
| PATCH | `/api/fields/:id` | Update a field definition |
| DELETE | `/api/fields/:id` | Soft-delete a field definition |
| GET | `/api/listings` | Paginated listings (`page`, `pageSize`, optional `categoryId` / `status`) |
| POST | `/api/listings` | Create a listing (validates `fieldValues` against the category) |
| GET | `/api/listings/:id` | Get one listing with images and enriched field values |
| PATCH | `/api/listings/:id` | Update a listing |
| DELETE | `/api/listings/:id` | Delete a listing and its images |
| POST | `/api/listings/:listingId/images` | Attach an image by URL (`url`, optional `displayOrder`) |
| DELETE | `/api/listing-images/:id` | Remove a single listing image |

Listings pagination defaults: `page=1`, `pageSize=12`, `pageSize` capped at `50`. Response shape: `{ data: [...], meta: { page, pageSize, total, totalPages } }`.
