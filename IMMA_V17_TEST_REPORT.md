# IMMA V17 Test Report

## Local checks
- 15/15 V17 static integration checks passed.
- JavaScript syntax checks passed for `app.js` and `imma-data.js`.
- Python syntax check passed for `server.py`.
- Legacy V15/V16 test report is retained for history; it is not the V17 test result.

## Not yet verified
- V17 SQL has not been executed against the user's live Supabase project in this environment.
- Contacts, notifications, settings and call signalling need live two-account testing after migration.
- Live audio/video media calls and push delivery are not enabled.
- Status/chat/group integrations carried forward from V16 still need live end-to-end verification in the target Supabase project.

## Scope exclusions
AI, Marketplace, Business Profiles and Payments are deferred by user request.
