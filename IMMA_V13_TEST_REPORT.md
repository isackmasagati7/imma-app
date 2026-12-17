# IMMA V13 — Test Report

Date: 2026-12-16

## Scope
V13 is based on the preserved V12 local prototype. It adds Supabase browser authentication using the configured project URL and public publishable key.

## Implemented
- Email + password registration.
- Optional display name during registration.
- Supabase email-confirmation flow (confirmation is enforced by the Supabase project setting).
- Email + password sign-in.
- Forgot-password email request and password update after recovery redirect.
- Persisted Supabase session and sign-out.
- Authentication gate: main app is hidden until a valid Supabase session is available.
- No Supabase secret/service_role key is included in frontend configuration.

## Automated checks
- `node tests.js`: 50/50 passed.
- `node --check auth.js`: passed.
- `python -m py_compile server.py`: passed.
- HTML parser check: passed.
- Local server health route: checked separately.

## Not yet verified
- A live browser sign-up/sign-in/email-confirmation/password-recovery round trip against the user's Supabase project has not been performed from this build environment.
- Email delivery depends on Supabase SMTP/provider configuration and the user's mailbox.
- Browser must have internet access to load Supabase JS from jsDelivr.
- This remains a local prototype. Chats, calls, Status uploads, AI, payments and social features remain demo/local and are not production backend services.

## Security notes
- The publishable key is intended for browser use. Never add the Supabase secret or service_role key to frontend files.
- Keep Row Level Security enabled on all user data tables and verify policies before production.
- Use a production HTTPS domain and configure its Site URL and Redirect URLs before deployment.
