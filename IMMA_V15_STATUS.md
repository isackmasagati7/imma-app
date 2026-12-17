# IMMA V15 status

## Completed in current build
- Supabase email authentication and Profile integration retained.
- Core Supabase schema and row-level security foundation.
- Chats screen reads authenticated user's chats.
- Search registered users by username/display name via a minimal profile-search RPC.
- Create direct chats and groups.
- Load/send text messages, subscribe to realtime inserts.
- Edit and soft-delete own messages through Supabase.
- 60/60 automated source checks pass.

## Requires user setup / verification
- Run the updated full `IMMA_V15_SCHEMA.sql` in Supabase SQL Editor.
- Test with two registered accounts to verify actual send/receive and realtime.
- Group member IDs are currently entered as UUIDs; a visual member picker remains pending.

## Still pending
- Supabase Storage uploads for attachments and voice notes.
- LiveKit/WebRTC voice/video calling.
- AI Gateway and provider credentials.
- Push notifications.
- Full Updates/Status/Story backend integration.
- Marketplace order workflow and other modules.
- Production deployment, E2EE and independent security review.

This build is not a production-ready full integration. Payments remain deferred.
