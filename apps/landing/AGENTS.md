# apps/landing — SEO landing page

Read the root `AGENTS.md` first.

Plain HTML/CSS/JS (no framework, no build step). Served at `/` by Firebase Hosting; the app lives at `/app/`.

## Files (`public/`)
- `index.html` – page content, meta description, canonical URL, Open Graph/Twitter tags, JSON-LD (`WebApplication`, `FAQPage`)
- `styles.css` – design tokens on `:root`, dark mode via `prefers-color-scheme` and `data-theme`
- `main.js` – theme toggle (remembered in `localStorage`, wrapped in try/catch) and footer year
- `robots.txt`, `sitemap.xml`, `404.html`, `og-image.png`, `logo-192.png`, `favicon.png`

## Rules
- Keep FAQ text in the HTML and the JSON-LD in sync.
- One `<h1>`; headings in order; every image has `alt` (empty for decorative ones).
- Keyboard: keep the skip link and visible `:focus-visible` styles; buttons ≥ 44 px.
- Lint: `npm run lint --workspace apps/landing` (ESLint + html-validate) must pass.
