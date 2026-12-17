# IMMA V15 — Chat & Groups integration report

## Implemented in this build
- Supabase chat list retrieval for the authenticated account.
- Public profile search RPC (`imma_search_users`) returning only user ID, username and display name.
- Direct chat creation and group creation using the authenticated Supabase client.
- Message history retrieval and text message insertion.
- Realtime INSERT subscription for messages.
- Own-message edit and soft-delete operations guarded by RLS.
- Preserved local IMMA AI demo chat and the approved app appearance.

## Automated checks
- 60/60 source-level checks pass.
- JavaScript syntax checks pass for `app.js`, `imma-data.js`, and `auth.js`.
- Existing profile, auth, Status, responsive UI, and security configuration checks remain passing.

## Not yet verified / not yet live
- Supabase SQL has not been executed in the user's project from this environment.
- No two-account end-to-end test has been run against the live Supabase project.
- Realtime delivery must be checked after SQL setup and enabling `imma_messages` in the `supabase_realtime` publication.
- Group member selection currently requires user UUIDs; member picker/admin management is pending.
- Voice notes and attachments are not yet uploaded to Storage.
- LiveKit/WebRTC calls, AI provider gateway, push notifications and marketplace transaction workflows remain pending.

## User setup required
1. Open Supabase Dashboard → SQL Editor.
2. Paste and run the complete updated `IMMA_V15_SCHEMA.sql` from this package.
3. Confirm the SQL Editor reports success.
4. Sign in to IMMA with two different registered accounts on separate browsers/devices.
5. From account A, use New chat to search account B by display name or username.
6. Send a message; confirm it appears on account B without refreshing.
7. Reply from account B and confirm it appears on account A.

Do not share passwords, Resend API keys, Supabase secret keys, or service-role keys in chat. Only the publishable key belongs in the browser configuration.
