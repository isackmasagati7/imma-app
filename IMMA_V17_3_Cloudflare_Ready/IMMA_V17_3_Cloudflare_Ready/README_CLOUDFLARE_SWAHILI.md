# IMMA V17.3 — Cloudflare Workers deployment package

This package serves the IMMA web frontend as Cloudflare Workers Static Assets.

## Important
- The Wrangler Worker name is `imma-app`, matching `https://imma-app.isackmasagati7.workers.dev`.
- Only files inside `public/` are deployed as website assets.
- SQL, local Python server files, test reports, and development notes are intentionally kept out of `public/`.
- `supabase-config.js` contains the Supabase project URL and publishable browser key. A publishable key is designed for browser use; never place a Supabase secret/service-role key in this package.
- Do not delete or recreate the existing Supabase project. This deployment updates the web frontend only.

## GitHub / Cloudflare Workers Builds
1. Back up the currently deployed GitHub repository before replacing its web files.
2. Put the contents of this package at the root of the repository. The root must contain `wrangler.jsonc`, `package.json`, and `public/`.
3. In Cloudflare Dashboard, open Workers & Pages > `imma-app` > Settings > Builds.
4. Confirm the connected Git repository and production branch are the intended ones. The Cloudflare Worker name must match `name` in `wrangler.jsonc`.
5. Set the build command to blank (no build step is needed).
6. Set the deploy command to `npx wrangler deploy`.
7. Commit and push the replacement files to the configured production branch. Cloudflare Workers Builds will build and deploy the new version.
8. Open `https://imma-app.isackmasagati7.workers.dev` in a private/incognito browser and test login, profile username saving, Cancel dialogs, Story/Status text, media selection, recording, and publishing.

## Rollback
If the new deployment causes a problem, use Cloudflare Dashboard > Workers & Pages > `imma-app` > Deployments. Find the last working deployment, open its three-dot menu, and choose Rollback.

## Notes
- This is a static frontend Worker package; it does not include a Python server.
- Supabase schema, RLS, Storage bucket and policies are separate from Cloudflare code. Do not run schema SQL from the public folder.
- Do not assume a feature is live merely because its UI renders; verify each feature with two registered accounts and a real phone/browser.
