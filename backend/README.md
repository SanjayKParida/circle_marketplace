# Circle Marketplace Backend

Node.js + TypeScript + Express API for the Circle Marketplace assignment.

## Setup

1. Copy `.env.example` → `.env` and fill in your Supabase values.
2. Install dependencies and start the dev server:

```bash
npm install
npm run dev
```

Health check: `GET http://localhost:4000/api/health` → `{ "status": "ok" }`

## Scripts

| Script | Description |
|--------|-------------|
| `npm run dev` | Start with hot reload (`ts-node-dev`) |
| `npm run build` | Compile TypeScript to `dist/` |
| `npm start` | Run compiled server |

## Structure

```
backend/
├── prisma/
│   ├── schema.prisma
│   ├── seed.ts
│   └── migrations/
├── src/
│   ├── config/
│   ├── lib/
│   ├── middleware/
│   ├── modules/
│   │   ├── category/
│   │   ├── field-definition/
│   │   ├── listing/
│   │   └── listing-image/
│   ├── utils/
│   ├── app.ts
│   └── server.ts
├── .env.example
├── package.json
└── tsconfig.json
```
