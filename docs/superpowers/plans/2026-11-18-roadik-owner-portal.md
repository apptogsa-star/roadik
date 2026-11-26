# Roadik Owner Portal Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Connect documented owner portal reels, leads and report reads to the existing mobile navigation without changing the mock journey.

**Architecture:** Keep `MerchantDemoCubit` and its screens for the demo. A new portal API resolves seller/business from the authenticated `user.has_business_profile` and exposes typed read/action contracts. Logged-in routes show focused live views that only expose server-authorized actions; unexpected payloads become retryable errors, not empty lists.

**Tech Stack:** Flutter, Dio `ApiClient`, GetIt, widget screens and focused Dart tests.

**Spec:** `C:/Users/ONLine/Downloads/flutter-scenarios/accounts-businesses.md`, `entitlements-billing.md`, `contact-and-chat.md`, `errors-and-empty.md`.

## Global Constraints

- Preserve the existing mobile UX and mock flow.
- Do not infer checkout, reel creation, edit, hide, delete, or unlisted status endpoints.
- Portal actions come from response flags; show server messages on refusal.
- Use translations for new visible strings.

## Review Focus

- Business versus C2C portal selection must use `/auth/me` user data.
- A list with an unexpected wrapper must error instead of appearing empty.
- Chat lead status must not send automated intermediate values.
- A successful publish/sold/status action must refresh from the server.
- Analytics advanced content must stay hidden when unavailable.

## Tasks

### Task 1: Portal contract and transport

- [x] Write tests for portal selection, list parsing, `actions.*`, terminal status restriction and endpoint paths.
- [x] Run tests and confirm expected failures.
- [x] Implement `OwnerPortalApi` and focused models.
- [x] Run tests and analyzer.

### Task 2: Live mobile owner views

- [x] Write widget tests for action visibility and retry state.
- [x] Run tests and confirm expected failures.
- [x] Build live Reels, Leads and Reports views using the portal API.
- [x] Route logged-in users to live views while preserving demo screens for guest/demo mode.
- [x] Run tests and analyzer.

### Task 3: Other documented reads and report

- [x] Add paginated business review reading if the detail screen needs more than its preview.
- [x] Assess Reverb configuration and event contract before adding a socket client.
- [x] Update `ROADIK_API_IMPLEMENTATION_2026-11-18.md` with completed paths and remaining contract gaps.
- [x] Run focused verification and record any existing suite/build failures.
