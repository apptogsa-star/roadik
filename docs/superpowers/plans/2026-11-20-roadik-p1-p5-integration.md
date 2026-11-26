# Roadik P1–P5 Mobile API Integration Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Connect the newly documented P1–P5 mobile contracts to Flutter while keeping the established mobile mock experience available explicitly.

**Architecture:** Build focused Dio adapters and live mobile screens around the existing `ApiClient`, `ApiResponseParser`, `FeedReel`, and owner portal. Keep product checkout separate from billing. Preserve demo screens, and route authenticated users to live paths only where the contract and account support them.

**Tech Stack:** Flutter/Dart, Dio, flutter_test, existing image_picker and webview_flutter/url_launcher.

**Spec:** [20 November API update review](../../ROADIK_API_UPDATE_2026-11-20.md) and the 18 scenario files in `C:\Users\ONLine\Downloads\flutter-scenarios`.

## Global Constraints

- Preserve existing user changes and mock screens; do not reset or clean the dirty worktree.
- Phone and Chat only on mobile; no WhatsApp contact CTA.
- Server `actions.*`, `gates.*`, `billing.enabled`, and `meta.entitlement_code` are authoritative.
- No real checkout submission or profile mutation during verification without an authenticated test session and user awareness.
- No `price_min`/`price_max` discovery query.
- Keep existing product checkout untouched.

## Review Focus

- An unexpected response body must show an error, not a false empty state.
- Authenticated live routes must never silently fall back to demo data.
- Service/vehicle/general reel fields must not be mixed; video and photos are mutually exclusive.
- Billing disabled must prevent hosted checkout; successful web navigation alone must not imply activation.
- Seller redirect to a live business must switch to the business detail route before contact.

---

### Task 1: Shared entitlement error parsing

- [x] Add contract tests for `meta.entitlement_code` and `upgrade_hint` through envelope failure and Dio error paths.
- [x] Preserve `meta` in `ApiException` and `ApiResponseParser`; keep existing `message`/`errors` behavior.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 2: P5 seller and saved reels

- [x] Add contract tests for seller detail/redirect and saved-reels pagination.
- [x] Add seller read adapter, live seller data view, saved-reels list with unsave and empty/error/retry.
- [x] Wire `seller_public_id` through Feed and route/profile actions; add a saved-reels route/menu action.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 3: P2 analytics

- [x] Add contract tests for `summary`, `advanced_available`, `gates`, and `usage`.
- [x] Expand the owner report view with summary metrics, optional advanced metrics/charts/top listings, usage, and gated upgrade CTA.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 4: P1 reel authoring

- [x] Add contract tests for vehicle catalog, photo/video upload token, draft create/manage/update/delete and action gates.
- [x] Implement a live mobile authoring flow with picker, mutually exclusive media, server category/vehicle IDs, draft then publish, and entitlement error actions.
- [x] Expose edit/delete from live My Reels only when `actions.*` allows it; keep demo editor path. Editing currently saves the caption field only.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 5: P4 business write

- [x] Add contract tests for profile/create options, one business, branches, geocode, verification checklist/upload/submit and publish.
- [x] Implement live mobile business management entry and forms, using server options and validation messages; refresh `/auth/me` after creation and retain the demo wizard.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 6: P3 billing

- [x] Add contract tests for plans, subscription, payments, billing disabled, hosted checkout result and return synchronization.
- [x] Implement live plans/subscription/payments and boost offers; open hosted checkout without collecting card data.
- [x] Wire return handling to `GET /billing/checkout/return` and refresh subscription only after activation; retain mock previews.
- [x] Run static analysis on the touched integration surface. (Tests were not run in this pass.)

### Task 7: Integration and evidence

- [x] Connect authenticated live routes, DI and translations without changing product checkout routes.
- [ ] Run focused tests and full suite; record any failures separately. (Not run in this pass.)
- [x] Update the implementation report with files, screens, static analysis results, and unverified live/API behavior.
