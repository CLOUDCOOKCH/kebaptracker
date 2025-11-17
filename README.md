# kebi Tracker

kebi Tracker is a Switzerland-only döner kebab discovery and rating portal. It is built with Next.js (App Router) and uses Supabase for the database, authentication, and storage so it can run comfortably on free tiers.

## Getting started

```bash
npm install
npm run dev
```

The development server runs at http://localhost:3000.

## Stack
- Next.js with TypeScript (App Router)
- Supabase (Postgres, Auth, Storage)
- Leaflet + OpenStreetMap for maps

## Project goals
- Keep everything Switzerland-only (addresses, maps, rankings)
- Stay hobby-friendly and low-cost via serverless routes and free-tier services
- Provide structured kebab reviews with photo uploads and a Top 10 list

## Supabase schema
See `supabase/schema.sql` for the Postgres schema, constraints, and helper functions that enforce Switzerland-only data and keep shop aggregates fresh.
