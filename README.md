# IMMA Code — V15 Backend Foundation

V15 is based on V14 and preserves its email authentication and profile integration. It adds a Supabase schema and reusable data-access layer. **It is not yet a full end-to-end integration release**: the visible UI still needs to be wired to the new data layer, and external services (LiveKit, AI gateway, push notifications, Storage policies) are not configured. See `IMMA_V15_STATUS.md` and `IMMA_V15_TEST_REPORT.md` before setup.

## V15 files
- `IMMA_V15_SCHEMA.sql` — initial tables, indexes and RLS policies.
- `imma-data.js` — authenticated data methods for core backend resources.
- `IMMA_V15_STATUS.md` — accurate scope, setup and security boundaries.
- `IMMA_V15_TEST_REPORT.md` — validation results and untested areas.

## Setup
1. Run the SQL file in Supabase SQL Editor only after reviewing it.
2. Do not disable RLS or use a service-role key in the browser.
3. Run `python server.py` and open `http://127.0.0.1:8000`.
4. This build is for continued integration/testing, not production deployment.

---

# IMMA Code — V14 (Supabase User Profile Integration)

Current package: **V14**, built from the preserved V12 baseline. It adds Supabase Email + Password sign-up, email confirmation flow, sign-in, password reset, session persistence and sign-out. V12 remains unchanged in the IMMA Library. The existing chat, Status, calls, Story, AI, marketplace and payment screens remain local/demo features.

This is the first source-code workspace for IMMA. It contains a responsive, dark/neon-purple/pink web prototype for the four workstreams assigned to the assistant:

- **Part 2 — Interface & Chats:** five approved primary tabs, chat list, message view, local demo messaging, profile/settings/search dialogs.
- **Part 3 — Messaging, Groups, Calls & Notifications:** chat interaction, call history and group-call UI (50-person limit shown in the specification), notifications/settings previews.
- **Part 5 — Social, Business & Marketplace:** Updates, Status, Story, creator discovery, community previews, business/marketplace product catalogue and demo cart actions.
- **Part 6 — Payments & Monetization:** subscription tiers, creator eligibility/split, wallet and payment-method previews.

## Important implementation boundary

This milestone is a **local interactive prototype**, not a production-ready IMMA service. Local chat/posts/products are demo data persisted in the browser's local storage. Supabase authentication is configured in the browser using the project URL and publishable key. No actual messages are sent to another person. No microphone/camera is activated. No real AI inference is performed. No payment is charged, wallet funded, seller paid, or subscription activated. E2EE, LiveKit/WebRTC, AI providers, mobile-money/bank gateways, moderation services, push notifications and cloud storage are not connected yet. The Supabase publishable key is public by design; never add a Supabase secret/service_role key to frontend files. Protect all database tables with Row Level Security. UI labels and sample metrics are illustrative demo content, not live account data.

A dated test report is included as `TEST_REPORT.md`. Current source/contract tests (16/16), local HTTP route checks (6/6), HTML parsing and CSS parsing pass. A Playwright Chromium browser run was attempted but browser navigation was blocked by the test environment (`ERR_BLOCKED_BY_ADMINISTRATOR`), so interactive browser end-to-end, rendered responsive, screen-reader and device testing remain outstanding.

The prototype does not yet satisfy the full production requirements for Android/iOS native apps. The approved Android minimum remains Android 8.0 (API 26). A later Flutter client and platform-specific device testing are required to prove Android/iOS compatibility.

## Run on Windows 11

Only Python 3.10+ is required for this first milestone; Python 3.13 is suitable. No Node.js, Flutter, Java or Android Studio is needed to run this prototype.

1. Extract the `imma code` folder to a convenient location, e.g. `Documents`.
2. Open the folder in File Explorer.
3. Click the address bar, type `cmd`, and press Enter.
4. Run:

   ```bat
   py server.py
   ```

   If `py` is unavailable, use `python server.py`.
5. Open `http://127.0.0.1:8000` in Chrome or Edge. Internet is required to load the Supabase JavaScript SDK and authenticate.
6. Stop the server with `Ctrl + C` in the Command Prompt.

The server binds to localhost only. To check its health, open `http://127.0.0.1:8000/api/health`.

## Developer tests

From the project folder run:

```bat
node tests.js
```

Node.js 18+ is needed only for the test script. The app itself does not require Node.js. The Python server uses only Python's standard library.

## Project structure

```text
imma code/
  index.html              Main app shell and approved five-tab navigation
  styles.css              Responsive dark/neon UI
  app.js                  Demo interactions and screen rendering
  auth.js                 Supabase Email authentication flows
  supabase-config.js      Supabase project URL and publishable key
  server.py               Local static server and health endpoint
  tests.js                Source/contract smoke tests
  manifest.webmanifest    PWA metadata
  assets/imma-mark.svg    IMMA prototype app mark
  README.md               Setup, limitations and test instructions
```

## Decisions carried into this prototype

- Official app name: IMMA.
- Dark black interface with neon purple/pink accents.
- Five main tabs only: Chats, Updates, Calls, Story, AI.
- Business & Marketplace and Payments & Monetization are secondary workspaces, not extra bottom tabs.
- Android 8.0+ remains the approved minimum for the eventual native app.
- Group voice and video calls: maximum 50 participants each, including the initiator.
- Group size: 5,000 members; separate from live-stream audiences.
- Upload limits: photos 50 MB, videos 1 GB, documents/files 500 MB.
- Creator monetization preview: 1,000 followers, 10,000 views in 30 days, account age 30 days, engagement 2%, 60% creator / 40% IMMA net ad revenue, minimum withdrawal TSh 5,000.
- Subscription prices shown are the approved monthly prices. A plan cannot become active from this demo without real payment verification.

## Next engineering stages

1. Build a real Flutter Android/iOS client and a production web client from the approved design system.
2. Establish backend architecture, authentication, database schema, storage, authorization and audit logging.
3. Implement end-to-end encrypted messaging and secure multi-device key management using vetted protocols.
4. Integrate LiveKit/WebRTC for calls and verify group-call capacity under load.
5. Implement Updates/Status/Story, communities, business, marketplace, order/dispute and seller-settlement workflows.
6. Implement a server-side payment ledger and integrate payment providers only after merchant onboarding and sandbox certification.
7. Implement subscriptions, entitlements, creator payouts, ad revenue accounting and reconciliation.
8. Add AI Gateway/provider adapters, content moderation/reporting and push notifications.
9. Perform accessibility, security, privacy, Android API 26+, iOS, browser, performance, load, recovery and payment sandbox testing.

## Accuracy and quality

A passing source smoke test is not a 99.9% accuracy/performance/appearance guarantee. That target requires defined acceptance criteria, representative Android/iPhone devices, supported browsers, real backend services, provider sandboxes, security review, load tests and measured results. Keep a test report for every release and do not advertise a metric until it has been measured.


## IMMA User Manual (integrated in this prototype)

A user-facing Help/User Manual is available from the `?` button in the top bar. It provides searchable articles, category filters, step-by-step instructions and explanations of available options. It is intended for ordinary users only; it contains no administrator dashboard or administration instructions.

The guide content is currently a starter manual aligned to the prototype and approved blueprint. It must be expanded as each production screen and control is implemented. Prototype actions that are not connected to real services are explicitly described as demo/planned behavior. The separate PDF manual is distributed with this project package.

### Test status

`node tests.js` runs source-level smoke/contract tests. These tests verify JavaScript syntax, selected UI contracts, guide presence and documented product decisions. They do not replace browser-based end-to-end testing, accessibility testing, Android/iOS device testing, security review or production integration tests.


## Chat AI na Voice Notes (prototype update)

- Kila mazungumzo yana kitufe cha **✳ AI** kwenye kichwa cha Chat. Kinafungua sehemu ya kuandika ombi la AI bila kuondoka kwenye mazungumzo. Kwa sasa ni UI/demo tu; hakuna inference ya AI inayofanyika hadi AI Gateway na provider API ziunganishwe.
- Composer ina kitufe cha **🎙** cha kurekodi voice note kupitia `getUserMedia` na `MediaRecorder`. Browser lazima iwe na ruhusa ya microphone; `localhost` inaruhusiwa na browser za kisasa.
- Recording inaweza kusimamishwa na kuonyeshwa kama audio player ya preview kwenye chat ya sasa. Kitufe cha Futa kinafuta recording inayoendelea.
- **Kikomo muhimu:** voice note hii ni local preview tu. Haipakii server, haisawazishwi kwenye vifaa vingine na haitumwi kwa mpokeaji. Blob URL ya preview si persistent; refresh au kufunga ukurasa huondoa uwezo wa kuicheza tena. Backend ya secure media upload, storage, delivery na access control bado inahitajika.
- Calls zilizopo ni demo preview tofauti na voice notes; hazianzishi simu halisi.


## Status Settings (updated for local testing)

The Updates > Status composer supports three demo formats:

- Audio-only Status: select an audio file.
- Photo/video with audio: select one image or video and one audio file.
- Direct Voice Recording: allow microphone access, record, stop, preview, then publish.

Choose an expiry of 24, 36, 48, 60, or 72 hours. The demo records the selected audience and expiry locally and filters expired Status entries when the Updates screen is opened.

**Prototype limitation:** selected media is not uploaded to a server, delivered to contacts, or synchronized across devices. Direct recordings are browser-session previews; the recording URL is intentionally not persisted. Production use requires authenticated secure media upload, storage, delivery, server-side expiry enforcement, and moderation/privacy controls.


## V8 Status composer test

Run `python server.py` from this folder, then open `http://127.0.0.1:8000`. Open Updates, select Create Status, and choose the Status type from the first dropdown. Run automated checks with `node tests.js`. The Status media and recording features are local-demo previews only; they are not uploaded or delivered to other users.


## V9 Status composer update (10 December 2026)
The Status composer now opens with four prominent visual choices: Text, Audio tu, Picha/Video + Audio, and Rekodi sauti. Selecting a choice reveals only the relevant controls. Audience and expiry settings remain available. This remains a local demo: selected media is not uploaded or delivered to contacts; production backend integration is still required.


## V11 — ClickPesa payment foundation
- ClickPesa is the selected primary payment gateway.
- Added TZS subscription checkout preview with monthly and annual (11× monthly) options.
- Added server-side payment intent creation and SQLite transaction history/audit records.
- Payment intents remain `awaiting_gateway_setup`; no money is charged and no subscription is activated.
- Webhook endpoint fails closed until signature/checksum and provider transaction verification are configured.
- No ClickPesa credentials or secrets are included. Live checkout requires merchant onboarding, sandbox credentials, exact current API contract, verified webhook setup and end-to-end sandbox tests.
- Run with `python server.py`; visit `http://127.0.0.1:8000`.


## V12 — Chat Experience (14 December 2026)

This milestone improves the local chat prototype with per-message Reply, Forward, Edit and Delete actions; a reply quote preview; and a local attachment picker for images, videos and common documents. Attachment metadata is shown in the conversation and the approved client-side file-size limits are checked (photo 50 MB, video 1 GB, document 500 MB).

**Important boundary:** V12 remains a local prototype. Attachments are not uploaded or delivered, forwarded messages remain local demo data, and message actions are not synchronized with another account/device. Voice-note previews still use temporary browser object URLs. IMMA AI in chat remains a UI preview without live AI inference. Production messaging requires authenticated backend APIs, secure object storage, delivery/sync, authorization checks, encryption and abuse/rate controls.

Run regression tests with `node tests.js`.


## V13 Supabase setup

- The project URL and publishable key are in `supabase-config.js`. This file contains only the public publishable key; do not put a secret/service_role key in browser code.
- Supabase Authentication Email provider must be enabled.
- In Authentication → URL Configuration, set Site URL to `http://127.0.0.1:8000` and allow redirects `http://127.0.0.1:8000/**` and `http://localhost:8000/**`.
- Email confirmation is handled by Supabase. A user must open the verification email before signing in when confirmation is enabled.
- The local app uses the browser SDK from jsDelivr, so internet access is required.
- Forgot password sends a Supabase recovery email. The recovery link returns to the configured local Site URL.
- This is still a local prototype. Do not deploy it as a production service without security review, RLS review, SMTP setup, abuse controls and backend architecture.


## V14 — Supabase User Profile

V14 adds a real account-profile editor backed by the existing `public.profiles` table. The Profile control reads the signed-in Supabase user and their own profile row, displays email-confirmation status, and lets the user update `display_name` and optional `username`. It also updates the Auth user metadata display name. The profile query and update use the signed-in user's ID and rely on the existing Row Level Security policies.

**Expected database setup:** `public.profiles` has columns `id` (references `auth.users.id`), `username`, `display_name`, `avatar_url`, `created_at`, and `updated_at`; RLS is enabled; users can select/update only their own row; an Auth trigger creates the profile row on signup. This is the setup already completed in the user's Supabase project. If the row is missing, V14 reports that the profile trigger needs checking; it does not bypass RLS or use a service-role key.

**Scope boundary:** V14 connects the account profile only. Chats, Status, calls, Story, AI, marketplace and payments remain demo/local features and are not yet synchronized between users or devices. Keep the V13 archive unchanged.

Run regression tests with `node tests.js`.

## V15.1 — Chat & Groups integration work

This update connects the Chats screen to Supabase for authenticated users:

- Loads chat memberships and chat records from `imma_chat_members` / `imma_chats`.
- Searches registered accounts by public username or display name using the `imma_search_users` RPC. The RPC returns only profile ID, username and display name; it does not expose email addresses.
- Starts direct chats and creates groups using the signed-in user's session.
- Loads messages from `imma_messages`, sends text messages, and subscribes to realtime inserts.
- Supports own-message edit/delete through Supabase row-level security.

**Required database action:** Run the complete `IMMA_V15_SCHEMA.sql` in Supabase SQL Editor. It is designed to be re-runnable and includes the `imma_search_users` function. If you previously ran the earlier V15 foundation SQL, run the updated full SQL again so this RPC is installed.

**Group creation limitation in this build:** Group members are entered as Supabase user UUIDs. A more friendly member picker and admin/member management screen remain to be built. Voice notes and attachments still use local preview behavior and are not yet uploaded to Supabase Storage. Calls are not live; LiveKit/WebRTC setup is still pending.

**Verification boundary:** 60/60 automated source checks pass, including JavaScript syntax checks. This environment cannot sign in to your Supabase project or run a two-account end-to-end test on your behalf. Live database permissions, two-user message delivery, and realtime behavior must be verified after you run the SQL and test with two registered IMMA accounts.


## IMMA V16 — Supabase Status integration

V16 persists Status records in `public.imma_posts` and uploads Status media/audio to the private `imma-status-media` Storage bucket. Supported modes: text, audio upload, image/video plus audio, and direct microphone recording. Status expiry is stored in UTC and filtered after expiry.

Before using V16, run `IMMA_V16_SCHEMA.sql` in Supabase SQL Editor. This migration also aligns the earlier manual Chat schema (`role`/`content`) with the client-facing fields (`member_role`/`body`) without deleting existing rows. It creates the Status table if absent and configures private storage/RLS.

Privacy note: the current contacts selector maps to followers until a dedicated contacts relationship system is implemented. Selected-people and contacts-except rules are not yet implemented. Media uploads use a 1 GB bucket cap; configure tighter per-media limits in a production upload service.

This remains an integration prototype. Live multi-account delivery, storage playback permissions, and real device tests must be verified by the project owner after applying the V16 SQL.


# IMMA V17 setup
1. Keep your V15/V16 folders unchanged. Extract this V17 ZIP into a NEW folder.
2. This is an upgrade for the existing IMMA project: your V15 foundation schema must already be installed. In Supabase SQL Editor, run `IMMA_V17_COMPLETE_SCHEMA.sql` once; it applies the V16 compatibility/Status migration followed by V17 tables and policies. It is not a fresh-project bootstrap.
3. Confirm `supabase-config.js` still contains your project's URL and publishable/anon key only. Never add a service-role key to browser code.
4. Run `python server.py` from this folder and open `http://127.0.0.1:8000`.
5. Test login, chat, group and all four Status modes using two real test accounts.

V17 adds Supabase client APIs for contacts, blocks, call history/signalling, in-app notifications and settings. Live media calls still require WebRTC/LiveKit plus TURN/STUN; push delivery requires a push service worker, VAPID keys and trusted server/Edge Function. AI, Marketplace, Business Profiles and Payments are intentionally deferred.
