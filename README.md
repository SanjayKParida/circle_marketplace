# Circle Marketplace

A metadata-driven marketplace where product categories define their own seller forms.

Instead of creating a new Flutter screen whenever a category is introduced, administrators configure field definitions that dynamically drive the seller experience.

---

## Problem Statement

Traditional marketplaces hardcode forms for every category.

```
PhoneForm
LaptopForm
SofaForm
```

As new categories are introduced, engineering effort grows linearly.

This project solves that by storing category field definitions in the database.

```
Category
        ↓
Field Definitions
        ↓
Flutter Dynamic Form
        ↓
Seller Listing
```

Adding a new category or field requires **no Flutter code changes**.

---

# Architecture

```
                Flutter
                   │
                   ▼
               Riverpod
                   │
                   ▼
              Repository
                   │
                   ▼
                  Dio
                   │
                   ▼
            Express REST API
                   │
                   ▼
              Service Layer
                   │
                   ▼
                Prisma
                   │
                   ▼
           Supabase PostgreSQL
```

---

# Tech Stack

| Layer | Technology |
|--------|------------|
| Mobile | Flutter |
| State | Riverpod |
| Routing | go_router |
| Networking | Dio |
| Backend | Node.js + Express |
| Language | TypeScript |
| Validation | Zod |
| ORM | Prisma |
| Database | Supabase PostgreSQL |

---

# Repository Structure

```
circle_marketplace/

├── frontend/
│
├── backend/
│
├── docs/
│
└── README.md
```

See:

- frontend/README.md
- backend/README.md

---

# Dynamic Form Architecture

Every category owns a set of **Field Definitions**.

Example:

```
Mobile Phone

Brand

Model

Storage

RAM

Battery Health
```

Each definition describes:

- Label
- Type
- Validation
- Required
- Display Order
- Conditional Visibility

Flutter downloads these definitions and builds the seller form at runtime.

The backend validates submitted values against the same metadata before persisting them.

---

# Design Decisions

### Metadata over Widgets

New seller forms are created through configuration rather than Flutter code. Riverpod loads `FieldDefinition` rows; the dynamic form widget tree is built at runtime — no `PhoneForm` / `LaptopForm` screens.

---

### Storage: jsonb, and the integrity bought back

Category-specific attributes live in PostgreSQL `jsonb` on `Listing.fieldValues`. Common listing fields stay relational:

```
title
price
condition
description
```

| Option | Why not |
|--------|---------|
| Wide table, nullable columns | A migration plus a deploy per field — fails the brief's only hard requirement |
| One table per category | Most expensive; cross-category reads become `UNION`s over N tables of unknown shape |
| EAV | Stronger integrity and better planner statistics, but pays a pivot in every read path and N-row writes, for filtering the brief never asked for |
| jsonb + an EAV projection | The scaling exit path, not the starting point |

**Chosen: jsonb** — no filtering requirement in the brief, dramatically less code in every read path, and one validated object flows Flutter form → Dio → Express → Prisma → product page without a transformation in the middle.

To be honest about the usual objection rather than repeat the folklore: "EAV has no type safety and produces queries from hell" is backwards. Typed value columns plus a composite foreign key make wrong data physically unstorable, and its filters are ordinary btree predicates with real statistics. The accurate statement is that EAV buys integrity and query statistics at the cost of read ergonomics — this project chose jsonb and bought the integrity back with registry-driven validators on both sides of the wire. If faceted counts over tens of millions of listings were a day-one requirement, EAV would have been right.

Three hardenings, without which jsonb is laziness rather than judgement:

1. **Immutable `fieldKey` as the key, mutable `label` for display.** Renaming a field never touches a listing row; the admin UI disables `fieldKey` after creation, and the API refuses a key or type change once listings exist in that category.
2. **One validation definition, two enforcers** — below.
3. **Registry-aware writes.** Unknown keys rejected; keys must be active fields assigned to that category; select / radio / multi-select values must be live options; values coerced to the declared `FieldType`.

---

### One validation definition, two enforcers

Validation is derived from the field registry (`FieldDefinition` rows), never hand-written twice:

- **in Flutter**, so the seller gets inline errors on the sell form before submit;
- **in the Express service layer** (`fieldValueValidator`), because the client is never trusted — Zod shapes the request envelope; the registry validates the attribute payload.

The same rules power both paths: types, that every key is an active field the category actually collects, and that select values are live options of that exact field — the referential integrity a foreign key would have given us under EAV. Required-ness is enforced at publish/submit; local offline drafts in SharedPreferences are allowed to be incomplete.

A Postgres trigger reading the same registry would harden writers that bypass the app entirely (a script, a 2 a.m. `psql` session). That is the natural next hardening; the load-bearing guarantee today is the dual Flutter + API registry check that makes jsonb defensible for this brief.

---

### Fields scoped to categories; context lives on the definition

The brief separates creating listing fields from configuring which fields belong to each category. In this stack each `FieldDefinition` is owned by a `categoryId` and carries both identity (`fieldKey`, `type`, `options`) and context (`required`, `displayOrder`, `dependsOn*`, placeholder, defaults).

Battery Health can be required on Mobile Phone and optional on Laptop — two definition rows, two policies, no shared mutable global that would couple categories. Admin category duplicate copies active fields into the new category when a sibling should start from the same shape.

---

### Conditional visibility, not category inheritance

There is no category tree in the schema. A form resolves as the active fields for one category, ordered by `displayOrder`, with `dependsOnFieldKey` / `dependsOnValue` gating visibility in Flutter and skipping irrelevant keys in the API validator. Two fetches (category + fields, or category-with-fields) build a whole sell form — no N+1 widget construction beyond what Riverpod already batches.

---

### Images

The assignment accepts image URLs.

The implementation can later be upgraded to object storage (Supabase Storage / S3) without changing the listing model.

---

# Features

- Dynamic seller forms
- Dynamic category management
- Dynamic field management
- Conditional fields
- Metadata-driven validation
- Product Detail Page
- Paginated homepage
- Soft delete
- Hard delete for inactive fields
- Railway deployment
- Responsive Flutter UI

---

# Getting Started

Backend

```
cd backend
```

See

```
backend/README.md
```

Frontend

```
cd frontend
```

See

```
frontend/README.md
```

---

# Assignment Highlights

✔ Dynamic category system

✔ Dynamic seller experience

✔ Metadata-driven validation

✔ Scalable architecture

✔ Mobile-first implementation
