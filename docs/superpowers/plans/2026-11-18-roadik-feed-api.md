# Roadik Feed API Implementation Plan

**Goal:** Connect the existing mobile reels experience to the documented public Feed and protected social actions while preserving demo entry points.

**Architecture:** Parse the server envelope in a dedicated Feed API and model. Map live items into the existing mobile player with explicit visibility flags. The bottom navigation Feed requests server data; demo lists opened from other screens remain demo until their own data sources are connected. Keep loading, empty, retry, and cursor state in the Feed screen.

**Tech Stack:** Flutter, Dart, Dio, flutter_test, existing ApiClient/GetIt/localization.

**Spec:** `C:\Users\ONLine\Downloads\flutter-scenarios\feed.md`, `visibility-rules.md`, `filters-explore.md`; live public `GET /api/v1/feed` observed on 2026-11-18.

## Constraints

- Preserve the existing mobile layout, routes, mock UI, and unrelated dirty files.
- Never expose Phone/Chat on sold, own, general, or non-contactable live reels.
- Use server flags and state for live Like/Save/Follow; keep demo toggles local.
- Support photo-only reels and no cursor on a claimed `has_more` without looping.
- Do not send unsupported price query parameters.

## Tasks

### 1. Feed contract and API

- [x] Write focused tests for page envelope, item visibility, media, cursor, and query.
- [x] Implement Feed page/item model and typed API calls.
- [x] Verify tests and static analysis.

### 2. Player integration

- [x] Write focused tests for live CTA/verified/follow/Like/Save visibility and demo preservation.
- [x] Extend ReelVideoItem with live metadata and adapt the player to it.
- [x] Connect protected Like/Save/Follow with server state and login continuation.
- [x] Verify focused tests.

### 3. Feed screen

- [x] Write focused tests for loading/empty/error and tab state.
- [x] Fetch public Feed in the bottom navigation screen; pass live items into the player.
- [x] Implement tabs, guarded cursor pagination, and retry without replacing demo entry points.
- [x] Verify focused tests and update the audit with exact completed/blocked items.

The current workspace has extensive pre-existing uncommitted work, so implementation stays in place and only task-specific files are edited.
