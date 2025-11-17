import styles from "./page.module.css";

const featureHighlights = [
  {
    title: "Map-first discovery",
    description:
      "Leaflet + OpenStreetMap centered on Switzerland with rating-colored markers for kebab spots.",
  },
  {
    title: "Structured reviews",
    description:
      "Score meat, bread, sauces, veggies, and value on a 1–10 scale plus visit type and comments.",
  },
  {
    title: "Top 10 kebabs",
    description:
      "Nationwide ranking with a minimum-review threshold so the list stays trustworthy.",
  },
  {
    title: "Cheap to run",
    description:
      "Supabase for auth/db/storage + Vercel serverless routes keeps hosting in free-tier territory.",
  },
];

export default function Home() {
  return (
    <div className={styles.page}>
      <main className={styles.main}>
        <header className={styles.hero}>
          <p className={styles.tag}>Switzerland-only</p>
          <h1>kebi Tracker</h1>
          <p className={styles.lead}>
            Discover the best döner kebabs in Switzerland. Browse shops on a map, see how they score,
            and add structured reviews with photos.
          </p>
          <div className={styles.ctas}>
            <a className={styles.primary} href="#features">See the plan</a>
            <a className={styles.secondary} href="https://supabase.com/" target="_blank" rel="noreferrer">
              Supabase stack
            </a>
          </div>
        </header>

        <section className={styles.section} id="features">
          <h2>Product pillars</h2>
          <div className={styles.grid}>
            {featureHighlights.map((item) => (
              <div className={styles.card} key={item.title}>
                <h3>{item.title}</h3>
                <p>{item.description}</p>
              </div>
            ))}
          </div>
        </section>

        <section className={styles.section}>
          <h2>Data model snapshot</h2>
          <p className={styles.muted}>
            Profiles mirror Supabase Auth. Shops are validated as Swiss-only (ZIP, canton, bounding box). Reviews carry
            structured 1–10 scores, visit type, and optional photos.
          </p>
          <div className={styles.listBox}>
            <ul>
              <li>
                <strong>profiles:</strong> username, avatar, timestamps (linked to Supabase Auth users)
              </li>
              <li>
                <strong>shops:</strong> address, canton, lat/lng, flags (halal/veggie/delivery/open late), aggregates
              </li>
              <li>
                <strong>reviews:</strong> meat, bread, sauces, veggies, portion_value, overall, comment, visit_type
              </li>
              <li>
                <strong>review_photos:</strong> storage key, thumbnail, dimensions, size guard
              </li>
            </ul>
          </div>
        </section>

        <section className={styles.section}>
          <h2>Next steps</h2>
          <ol className={styles.steps}>
            <li>Wire Supabase client and Auth in Next.js App Router.</li>
            <li>Implement `/api/shops` + `/api/top` handlers backed by the Supabase schema.</li>
            <li>Lay out the map view landing page and shop detail scaffold.</li>
          </ol>
        </section>
      </main>
    </div>
  );
}
