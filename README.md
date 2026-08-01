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

New seller forms are created through configuration rather than Flutter code.

---

### Common vs Dynamic Data

Common listing fields remain relational columns.

```
title
price
condition
description
```

Category-specific values are stored in

```
fieldValues
```

allowing new categories without schema changes.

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
