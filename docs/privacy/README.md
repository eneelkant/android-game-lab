# Privacy policy pages (not published yet)

Static HTML for each game under this folder. Suitable for GitHub Pages or any static HTTPS host.

**Do not claim these pages are live.** In-app and listing placeholders remain `PRIVACY_POLICY_URL_PENDING_HOSTING` until a real HTTPS URL is verified.

**GitHub Pages status:** Not confirmed live from this lab environment (Pages API Forbidden / not configured). Workflow file: `.github/workflows/privacy-pages.yml`.

## Exact owner steps to publish (GitHub Actions)

1. Commit and push `docs/privacy/` and `.github/workflows/privacy-pages.yml` to `main` when you are ready (this agent run does **not** push).
2. Open the GitHub repo → **Settings** → **Pages**.
3. Under **Build and deployment** → **Source**, choose **GitHub Actions**.
4. Open the **Actions** tab → run workflow **Deploy privacy policies** (or push a change under `docs/privacy/`).
5. When the workflow succeeds, copy the Pages site URL from the deployment summary (typically `https://<owner>.github.io/<repo>/`).
6. Verify each policy loads over HTTPS, for example:
   - `…/si-001-bubble-comet.html`
   - `…/si-002-slice-rush.html`
   - `…/si-003-jungle-run.html`
   - `…/si-004-markline.html`
7. Only after those URLs work, replace `PRIVACY_POLICY_URL_PENDING_HOSTING` in:
   - SI-001 `app/src/main/res/values/strings.xml` → `privacy_url`
   - SI-002 / SI-003 `strings.xml` → `privacy_url`
   - SI-004 `lib/constants/settings.dart` → `privacyPolicyUrl`
8. Use the same URLs in Play Console → App content → Privacy policy.

Contact on these pages: Neelkant Ekbote · neelkantone@gmail.com · +91-9663366828 (support/privacy only).
