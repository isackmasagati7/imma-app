# IMMA V17 — Full Integration Foundation (AI / Marketplace / Payments deferred)

## Included in this build
- V16 authenticated Supabase email auth, profiles, chats, groups, messages, Status and private Status media are retained.
- New Supabase data-layer methods for contacts, blocks, call history, call participants, call signalling, in-app notifications and user settings.
- V17 SQL migration adds owner-private contacts and block lists, call signalling records with participant-scoped RLS, notification metadata/indexes, settings updated-at trigger, and Realtime publication entries.
- UI navigation keeps AI visible but disabled as a future module; AI chat shortcut is removed. Story screen is reduced to non-commerce creator stories. Marketplace, Business Profiles and Payments are not exposed in this build.

## Important integration boundaries
- Audio/video calls are NOT yet live media calls. V17 supplies authenticated call records and realtime signalling storage only. A WebRTC client state machine plus TURN/STUN configuration or LiveKit deployment and device-to-device testing are still required before live calls.
- Push notifications are NOT delivered by this local browser build. In-app notification read/list APIs and DB Realtime are included; web push service worker, VAPID keys and trusted server/Edge Function delivery remain required.
- Contacts are IMMA account contacts by user UUID. Phone-book sync is deferred until phone registration/permissions are implemented.
- SQL migration must be applied after V16. No live Supabase credentials are included.

## Excluded by request
AI, Marketplace, Business Profiles, Payments/ClickPesa. Existing legacy schema tables are left untouched for future work.
