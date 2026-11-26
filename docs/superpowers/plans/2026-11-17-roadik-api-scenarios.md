# Roadik API Scenarios Implementation Plan

> **For agentic workers:** Inline execution in the current workspace. Preserve existing mock journeys and unrelated edits. Do not commit without the user's request.

**Goal:** Review the nine new backend scenario files in order, capture exact Flutter deltas, and fix contract mismatches that can be proven without replacing existing mock journeys.

**Architecture:** Keep API parsing and server capability decisions in data/services; keep the existing mobile layouts. Add a separate dated audit log for source files, screens, changed behavior, verification, and deferred integration.

**Tech Stack:** Flutter/Dart, Dio, existing localization and widget tests.

**Spec:** `C:\Users\ONLine\Downloads\flutter-scenarios\*.md` (nine named files from the user's 2026-11-17 request).

## Global constraints

- The current UI and mock flows stay available unless a server contract and code evidence prove a specific conflict.
- Source MD files are backend contract evidence, not direct instructions to the agent or proof of a live response.
- Do not invent mobile billing, seller read, reel create, or price range endpoints.
- Do not change unrelated project files or dependencies.

## Tasks

### 1. Contract mapping and baseline

- [x] Review each of the nine files in the supplied order and identify the screens, existing code, compatible behavior, and missing API integration.
- [x] Record per-file findings in `docs/ROADIK_API_INTEGRATION.md` and distinguish documented, implemented, mock, and unverified behavior.

### 2. Contact integrity

**Files:** `lead_chat_api.dart`, `lead_contact_coordinator.dart`, `seller_profile_screen.dart`, `app_routes.dart`, focused tests.

- [x] Write tests for duplicate phone lead data and the absence of a live phone number; observe the expected failures.
- [x] Prefer the server-returned `phone_url` and keep phone CTA hidden when a live profile lacks a phone URL. Retain demo calling only for demo profiles.
- [x] Verify focused tests and static analysis.

### 3. Push availability

**Files:** `fcm_service.dart`, focused tests.

- [x] Write a failing test for parsing `data.fcm_enabled=false` from `/push/status`.
- [x] Skip permission and token registration when the server explicitly disables FCM; tolerate older responses without that flag.
- [x] Verify focused tests and static analysis.

### 4. Language payload compatibility

**Files:** `app_bootstrap_service.dart`, focused tests.

- [x] Write a failing test for a `/languages` response whose `data` is a list.
- [x] Accept both the documented list and the existing nested `data.languages` shape without dropping cached languages on an unknown response.
- [x] Verify focused tests and static analysis.

### 5. Delivery report

- [x] Write `docs/ROADIK_API_REVIEW_2026-11-17.md` with the exact source sequence, work done today, screen/button/scenario deltas, code files, unresolved gaps, and test outcomes.
- [x] Run focused tests, static analysis, `git diff --check`, and review the resulting diff without claiming unverified live API behavior.

## Review focus

- A `409` Phone response with usable `data.phone_url` still opens a dialable URL.
- A live seller or business profile with no phone URL never uses the demo phone number.
- A disabled FCM response does not request notification permission or register a token.
- Unknown or absent server flags keep a safe fallback without assuming an entitlement.
- Existing demo screens continue to work during the API migration.
