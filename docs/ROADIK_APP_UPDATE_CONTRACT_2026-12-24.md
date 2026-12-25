# Roadik — Mobile App Update & Force Update Contract

Backend ↔ Mobile contract for controlling mobile app updates (up-to-date, optional update banner, and mandatory force update) independently per platform.

---

## 1. Endpoint & Payload Location

Return the **`app_update`** object inside **`data`** on:
- **`GET /api/v1/home`** *(primary endpoint)*
- **`GET /api/v1/settings`** *(optional fallback supported by the app)*

```json
{
  "status": true,
  "message": "Home payload fetched successfully.",
  "data": {
    "schema_version": 3,
    "app_update": {
      "android": {
        "min_supported_build": 4,
        "latest_build": 5,
        "latest_version": "1.0.1",
        "store_url": "https://play.google.com/store/apps/details?id=com.goroadik.app",
        "message_ar": "يتوفر تحديث جديد يتضمن تحسينات مهمة في الأداء.",
        "message_en": "A new update is available with important performance improvements."
      },
      "ios": {
        "min_supported_build": 4,
        "latest_build": 4,
        "latest_version": "1.0.0",
        "store_url": null,
        "message_ar": null,
        "message_en": null
      }
    },
    "sections": [ ]
  }
}
```

---

## 2. Fields Schema

`app_update` contains two strictly isolated platform objects (`android` and `ios`) so one platform never affects the other:

| Field | Type | Required | Description & Mobile App Behavior |
| :--- | :---: | :---: | :--- |
| **`min_supported_build`** | `int` | No | Minimum allowed build number (`buildNumber`). Any installed build **below** this triggers a non-dismissible **Force Update** dialog. |
| **`latest_build`** | `int` | No | Latest build number published on the store. Any installed build **below** this (while `>= min_supported_build`) triggers an **Optional Update** banner. |
| **`latest_version`** | `string` | No | Display version label shown to the user (e.g., `"1.0.1"` renders as `v1.0.1`). |
| **`store_url`** | `string\|null` | Conditional | Valid `http`/`https` store listing URL.<br>• **Android**: Optional — defaults to `https://play.google.com/store/apps/details?id=com.goroadik.app` if omitted or `null`.<br>• **iOS**: **Required** to trigger any update UI (if `null` or invalid, the app stays unlocked and skips update prompts). |
| **`message_ar`** | `string\|null` | No | Custom Arabic message shown when locale is `ar` (falls back to `message_en` or built-in default copy). |
| **`message_en`** | `string\|null` | No | Custom English message shown when locale is `en` (falls back to `message_ar` or built-in default copy). |

---

## 3. Update Evaluation Modes (3 States)

The mobile app compares its installed `buildNumber` (currently **`4`** for `1.0.0+4`) against the server config:

### 1) `upToDate` — No Update Prompt
* **Condition:** `currentBuild >= latest_build` (or not set) and `currentBuild >= min_supported_build`.
* **Behavior:** Nothing is shown to the user.
* **Fail-Open:** If `app_update` is missing, malformed, or lacks a valid `store_url`, the app runs normally without blocking the user.

### 2) `optionalAvailable` — Optional Update (Top Banner)
* **Condition:** `currentBuild < latest_build` and `currentBuild >= min_supported_build` (or `min_supported_build` is omitted).
* **Behavior:**
  * Displays a non-blocking top banner in `MainScreen` with the message, an **Update** CTA button, and a **dismiss (`×`)** button.
  * Dismissing hides the banner for **24 hours** for that `latest_build`.
  * If a newer `latest_build` is returned later, the banner appears immediately without waiting 24 hours.

### 3) `forceRequired` — Force Update (Blocking Dialog)
* **Condition:** `min_supported_build != null` and `currentBuild < min_supported_build`.
* **Behavior:**
  * Displays a full non-dismissible dialog (`PopScope(canPop: false)` and `barrierDismissible: false`).
  * Never suppressed by the 24-hour dismiss cooldown and cannot be skipped or backed out of.
  * Provides a single **Update Now** button that opens `store_url`.

---

## 4. Quick Backend Examples (Current App Build = `4`)

### A) Up to Date (Safe Default)
```json
"android": {
  "min_supported_build": 4,
  "latest_build": 4,
  "latest_version": "1.0.0",
  "store_url": "https://play.google.com/store/apps/details?id=com.goroadik.app",
  "message_ar": null,
  "message_en": null
}
```

### B) Optional Update Available (Build `5` live, Build `4` still supported)
```json
"android": {
  "min_supported_build": 4,
  "latest_build": 5,
  "latest_version": "1.0.1",
  "store_url": "https://play.google.com/store/apps/details?id=com.goroadik.app",
  "message_ar": "إصدار جديد متاح من روديك بمزايا وتحسينات إضافية.",
  "message_en": "A new version of Roadik is available with improvements."
}
```

### C) Force Update Required (Block Builds `< 5`)
```json
"android": {
  "min_supported_build": 5,
  "latest_build": 5,
  "latest_version": "1.0.1",
  "store_url": "https://play.google.com/store/apps/details?id=com.goroadik.app",
  "message_ar": "هذا الإصدار لم يعد مدعوماً، يرجى التحديث للمتابعة.",
  "message_en": "This version is no longer supported. Please update to continue."
}
```

---

## 5. Full `GET /api/v1/home` Response Example (with `app_update`)

Full production `GET /api/v1/home` response envelope showing where `app_update` sits inside `data`:

```json
{
  "status": true,
  "message": "Home payload fetched successfully.",
  "data": {
    "schema_version": 3,
    "billing": {
      "enabled": true,
      "test_mode": false,
      "currency": "EGP",
      "pay_in_app_ios": false,
      "pay_in_app_android": false,
      "pay_web_url": "https://www.goroadik.com/dashboard/billing/plans"
    },
    "app_update": {
      "android": {
        "min_supported_build": 4,
        "latest_build": 5,
        "latest_version": "1.0.1",
        "store_url": "https://play.google.com/store/apps/details?id=com.goroadik.app",
        "message_ar": "يتوفر تحديث جديد يتضمن تحسينات مهمة في الأداء.",
        "message_en": "A new update is available with important performance improvements."
      },
      "ios": {
        "min_supported_build": 4,
        "latest_build": 4,
        "latest_version": "1.0.0",
        "store_url": null,
        "message_ar": null,
        "message_en": null
      }
    },
    "mobile_layout": {
      "schema_version": 3,
      "sections": [
        {
          "id": "c93060b4-bf36-4906-bb7c-f58d40ad7b3d",
          "type": "slider",
          "title": "",
          "subtitle": "",
          "view_all_label": "",
          "display_mode": "carousel",
          "key": "home",
          "data": {
            "items": [
              {
                "id": 3,
                "title": "",
                "subtitle": "",
                "button_text": "",
                "button_url": "https://www.goroadik.com/dashboard/reels/create",
                "link": {
                  "type": "url",
                  "url": "https://www.goroadik.com/dashboard/reels/create"
                },
                "deep_link": {
                  "type": "screen",
                  "screen": "reel_create",
                  "params": []
                },
                "image": "https://www.goroadik.com/storage/media-library/library/2026/12/whatsapp-image-1448-07-01-at-233502-2-7955cbcc.jpg",
                "mobile_image": "https://www.goroadik.com/storage/media-library/library/2026/12/whatsapp-image-1448-07-01-at-233502-2-7955cbcc.jpg"
              }
            ]
          }
        },
        {
          "id": "eadbba16-26b8-4eb8-862d-b2155ce0f05e",
          "type": "category_chips",
          "display_mode": "chips",
          "data": { "items": [ "... (categories)" ] }
        },
        {
          "id": "ccb3abf9-04f1-4d68-9de1-2a3575c35dab",
          "type": "vehicle_makes",
          "display_mode": "carousel",
          "data": { "items": [ "... (vehicle makes)" ] }
        },
        {
          "id": "806055c8-7a37-4475-b1b7-4365a3883ee7",
          "type": "reels_rail",
          "display_mode": "carousel",
          "data": { "items": [ "... (latest reels)" ] }
        },
        {
          "id": "0c5c47c9-f446-4bbd-ae7b-209784a84fce",
          "type": "sale_reels",
          "display_mode": "carousel",
          "data": { "items": [ "... (cars for sale)" ] }
        },
        {
          "id": "e9641a63-f24d-4c9b-a8af-55fd8e086cf0",
          "type": "featured_businesses",
          "display_mode": "carousel",
          "data": { "items": [ "... (featured businesses)" ] }
        },
        {
          "id": "89292179-a31a-4bad-9503-b61aedcfb158",
          "type": "nearby_businesses",
          "display_mode": "list",
          "data": { "items": [ "... (nearby businesses)" ] }
        }
      ]
    },
    "sections": [
      "... (same 7 sections array as mobile_layout.sections)"
    ],
    "mobile_layout_contract": {
      "schema_version": 3,
      "max_sections": 20,
      "section_types": [ "..." ],
      "display_modes": { "...": [] },
      "section_definitions": { "...": {} }
    }
  },
  "errors": null,
  "meta": {
    "locale": "en",
    "device_location_present": false
  }
}
```
