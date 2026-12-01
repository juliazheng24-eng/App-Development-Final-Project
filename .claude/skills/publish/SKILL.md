---
name: publish
description: Publish Cookly (landing page + Flutter web app + Firestore rules) to Firebase Hosting at cookly-app-9564.web.app. Use when asked to deploy, publish, release or ship the site, or to check why the CI publish job failed.
---

# Publish Cookly

## Normal path: let CI publish
Publishing is automatic. Every push to `main` runs `.github/workflows/ci-cd.yml`; when verify + build pass, the **Publish to Firebase** job deploys Hosting and Firestore rules.

1. Run the **verify** skill locally first.
2. Commit and push to `main` (ask the user before pushing).
3. Watch the run:
   ```bash
   ./tools/gh.sh run watch --exit-status $(./tools/gh.sh run list --workflow ci-cd.yml --limit 1 --json databaseId -q '.[0].databaseId')
   ```
4. Confirm the live site: `curl -sI https://cookly-app-9564.web.app/ | head -1` and open `/app/`.

## Caching (don't break updates)
Flutter web file names (`main.dart.js`, `flutter_bootstrap.js`, `/app/` itself) stay the same between releases, so `firebase.json` sends `Cache-Control: no-cache` for everything except images and fonts. Browsers then re-check each file (cheap, thanks to ETags) and always get the newest release. Never add a long `max-age` to `.js`, `.css`, `.json`, `.html` or `.wasm` files — users would keep running an old version.

## How CI authenticates (keyless)
- GitHub OIDC → Workload Identity Federation pool `github` / provider `github-oidc` in project `cookly-app-9564`.
- Only the repo `juliazheng24-eng/App-Development-Final-Project` may impersonate the service account `github-deployer@cookly-app-9564.iam.gserviceaccount.com`.
- That account only has Firebase Hosting Admin, Firebase Rules Admin and Service Usage Consumer.
- The workflow reads repository **variables** (not secrets): `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_DEPLOY_SERVICE_ACCOUNT`.
- **Never** create service-account keys or commit credentials.

## Manual fallback (only if CI is unavailable and the user asks)
```bash
. tools/env.sh
npm run build:site
firebase deploy --only hosting,firestore:rules --project cookly-app-9564
```
Deploying publishes publicly — confirm with the user first.
