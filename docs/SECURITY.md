# Cookly – Security & Data Access

## Who can access what
| Data | Path | Who can read | Who can write |
|---|---|---|---|
| Profile, theme, earned badges | `users/{uid}` | that user | that user |
| Recipes | `users/{uid}/recipes/{id}` | that user | that user (validated) |
| Anything else | — | nobody | nobody |

Enforced by `packages/firestore-rules/firestore.rules`:
- **Authentication required:** every rule checks `request.auth.uid == uid`.
- **Deny by default:** a final catch-all rule denies every other path.
- **Write validation:** a recipe needs a non-empty title (≤ 120 chars). Category, difficulty, rating (0–5 whole number), favorite (bool), ingredients/steps (≤ 100) and photos (≤ 4) are optional but type-checked.

## How it's tested
`packages/firestore-rules/tests/rules.test.mjs` runs against the Firestore emulator (locally with `npm run test:rules`, and in CI on every push). It checks that:
- a user can read/write their own data,
- another signed-in user **cannot** read, write, update or delete it,
- signed-out visitors cannot read or write anything,
- unknown collections are locked,
- invalid data (empty title, rating 6, unknown category, 5 photos, …) is rejected on create **and** update.

## Secrets & credentials
- No secrets are stored in the repo. `apps/cookly/lib/firebase_options.dart` holds Firebase's *public* project identifiers, which every visitor's browser downloads anyway; access is controlled by Auth + the rules above.
- `.gitignore` blocks `.env*`, `*.pem`, `*.key`, keystores and service-account JSON.
- **Deploys are keyless.** GitHub Actions signs in to Google Cloud with short-lived OIDC tokens (Workload Identity Federation). Only the `main` branch of `juliazheng24-eng/App-Development-Final-Project` may use the `github-deployer` service account, which has only Firebase Hosting Admin, Firebase Rules Admin and Service Usage Consumer. It has **no** downloadable keys.
- The GitHub repository is private; collaborators are invited individually.

## Web hardening
Firebase Hosting sends `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin` and a restrictive `Permissions-Policy` on every page (see `firebase.json`).

## Reporting a problem
Open a private issue in the GitHub repo or contact the maintainer directly.
