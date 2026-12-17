# IMMA V16 — Status Integration Report

## Implemented
- Status text, audio upload, image/video plus audio, and direct voice recording now publish through the authenticated Supabase client.
- Status rows persist in `public.imma_posts` with status type, audience, and expiry timestamp.
- Audio and media files upload to a private `imma-status-media` Storage bucket under the authenticated user's UUID folder.
- Status list loads unexpired records and requests short-lived signed URLs for attached media.
- Status view renders image/video and audio previews.
- V16 SQL migration creates Status schema/storage and repairs earlier manual Chat column naming differences (`role` -> `member_role`, `content` -> `body`) without dropping existing records.

## Privacy / scope
- `Only me`, `Public`, and `Followers` are represented by RLS policies. `My Contacts` currently maps to Followers because a dedicated contacts graph is not yet implemented. `My Contacts Except` and `Only Share With` are not presented in this build.
- Private storage read access is tied to a visible Status row.
- Expired Status rows are hidden from the list; automated background deletion is not yet configured.

## Verification
- JavaScript syntax checks: passed.
- Python server syntax check: passed.
- Automated suite: 60/60 passed after V16 updates.
- No live Supabase request, upload, or two-account test has been performed from this build environment.
