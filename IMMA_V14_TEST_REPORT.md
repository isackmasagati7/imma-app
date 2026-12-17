# IMMA V14 Test Report

Date: 16 December 2026

## Scope
V14 is based on the preserved V13 email-authentication prototype. It adds a Supabase-backed account profile editor using the existing `public.profiles` table and Row Level Security.

## Automated checks
- JavaScript syntax and app structure: passed.
- Supabase auth integration retained: passed.
- Profile fetch uses the authenticated Supabase user ID: passed.
- Profile update writes `display_name`, optional `username`, and `updated_at`: passed.
- Auth user metadata display name is updated after profile save: passed.
- Username validation and email verification status display: passed.
- Asset cache-busting and local health endpoint version: passed.
- Existing chat/status/call/marketplace/payment prototype regression checks: passed.

Result: **50/50 automated tests passed** (`node tests.js`). Python server syntax check passed (`python -m py_compile server.py`).

## Manual test still required
The user must open V14 locally, sign in using their verified IMMA account, open Profile, check that their existing profile row loads, edit display name or username, save, refresh, and confirm the changes remain. Automated checks do not prove live Supabase connectivity or RLS behavior.

## Important limitations
Only account profile is connected to Supabase in this milestone. Chats, Status, calls, Story, AI, marketplace, payments, push notifications, media storage, and multi-device synchronization remain demo/local features. No Supabase service-role key is included in the frontend.
