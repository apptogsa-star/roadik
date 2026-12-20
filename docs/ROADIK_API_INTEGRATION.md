# Roadik Flutter API Integration

## Vehicle filter repair — 30 November 2026

The vehicle cascade now uses numeric parent IDs for mobile lookups, shares a controller across both Explore filter sheets, and preserves exact IDs into the Feed. Public live GET checks returned 30 generations for BMW model `72` and trim `121` for generation `79`; slug-only lookup requests returned empty lists. The earlier conclusion that generations was unavailable should not be used for this tested path. See [the implementation and verification record](ROADIK_VEHICLE_FILTER_FIX_2026-11-30.md) and its captured JSON responses. The focused Explore/Feed suite passed all 64 tests.

**Latest contract status:** [23 November 2026 support/notifications update](ROADIK_API_UPDATE_2026-11-23.md). **Latest implementation status:** this update's support/notifications work; the 20 November report remains the latest P1–P5 implementation record. Older tables below are dated baselines; later implementation status takes precedence.

## Current implementation snapshot — 23 November 2026

The existing support request screens now use the documented category, ticket list, and create APIs; `SupportApi` also implements ticket detail and reply calls for a detail UI when present. The existing notification inbox now fetches notifications and unread count, marks items read, and routes supported deep links; FCM token registration remains separate. See [the update record](ROADIK_API_UPDATE_2026-11-23.md) for implemented behavior, UI gaps, assumptions, and test results. No authenticated live API call was made.

## Current implementation snapshot — 20 November 2026

P1–P5 adapters and authenticated mobile routes are now in place for reel authoring, owner analytics, billing/Boost, business write/verification, C2C seller profiles, and saved reels. Existing demo routes remain available, and product checkout remains separate. See the [implementation report](ROADIK_API_IMPLEMENTATION_2026-11-20.md) for screen-level changes and limits.

This is source integration only: no authenticated Android session, live staging run, profile mutation, publish, or payment was performed. The 17 checks in `parity-qa.md` remain manual/pending. Caption-only reel editing and external Android App Links are still incomplete; API price filters remain undocumented.

**Purpose:** Keep a Flutter-focused record of backend API contracts, how each contract maps to the current app, what is missing or extra, and the implementation decisions that follow.

**Baseline source:** `C:\Users\ONLine\Downloads\flutter-scenarios\README.md` (reviewed 2026-11-17). This file records what that README says; it does not claim the APIs have been connected or verified against a live backend.

## How incoming API documents will be reviewed

For each document received, record:

1. **What it covers:** endpoints, request/response fields, state transitions, visibility rules, and errors.
2. **How the app should use it:** the screen and user action that call the API, required auth, and response-driven UI.
3. **Current Flutter state:** existing screen, repository/data source, mock behavior, and related routes.
4. **Delta:** behavior already present, missing behavior, and any app behavior that conflicts with or exceeds the contract.
5. **Impact and prerequisites:** files/layers affected, missing backend contracts, and questions that block a safe implementation.
6. **Decision and status:** implement now, keep as mock, defer until the contract exists, or clarify with backend; update this document as work proceeds.

Documentation statements are requirements to assess, not proof of implementation. Confirm each claim against the Flutter code before marking it implemented.

## API baseline from the README

- API base path: `/api/v1`.
- Common response envelope: `{ status, message, data, errors, meta }`; `GET /map/branches` is a GeoJSON exception.
- Protected routes use Sanctum Bearer tokens; the documented mobile account type is `client`.
- For Flutter business contact, the documented channels are **Phone and Chat**. Do not add WhatsApp, Interest, or Form contact actions from these contracts.
- Treat API capability flags such as `has_*`, `is_*`, `actions.*`, `terminal_actions`, and `sections[]` as the source of truth for visibility and actions.
- Send `X-Device-Lat` and `X-Device-Lng` together, or omit both.
- Foreground location acquisition, optional permission recovery and shared discovery headers were implemented on 5 December 2026: [location access report](ROADIK_LOCATION_ACCESS_2026-12-05.md). Native phone verification remains separate from widget/API-option tests.
- Ignore unknown `type`, `screen`, and response fields so new backend values do not break existing UI.
- Distinguish empty results from errors; show API messages where available and avoid immediate retry loops on throttling.

## Documented mobile API areas

The README and its linked scenario files describe:

- Authentication, profile, languages, Home, and map branches.
- Categories, reels, businesses, Feed, and Explore filters.
- Reel like/save, business follow/reviews, and visibility rules.
- Phone contact, lead chat, inbox, messages, and seller/business portal actions.
- Push token registration and portal reel publish/sold actions.

This is a documentation inventory only. Each area still needs comparison with the current Flutter implementation and its mock behavior.

## Gaps explicitly called out by the README

Do not invent or send these API contracts unless a later backend document adds them:

- **Subscription / boost checkout and in-app billing** are not ready as mobile `/api/v1` contracts.
- `GET /sellers/{id}` is not listed as an available read endpoint.
- `price_min` / `price_max` are not supported Explore API filters.
- Full reel creation from the mobile app is not available as a documented mobile API; `POST /reels` is explicitly absent. Portal publish/sold endpoints are separate documented actions.

The README does not specify a share endpoint. Reel sharing should be tracked as app/platform behavior unless a later backend contract introduces a server operation for it.

The current Flutter project already has a product checkout flow and endpoint constants. The README baseline does not establish whether those existing endpoints are part of this newer `/api/v1` contract, so they must be reconciled with the detailed backend documents before changing or replacing them.

## Scope exclusions

- `POST /whatsapp/webhook` is a server-to-WhatsApp webhook and is outside the Flutter app.
- Web dashboard-only behavior is not added to this mobile API record unless a backend document identifies a corresponding mobile contract.
- Existing website/mobile UX audit documents remain separate and are not removed or replaced by this API baseline.

## Current review status

| Area | README status | Flutter review status |
|---|---|---|
| API overview and integration rules | Recorded here | Not yet verified endpoint by endpoint |
| Explore price filter | No API parameters documented | Keep out of API requests until backend contract arrives |
| Subscription / boost checkout | No mobile billing contract documented | Defer API integration; reconcile current product checkout separately |
| Reel share | No share API documented | Treat as a client/platform capability; compare current UI separately |
| Other documented API areas | Listed above | Review as their scenario files arrive |

## Reviewed: `api-surface.md` (2026-11-17)

**What it provides:** A method/path/auth/throttle map for `/api/v1`. It does not define full request bodies or response schemas; use each scenario document before changing a screen or parser.

**Flutter impact:** `AppEndPoints.baseUrl` already points at `https://www.goroadik.com/api/v1/`. Auth, profile, Home, categories, reels, businesses, chats, and push paths have matching constants or existing call sites. Their presence in code does not mean each user journey is complete. The file also lists public discovery, protected engagement/contact/chat, seller and business portals, and their respective auth requirements.

**Difference to track:** `AppEndPoints` also contains product, cart, checkout, order, payment, and other legacy-looking paths that this surface does not list. Keep their current behavior separate until the backend confirms the corresponding mobile contracts. `GET /sellers/{id}`, `POST /reels`, mobile billing routes, and API price ranges remain explicitly unavailable. The WhatsApp webhook is server-side and excluded from app work.

**Status:** Route inventory reviewed; endpoint-by-endpoint payload and UI comparison continues with the scenario documents. No route was called merely because it appears in this map.

## Reviewed: `auth-session.md` (2026-11-17)

**What it provides:** Guest capabilities, email OTP, WhatsApp OTP, Google ID token, login completion, cold start through `/auth/me`, user flags, logout sequence, profile actions, and auth/error conditions.

**Product/backend clarification (2026-11-26):** WhatsApp OTP is not used in the current product flow. Account creation reuses the email OTP flow: request OTP, then verify it; for a first-time email the backend creates the `client` account during this same verification flow, while an existing email signs in. There is no separate registration endpoint. The email auth requests contain `email`, then `email`, `otp`, and optional `device_name`; they do not send a personal name or phone number at account creation. The backend confirmation was relayed by the product owner; the scenario Markdown and saved OpenAPI snapshot do not explicitly describe first-time account creation. Keep this clarification as current behavior and do not treat the older optional WhatsApp text as an enabled app flow. Google sign-in is also shown in the app's registration chooser, but the available docs do not say whether a first-time Google identity is provisioned as a new account.

The app's authenticated `PUT /profile` currently sends `name`, `email`, `phone`, and/or `preferences` when supplied. The saved OpenAPI snapshot does not define that request body's schema, so confirm the allowed profile fields and phone-verification rules with the backend before relying on them. These are profile-update fields, not registration fields.

| Contract area | Current Flutter implementation | Difference or action |
|---|---|---|
| Guest reading | Guest mode and public shell exist | Recheck each Home/Explore/Feed data source when its scenario arrives |
| Email OTP; optional WhatsApp route in older docs | Email request/verify and `device_name` are wired; first-time email registration uses the same OTP verification flow per current backend clarification | The current product uses email OTP. Flutter still contains the optional phone path and its `503` handling, but that is not an enabled product flow. `429` shows an error but has no structured retry state |
| Google | Sends Google `id_token` to `/auth/google` when configured | Error-specific availability and server payload need verification |
| Bearer and locale | `ApiClient` adds `Authorization` and `Accept-Language`; token lives in secure storage | Fixed restoration when secure token exists but the separate `is_logged_in` flag is false; auth request/response logging no longer prints tokens or OTP bodies |
| Cold start | Splash calls `AuthCubit.restoreSession()` and `/auth/me` | Now checks the saved token itself; `401` clears local auth, while temporary network failure retains cached session |
| User flags | `UserModel` parses `type`, `public_id`, `has_business_profile`, `preferences`, and avatar | Server's `client` account constraint is not independently validated in the client; portal entry should be checked against `has_business_profile` when portal scenarios arrive |
| Pending action | Phone/Chat lead intents resume after login | Like, Save, Follow, and other protected intents do not yet share this mechanism |
| Logout | Push unregister, `/auth/logout`, local clear, guest state exist | No Reverb subscription teardown is visible; live Reverb integration is also not present yet |
| Profile | GET/PUT and avatar upload exist | `DELETE /profile/avatar` is listed in the contract but has no corresponding data-source method |

**Implementation completed for this review:** Secure-token cold start is restored end-to-end across Splash, Cubit, and API header injection; network diagnostics no longer print the bearer token or request/response bodies. OTP methods hide on the documented `403`/`503` responses, and the choice control fits a narrow phone. Regression tests cover those behaviors. No live backend login or OTP was attempted.

**Next auth-specific work:** Assess deferred protected intents and structured `429` retry behavior. Confirm push payload and Reverb lifecycle against their dedicated files before changing those flows. Profile avatar deletion needs the response shape and screen behavior verified before wiring UI.

**Verification on 2026-11-17:** The five focused auth/session tests passed. The full Flutter suite finished with 22 passing and 9 failing tests. Those failures are in chat, reel, and general widget tests; several report a shader runtime-stage error, while others assert UI text or a share URL. The full suite is therefore not green, and these failures need separate review before a release claim.

## Incoming documents

| File | Summary | Status |
|---|---|---|
| `api-surface.md` | `/api/v1` method/path/auth map and unsupported routes | Reviewed; mapped above |
| `auth-session.md` | Guest, OTP, Google, cold start, logout, profile | Reviewed; first auth fixes implemented above |
| `accounts-businesses.md` | Client, business, seller C2C, follow, reviews, owner portals | Reviewed; model and UI gaps mapped below |
| `contact-and-chat.md` | Lead contact, chat, 409 duplicate, terminal states, Reverb | Reviewed; contact integrity fixes made below |
| `entitlements-billing.md` | Portal actions, listing/general limits, unavailable mobile billing | Reviewed; mock portal retained until response contracts |
| `errors-and-empty.md` | Envelope errors, empty states, throttling, retry | Reviewed; cross-screen gaps mapped below |
| `feed.md` | Feed tabs, cursor pagination, reel flags and CTAs | Reviewed; current reels remain mock |
| `filters-explore.md` | Shared filters, soft near, unsupported API price range | Reviewed; Explore remains mock and separate from product filters |
| `home-discovery.md` | Dynamic Home sections, GPS, deep links, refresh | Reviewed; existing live Home path assessed |
| `platform-extras.md` | Languages, GeoJSON map, FCM | Reviewed; languages and FCM compatibility fixes made below |
| `visibility-rules.md` | Server-driven button and section visibility | Reviewed; remaining flags mapped below |

Add later files with their coverage and review status. Keep unrelated backend or web-only material out of the Flutter implementation record; do not delete source documents.

## Reviewed: `accounts-businesses.md` (2026-11-17)

**Contract:** Mobile signs in as one `User(type=client)`. That user may have one optional `BusinessProfile`; a personal seller uses `public_id` without a live business. Business discovery and reviews are public. `follow.*`, `review_state`, `contact.*`, `verified`, and `campaign_badge` control the business detail UI. Seller contact uses a reel's seller context; no mobile `GET /sellers/{id}` exists. Business and seller portals expose dashboard/leads/reels; only business portal has analytics. Chat lead terminal actions are `won|lost|spam`, with `actions.*` from the server.

**Current Flutter:** `UserModel` already parses `has_business_profile`, `public_id`, preferences, and avatar. Home can show business cards and route into `SellerProfileScreen`; that screen contains category-based demo services, reels, ratings, and a local follow toggle. `LeadsScreen` and `MyReelsScreen` use `MerchantDemoCubit`, not portal responses. The profile screen does not currently distinguish the business detail contract from the seller C2C contract, and its review form is a local demo flow.

**Action/limit:** Keep the established mock pages. Do not send fake `GET /sellers/{id}` or invent multi-business support. Integrate business detail, following, reviews, and portal response models after confirming actual payloads. A live profile now receives its `phone_url` route argument and does not show the Call action when it lacks a number. Business/seller identity and deep-link routing still need a typed adapter before real contact is fully reliable.

## Reviewed: `contact-and-chat.md` (2026-11-17)

**Contract:** Phone and Chat are separate leads by reel/business/seller context. Phone `409` with duplicate data is a valid call path. Chat starts with a required 1–2000 character message and returns a chat `reference`; `is_open` controls the composer, and server `terminal_actions` controls owner close actions. Buyer phone numbers are not part of the chat counterparty. WebSocket/Reverb and `/read` keep open chats current; FCM handles background alerts.

**Current Flutter:** `LeadChatApi` has reel/business/seller contact and chat endpoints, inbox, messages, read, and status. `LeadContactCoordinator` gates protected contact behind Login and resumes Phone/Chat. `ChatScreen` uses `is_open` and `terminal_actions`, loads messages over REST, and refreshes on foreground push; no Reverb subscription is present. The seller/business profile still contains local demo service requests.

**Implemented:** `LeadContactResult` now prefers the URL returned by the API, including a duplicate `409`, over a URL carried by an older UI card. The contact source for non-reel profile calls is now the documented `mobile` value. Live profiles without a number hide Call; demo profiles retain the demo number. **Remaining:** typed business versus seller target, real Reverb subscription, duplicate/closed/spam UX in every entry point, and portal lead actions from response data.

## Reviewed: `entitlements-billing.md` (2026-11-17)

**Contract:** Portal publish/sold/reply buttons come from `actions.*`; limits and general versus commercial reels are server decisions. `GET /business-portal/analytics` exposes `advanced` only when available. Subscription checkout, Boost, and Fawaterak do not have a ready mobile `/api/v1` contract.

**Current Flutter:** Plans, pricing, payment history, publish, My Reels, Leads, and reports screens exist as mock experiences. `MyReelsScreen` changes status locally; it does not fetch `actions.can_publish` or `actions.can_mark_sold`. The app also has a product/cart checkout flow; this is a separate existing feature, not evidence that subscription billing is available.

**Decision:** Preserve the mock experience and product checkout. Do not connect mock publish/sold/upgrade buttons to undocumented billing or creation endpoints. Before enabling live portal actions, parse response `actions`, distinguish reel kind, show server rejection messages, and refresh status/flags after success.

## Reviewed: `errors-and-empty.md` (2026-11-17)

**Contract:** Keep `message`, `errors`, and useful `data` on failure; treat protected `401`, capability `403`, missing `404`, duplicate Phone `409`, validation `422`, throttle `429`, and unavailable `503` separately. Empty successful data is not a network error. Keep old content on refresh failure; avoid immediate retry loops.

**Current Flutter:** `ApiEnvelope`/`ApiResponseParser` exist and Phone `409` is parsed in `LeadChatApi`. Auth method `403`/`503` behavior is implemented from the prior auth review. Home currently retains cached payload on load failure but has no dedicated first-load error/retry state. Explore, reels, and owner portal are mostly mock and cannot yet claim their API empty/error states are covered.

**Next:** Add per-screen loading/empty/error states when each real data source is wired, including structured `429` wait. Keep existing demo flows while doing so; no global error rewrite from this overview document alone.

## Reviewed: `feed.md` (2026-11-17)

**Contract:** `GET /feed` is public with optional Bearer, official tabs `for_you|following`, `cursor+cycle` pagination, optional `reel` start slug and shared Explore filters. Each item carries visibility, ownership, follow, like/save, contact, badge, and overlay CTA flags. Like/Save are protected POST toggles. Sold, own, and general reels suppress commercial contact; Flutter uses Phone and Chat only.

**Current Flutter:** `ReelsScreen` and most Explore reels use `ReelVideoItem` demo lists. `HomeDynamicSection` can construct a reel player from live Home section items, but it does not map the full Feed visibility contract. The player uses local Like/Save/Follow state and always shows its contact CTA; the full `/feed` fetch, `tabs`, cursor pagination, response counters, and pending protected actions are absent.

**Decision:** Preserve the current mobile player and demo reels. Build a typed Feed response/visibility adapter and connect it only with payload fixtures or live validation; do not replace its UI based on an approximate item description. Never interpret the existing local toggles as persisted backend actions.

## Reviewed: `filters-explore.md` (2026-11-17)

**Contract:** Public `/categories`, `/reels`, `/businesses`, and `/feed` share `locale`, `search`, `category`, `intent`, `near`, and dependent vehicle filters. Category slugs come from responses; make changes clear model/generation/trim. `near=1` is soft without GPS, while GPS headers must be a pair. API `price_min`/`price_max` and a primary `?city=` filter are not documented.

**Current Flutter:** `ExploreScreen` filters hard-coded business/reel examples locally, including make/model/year/generation/trim and an optional near toggle. Its filters are not sent to the documented discovery APIs. Product price filters elsewhere belong to the existing product flow and must not be removed or silently repurposed for API Explore.

**Next:** Introduce one query model for Explore/Feed when live list payloads arrive. Keep the current mobile filter UI, clear dependent vehicle selections, and give empty results a visible reset action. Do not send unsupported price ranges to `/reels`, `/businesses`, or `/feed`.

## Reviewed: `home-discovery.md` (2026-11-17)

**Contract:** Public `/home` returns active `sections[]` with `mobile_layout_contract`, version, type, display mode, and deep links. Unknown types are skipped; unknown display modes fall back safely. GPS is optional and paired. Pull-to-refresh and locale changes refetch Home.

**Current Flutter:** `HomeRemoteDataSource` already sends locale and paired GPS headers. `HomePayload` parses sections and the contract; `HomeDynamicSection` has a type/display-mode renderer and skips unsupported types. `HomeCubit` loads cached payload before fetching and preserves it on failure. Exact section item schemas and first-load error/empty UX still need validation. Legacy product fallback remains for a missing Home payload.

**Decision:** Retain existing Home rendering and fallback. Verify actual payload variants and link targets before changing section mapping; avoid a second fixed Home catalog.

## Reviewed: `platform-extras.md` (2026-11-17)

**Contract:** Public `/languages` can return a `data` list of `{code,name,is_default,is_rtl}`. `/map/branches` is GeoJSON rather than the regular envelope. FCM status controls permission/registration; push token body uses `token`, optional platform/device/version, and DELETE uses token.

**Current Flutter:** Bootstrap fetched languages but only parsed `data.languages`; it now accepts the documented list as well and retains the nested format. Localization strings are currently implemented for Arabic and English, so loading another backend language does not yet imply full app translation support. `RoadikMapScreen` still uses local place data; it has no GeoJSON data source. FCM already registers/unregisters tokens, but previously ignored `fcm_enabled=false`; it now checks this before permission and registration, retaining prior behavior for older responses without the flag.

**Next:** Add a separate GeoJSON adapter for Map, and decide supported locale fallback when the server advertises languages without local translations. Confirm actual push payload and notification preferences.

## Reviewed: `visibility-rules.md` (2026-11-17)

**Contract:** A server flag wins over local guesses for reel Phone/Chat/Follow/badges, business Follow/review/verified, chat composer/terminal actions, Home sections, portal buttons, auth methods, and push availability.

**Current Flutter:** Home unknown sections are skipped; chat `is_open`/`terminal_actions` and auth email/WhatsApp availability are already used. Live reel contact, Follow and Like/Save presentation, business Follow/review, and portal publish/sold controls still use local/mock assumptions. The player shows a verified badge by default rather than reading `verified` on every live reel.

**Decision:** Keep demo visual controls in demo mode; move live controls to payload-backed fields as each surface is connected. Do not hide or delete existing mobile features merely because a response attribute has a different name. Map the attribute to the same user intent, then test both flag states.

**Verification after this batch (2026-11-17):** Six focused tests for contact, FCM status, and languages passed. The complete Flutter suite finished with 28 passing and 9 failing tests in Chat/Reels/Widgets. These failures still need separate triage; no live API behavior was claimed from the local tests. The detailed day log is [`ROADIK_API_REVIEW_2026-11-17.md`](ROADIK_API_REVIEW_2026-11-17.md).

## Home vehicle makes picker — 2026-12-06

Home's vehicle-makes “See All” now opens the existing custom sheet above Home, with a searchable grid loaded from `GET /vehicle/makes`. A selection closes the sheet and opens Explore with the canonical make slug, vehicle intent and reels focus. Explore's make dropdown remains text only. Home's current response contains 12 featured makes with images, while the catalog returns 70 makes without image fields; no section pagination fields or documented next-page endpoint were observed. No backend or dependency changes were needed. See [implementation and QA](ROADIK_HOME_VEHICLE_MAKES_2026-12-06.md) and [captured public contracts](roadik_api_contract/home_vehicle_makes_2026-12-06.json).

## Chat location sharing — 2026-12-06

Current GPS locations are prepared as Google Maps URLs in an explicit chat draft. Incoming Google Maps links use Android share intents and an iOS Share Extension, with conversation selection and confirmation before sending. Existing `GET /chats` and `POST /chats/{reference}/messages` carry the feature; no new backend location payload is introduced. Google Maps owns live-sharing updates and stopping. iOS sharing uses a shared Keychain session and requires App Group/signing setup on Mac. See [implementation, platform setup and QA limits](ROADIK_CHAT_LOCATION_SHARING_2026-12-06.md).

**2026-12-07 fixes:** self-chat prevention by authenticated seller identity, actionable server errors, a labeled location control, a refined recipient picker, and Android task reuse with direct draft return to the initiating open thread. No message is sent automatically. See [fix report and verification limits](ROADIK_CHAT_LOCATION_FIXES_2026-12-07.md).
