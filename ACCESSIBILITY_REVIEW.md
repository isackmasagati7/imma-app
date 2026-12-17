# IMMA — Preliminary Accessibility Review

**Date:** 7 December 2026  
**Scope:** Static source review of milestone 0.1 only. This is not WCAG conformance certification.

## Improvements made in this pass

- Confirmed the document declares Swahili (`lang="sw"`).
- Confirmed the app has a main landmark and separately named desktop/mobile navigation landmarks.
- Added a visible `:focus-visible` outline for keyboard navigation.
- Added accessible names to the chat search and audience selector controls.
- Confirmed the live content region and toast status region are announced using `aria-live` / `role="status"` in the HTML shell.

## Findings still requiring work

1. Some icon-only controls in dynamically rendered screens rely on visual symbols or `title` text rather than a consistent `aria-label`.
2. Modal dialogs need complete keyboard behavior: focus placement, focus trapping, Escape-to-close where appropriate, and focus restoration to the opener.
3. Expanded/collapsed guide articles should expose `aria-expanded` and a programmatic relationship to their content.
4. Selected navigation and tab states should expose `aria-current` or `aria-pressed` consistently.
5. Color contrast, zoom/reflow, reduced motion, touch target sizes, and screen-reader reading order need manual checks.
6. A real screen-reader pass (for example NVDA on Windows and TalkBack on Android) has not been performed.

## Result

**Partial improvement only.** Source-level accessibility checks are useful regression checks, but they do not establish accessibility compliance. Complete the remaining findings and perform manual assistive-technology testing before release.
