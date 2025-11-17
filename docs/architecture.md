# kebi Tracker architecture

## Data model (Supabase Postgres)
- **profiles**: mirrors Supabase Auth users with `username`, `avatar_url`, timestamps.
- **cantons**: static seed of Swiss cantons to constrain shop addresses.
- **shops**: Switzerland-only kebab shops with address fields, lat/lng bounding box checks, feature flags (halal, veggie, delivery, open late), cached aggregates (`avg_overall`, `review_count`), and creator reference.
- **reviews**: structured 1–10 scores for meat, bread, sauces, veggies, portion_value, overall + comment + visit_type. Unique `(shop_id, user_id)` to avoid spam and simplify aggregates.
- **review_photos**: uploaded images linked to reviews and users with size/type metadata to drive Supabase Storage rules.
- **shop_tags / shop_tag_links**: optional filters for future categories.

See `supabase/schema.sql` for SQL constraints, triggers, and RLS policies that enforce Switzerland-only data and keep aggregates fresh.

## API surface (Next.js App Router handlers)
- `GET /api/shops` – search/filter shops for the Switzerland map view (query: q, city, zip, canton, rating, flags).
- `GET /api/shops/[id]` – shop detail with aggregates and recent reviews.
- `GET /api/shops/[id]/reviews` – paginated reviews + photos.
- `GET /api/top` – Top 10 nationwide (or per canton via query).
- `POST /api/shops` – authenticated create shop, validates Swiss bounds.
- `POST /api/shops/[id]/reviews` – authenticated review with structured scores + up to 5 photos.
- `PATCH /api/reviews/[id]` / `DELETE /api/reviews/[id]` – allow edits/deletes by owner (short window configurable in handler).
- `POST /api/reviews/[id]/photos` – presigned upload URL and metadata save for Storage.

All write routes call Supabase using the logged-in user; RLS policies in `schema.sql` enforce ownership so serverless handlers stay thin and cheap.

## Frontend layout
- `/` Switzerland-first landing with hero, quick intro to map search, Top 10 CTA, and how reviews work.
- `/shops/[id]` detail view with embedded Leaflet map, rating breakdown, gallery, review form.
- `/top` national Top 10 list (later canton filters and "near me").
- Shared components: MapView (Leaflet+OSM), ShopCard, RatingBreakdown, ReviewList, PhotoGrid, FiltersPanel, ReviewForm.

## Cost decisions
- Hosted on Vercel (serverless API routes) + Supabase free tier (Postgres/Auth/Storage) to avoid managing servers.
- Leaflet with OpenStreetMap tiles avoids paid map SDKs.
- Strict file size limit and thumbnail usage to keep storage/egress within free allowances.
- Aggregates updated via SQL trigger function instead of background workers.
