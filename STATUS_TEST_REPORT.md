# IMMA Status Settings — V10 Local Test Report

Date: 10 December 2026

## Status composer changes
- Replaced the less-visible format dropdown with four prominent selectable format tiles.
- Added active-state feedback and only reveals controls relevant to the selected format.
- Updated app.js cache version to v10.
- Retained the original Text Status option.
- Added Audio-only Status with audio file selection.
- Added Photo/Video plus Audio with required media and audio inputs.
- Added direct voice recording using browser microphone permission and MediaRecorder, with stop and local playback preview.
- Added expiry choices: 24, 36, 48, 60, or 72 hours.
- Retained audience selection and the Status list in Updates > Status.
- Expired demo Status entries are filtered when the Status view is rendered.
- Added a versioned app.js URL to reduce stale-browser-cache issues.
- Made the composer scroll within the screen on smaller displays.

## V10 icon design update
- Replaced the chat-header voice-call and video-call glyphs with distinct, accessible outlined SVG icons.
- Applied the same call icons to recent-call actions and group-call controls.
- Replaced the four Status format emoji with a consistent outlined icon family: text/edit, headphones/audio, image/video, and microphone/recording.
- Updated Status list type markers to match the new icon family.
- Added hover, active, focus, color, and mobile sizing treatments while retaining the existing dark purple/pink visual identity.
- Kept call and Status actions, audience settings, expiry choices, and media behavior unchanged.

## Automated checks
- `node tests.js`: 31/31 checks passed.
- Local HTTP smoke test: `/api/health`, `/`, `/app.js`, and `/styles.css` returned HTTP 200.

## Limitations
This is still a local prototype. Selected files and recordings are not uploaded to a server, delivered to contacts, or synchronized between devices. Direct recording requires a modern browser and microphone permission; use `http://127.0.0.1:8000` or `localhost`. Production use still requires secure authenticated media upload/storage/delivery, server-side expiry enforcement, and privacy/moderation controls. Automated browser end-to-end and physical Android/iOS tests have not been completed; an attempted headless browser run was blocked by the execution environment.
