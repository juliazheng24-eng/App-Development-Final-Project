# Cookly 🌿

A calm, matcha-themed cooking app for saving and organizing your favorite recipes.
App Development final project by Julia Zheng.

- **Website:** https://cookly-app-9564.web.app
- **App:** https://cookly-app-9564.web.app/app/

[![CI/CD](https://github.com/juliazheng24-eng/App-Development-Final-Project/actions/workflows/ci-cd.yml/badge.svg)](https://github.com/juliazheng24-eng/App-Development-Final-Project/actions/workflows/ci-cd.yml)

## Monorepo

| Path | What |
|---|---|
| [`apps/cookly`](apps/cookly) | Flutter app (web, iOS, Android) — Firebase Auth + Cloud Firestore |
| [`apps/landing`](apps/landing) | SEO landing page — HTML, CSS, JS |
| [`packages/firestore-rules`](packages/firestore-rules) | Firestore security rules + emulator tests |
| [`scripts/build-site.sh`](scripts/build-site.sh) | Builds `dist/`: landing page at `/`, app at `/app/` |
| [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml) | GitHub Actions: verify → build → publish |
| [`AGENTS.md`](AGENTS.md), [`.claude/skills`](.claude/skills) | Agent harness: rules, map, commands, skills |
| [`docs`](docs) | Manual test plan, security notes |

## Requirements checklist

| Requirement | Where |
|---|---|
| **Front end** – client web app | `apps/cookly` (Flutter web), served at `/app/` |
| **Back end** – server, database | Firebase Authentication + Cloud Firestore (`cookly-app-9564`) |
| **Auth** – email / password | Sign up, sign in, password reset (`lib/services/auth_service.dart`) |
| **Data sync** – real time | Firestore snapshot streams (`lib/services/recipe_repository.dart`) |
| **Brand** – name, logo | Cookly; fork/spoon/knife logo (`apps/cookly/scripts/generate_icons.py`) |
| **Responsive** – screen size | Adapts to every width: bottom bar + 1 column on phones; side rail + multi-column grid and two-column pages on tablets, laptops and TVs; responsive landing page |
| **Tests** – manual, automated, unit | `docs/MANUAL_TESTS.md`; 53 Flutter unit/widget tests; 17 security-rule tests |
| **Accessibility** – keyboard | Keyboard "Next" flow, labelled fields, 48 px targets, skip link + focus rings on the landing page |
| **CI/CD** – verify/lint, publish, GitHub Actions | `.github/workflows/ci-cd.yml` (format, analyze, ESLint, html-validate, tests → build → deploy) |
| **Functionality** – 6+ features | 8 features (below) |
| **Landing page** – SEO, HTML/JS | `apps/landing` (meta, Open Graph, JSON-LD, sitemap, robots) |
| **Monorepo** – GitHub | This repository |
| **Harness** – AGENTS.md, skills | `AGENTS.md` (root + per package), `CLAUDE.md`, `.claude/skills/{verify,publish,firestore-rules}` |
| **Security** – data access | Owner-only Firestore rules + tests, keyless deploys (`docs/SECURITY.md`) |
| **Themes** – light / dark | App: Light / Dark / System, synced to the account; landing page toggle |

## Features
1. **Save recipes** — title → ingredients → cooking instructions → up to 4 photos, plus optional category, difficulty, rating and servings. Only the title is required.
2. **Categories** — breakfast, lunch, dinner, dessert, snack, drinks.
3. **Favorites** — heart recipes and filter to favorites only.
4. **Search** — by title, case-insensitive.
5. **Recently viewed** — most recently opened first.
6. **Difficulty and ratings** — Easy / Medium / Hard and 1–5 stars; lists sort by rating, then A–Z.
7. **Light and dark mode** — saved to your account.
8. **Little Chef Badges 🏅** — 12 playful badges for milestones (save 10/50/100 recipes, cook 5/50/100 different dishes with "I cooked this!", cook your first breakfast, lunch, dinner, dessert, snack and drink). Shown only on the Profile page; when one is unlocked, the Cookly fork-spoon-knife logo pops up with confetti for a few seconds.

## Develop

```bash
. tools/env.sh        # local only: keeps caches in tools/ (see AGENTS.md)
npm install           # landing page + rules test tooling
cd apps/cookly && flutter pub get && flutter run -d chrome
```

Checks (same as CI):

```bash
cd apps/cookly && dart format --output=none --set-exit-if-changed lib test && flutter analyze --fatal-infos && flutter test && cd ../..
npm run lint          # landing page
npm run test:rules    # security rules (needs Java)
npm run build:site    # dist/
```

## Deploy
Push to `main`. GitHub Actions verifies, builds and publishes to Firebase Hosting with keyless Workload Identity Federation (no stored keys). See `.claude/skills/publish/SKILL.md`.
