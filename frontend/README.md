# Frontend

Flutter implementation of the Circle Marketplace assignment.

---

# Architecture

```
Screen

↓

Riverpod Provider

↓

Repository

↓

Dio

↓

REST API
```

Business logic lives inside repositories.

Screens remain focused on presentation.

---

# Folder Structure

```
app

core

features

shared
```

---

# Features

Home

Sell

Dynamic Seller Form

Product Detail

Admin Categories

Admin Fields

---

# Dynamic Forms

Seller forms are not hardcoded.

The UI is generated from

```
FieldDefinition
```

received from the backend.

Supported field types

- Text
- Text Area
- Number
- Select
- Date
- Boolean

Conditional fields are also supported.

---

# Running

```
flutter pub get

flutter run
```

---

# API Base URL

Override with

```
flutter run \
--dart-define=API_BASE_URL=http://localhost:3000
```

If omitted, the application uses the default configured endpoint.

---

# Screens

```
/

Home

/sell

Category Selection

/sell/:categoryId

Dynamic Seller Form

/listings/:id

Product Detail

/admin

Categories

/admin/categories/:id/fields

Field Management
```

---

# State Management

Riverpod

---

# Navigation

go_router

---

# Networking

Dio

---

# Design Principle

Every seller form shown in the application is generated from metadata.

Adding a field or an entire category requires no Flutter UI changes.
