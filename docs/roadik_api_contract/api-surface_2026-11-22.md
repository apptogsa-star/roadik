# API surface — `/api/v1` quick reference

> **Purpose:** جدول Method / Path / Auth فقط — بدون سيناريوهات.  
> **سلوك الاستخدام:** انظر باقي ملفات هذا المجلد.  
> **Base:** `/api/v1`  
> **Auth:** `—` = عام · `Sanctum` = `Authorization: Bearer {token}`  
> **GPS:** مسارات عليها `device.location` تقبل `X-Device-Lat` + `X-Device-Lng` معاً (اختياري)  
> **قاعدة:** لا تخترع مسارات من أسماء شاشات — استخدم الجدول أدناه ثم القسم التفصيلي.

---

## أسماء شائعة → المسار الفعلي

| إن قيل… | استخدم |
|---------|--------|
| Get my reels | `GET /seller-portal/reels` أو `GET /business-portal/reels` (`?status=` · `?type=`) — ليس `GET /reels` العام |
| Change reel status | `POST …/reels/{reel}/publish` و `POST …/reels/{reel}/sold` فقط · حذف ريل: `DELETE /reels/{reel}` |
| Subscription usage | حقل `usage` داخل `GET /billing/subscription` — لا مسار منفصل |
| Join provider / متابعة مزوّد | `POST /follows` (+ `DELETE` / `GET /following`) |
| فتح نشاط تجاري | `POST /business-portal/profile` ثم `POST /business-portal/publish` عند الجاهزية |
| Leads actions | تحت `/seller-portal/leads` أو `/business-portal/leads`: list · show · `PATCH` status · messages · read · فلاتر `status`/`channel`/`entry_point`/`reel_id` |
| Chat filters | `GET /chats?role=buyer\|owner` فقط |
| Map | `GET /map/branches` (GeoJSON) — [platform-extras.md](platform-extras.md) |

---

## Auth

| Method | Path | Auth | Throttle / ملاحظات | سيناريو |
|--------|------|------|---------------------|---------|
| `POST` | `/auth/request-otp` | — | `auth-otp` | [auth-session.md](auth-session.md) |
| `POST` | `/auth/verify-otp` | — | `auth-verify` | [auth-session.md](auth-session.md) |
| `POST` | `/auth/request-phone-otp` | — | `auth-otp` · WhatsApp فقط | [auth-session.md](auth-session.md) |
| `POST` | `/auth/verify-phone-otp` | — | `auth-verify` | [auth-session.md](auth-session.md) |
| `POST` | `/auth/google` | — | `auth-verify` · ID token | [auth-session.md](auth-session.md) |
| `GET` | `/auth/me` | Sanctum | — | [auth-session.md](auth-session.md) |
| `POST` | `/auth/logout` | Sanctum | توكن الجهاز الحالي | [auth-session.md](auth-session.md) |

---

## Profile

| Method | Path | Auth | ملاحظات | سيناريو |
|--------|------|------|---------|---------|
| `GET` | `/profile` | Sanctum | — | [auth-session.md](auth-session.md) |
| `PUT` | `/profile` | Sanctum | — | [auth-session.md](auth-session.md) |
| `POST` | `/profile/avatar` | Sanctum | multipart | [auth-session.md](auth-session.md) |
| `DELETE` | `/profile/avatar` | Sanctum | — | [auth-session.md](auth-session.md) |

---

## Platform

| Method | Path | Auth | ملاحظات | سيناريو |
|--------|------|------|---------|---------|
| `GET` | `/languages` | — | قائمة locales | [platform-extras.md](platform-extras.md) |
| `GET` | `/home` | — | GPS اختياري | [home-discovery.md](home-discovery.md) |
| `GET` | `/map/branches` | — | GeoJSON · throttle · GPS | [platform-extras.md](platform-extras.md) |

---

## Discovery (قراءة)

| Method | Path | Auth | ملاحظات | سيناريو |
|--------|------|------|---------|---------|
| `GET` | `/categories` | — | — | [filters-explore.md](filters-explore.md) |
| `GET` | `/categories/{slug}` | — | — | [filters-explore.md](filters-explore.md) |
| `GET` | `/businesses` | — | GPS · فلاتر | [filters-explore.md](filters-explore.md) |
| `GET` | `/businesses/{business}` | — | GPS middleware group | [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/businesses/{business}/reviews` | — | قراءة عامة | [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/sellers/{seller}` | — | `public_id` · قد يعيد `redirect` لنشاط | [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/reels` | — | GPS · فلاتر | [filters-explore.md](filters-explore.md) |
| `GET` | `/reels/{reel}` | — | id أو slug · منشور فقط | [feed.md](feed.md) |
| `GET` | `/feed` | — | GPS · cursor · اختياري `seller` / `business` | [feed.md](feed.md) |

---

## Vehicle catalog

| Method | Path | Auth | ملاحظات | سيناريو |
|--------|------|------|---------|---------|
| `GET` | `/vehicle/makes` | — | — | [reel-crud.md](reel-crud.md) |
| `GET` | `/vehicle/models` | — | `make` / `make_id` | [reel-crud.md](reel-crud.md) |
| `GET` | `/vehicle/generations` | — | `model_id` | [reel-crud.md](reel-crud.md) |
| `GET` | `/vehicle/trims` | — | `generation_id` | [reel-crud.md](reel-crud.md) |
| `GET` | `/vehicle/years` | — | `generation_id` أو `model_id` | [reel-crud.md](reel-crud.md) |
| `GET` | `/vehicle/mileage-bands` | — | — | [reel-crud.md](reel-crud.md) |

---

## Reel authoring (P1 ✅)

| Method | Path | Auth | Throttle / ملاحظات | سيناريو |
|--------|------|------|---------------------|---------|
| `POST` | `/reels/media/upload-chunk` | Sanctum | `reel-media` | [reel-crud.md](reel-crud.md) |
| `POST` | `/reels/media/merge` | Sanctum | `reel-media` | [reel-crud.md](reel-crud.md) |
| `DELETE` | `/reels/media` | Sanctum | `reel-media` | [reel-crud.md](reel-crud.md) |
| `POST` | `/reels` | Sanctum | `reel-media` · مسودة | [reel-crud.md](reel-crud.md) |
| `POST` | `/reels/drafts/from-video` | Sanctum | `reel-media` · staging | [reel-crud.md](reel-crud.md) |
| `GET` | `/reels/{reel}/manage` | Sanctum | تعديل مالك (يشمل draft) | [reel-crud.md](reel-crud.md) |
| `PUT` | `/reels/{reel}` | Sanctum | — | [reel-crud.md](reel-crud.md) |
| `DELETE` | `/reels/{reel}` | Sanctum | — | [reel-crud.md](reel-crud.md) |

---

## Engagement & social

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `GET` | `/saved-reels` | Sanctum | — | [saved-reels.md](saved-reels.md) |
| `POST` | `/reels/{reel}/like` | Sanctum | — | [feed.md](feed.md) |
| `POST` | `/reels/{reel}/save` | Sanctum | — | [feed.md](feed.md) |
| `GET` | `/following` | Sanctum | — | [accounts-businesses.md](accounts-businesses.md) |
| `POST` | `/follows` | Sanctum | body: `type` + `id`\|`slug` | [accounts-businesses.md](accounts-businesses.md) |
| `DELETE` | `/follows` | Sanctum | نفس الجسم | [accounts-businesses.md](accounts-businesses.md) |
| `POST` | `/businesses/{business}/reviews` | Sanctum | `business-review` | [accounts-businesses.md](accounts-businesses.md) |

---

## Contact (Phone)

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `POST` | `/reels/{reel}/contact` | Sanctum | `reel-contact` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/businesses/{business}/contact` | Sanctum | `reel-contact` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/sellers/{seller}/contact` | Sanctum | `reel-contact` | [contact-and-chat.md](contact-and-chat.md) |

---

## Chat

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `POST` | `/reels/{reel}/chat` | Sanctum | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/businesses/{business}/chat` | Sanctum | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/sellers/{seller}/chat` | Sanctum | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `GET` | `/chats` | Sanctum | فلتر وحيد: `?role=buyer\|owner` | [contact-and-chat.md](contact-and-chat.md) |
| `GET` | `/chats/{reference}` | Sanctum | — | [contact-and-chat.md](contact-and-chat.md) |
| `GET` | `/chats/{reference}/messages` | Sanctum | — | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/chats/{reference}/messages` | Sanctum | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/chats/{reference}/read` | Sanctum | — | [contact-and-chat.md](contact-and-chat.md) |
| `PATCH` | `/chats/{reference}/status` | Sanctum | owner · `won\|lost\|spam` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/broadcasting/auth` | Sanctum | Reverb private channels | [contact-and-chat.md](contact-and-chat.md) |

---

## Push

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `GET` | `/push/status` | Sanctum | — | [platform-extras.md](platform-extras.md) |
| `POST` | `/push/tokens` | Sanctum | `push-token` | [platform-extras.md](platform-extras.md) |
| `DELETE` | `/push/tokens` | Sanctum | `push-token` | [platform-extras.md](platform-extras.md) |

---

## Notifications

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `GET` | `/notifications` | Sanctum | `?filter=` · paginated | [notifications.md](notifications.md) |
| `GET` | `/notifications/unread-count` | Sanctum | — | [notifications.md](notifications.md) |
| `POST` | `/notifications/{id}/read` | Sanctum | UUID | [notifications.md](notifications.md) |
| `POST` | `/notifications/read-all` | Sanctum | — | [notifications.md](notifications.md) |
| `GET` | `/notification-preferences` | Sanctum | — | [notifications.md](notifications.md) |
| `PUT` | `/notification-preferences` | Sanctum | — | [notifications.md](notifications.md) |

---

## Support

| Method | Path | Auth | Throttle | سيناريو |
|--------|------|------|----------|---------|
| `GET` | `/support/categories` | Sanctum | مواضيع + فلاتر حالة | [support.md](support.md) |
| `GET` | `/support/tickets` | Sanctum | `?status=` · `?category=` | [support.md](support.md) |
| `POST` | `/support/tickets` | Sanctum | `support-ticket` | [support.md](support.md) |
| `GET` | `/support/tickets/{ticket}` | Sanctum | `reference` | [support.md](support.md) |
| `POST` | `/support/tickets/{ticket}/replies` | Sanctum | `support-ticket` | [support.md](support.md) |

---

## Seller portal

Prefix: `/seller-portal` · كلها Sanctum.

| Method | Path | Throttle | سيناريو |
|--------|------|----------|---------|
| `GET` | `/seller-portal/dashboard` | — | [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/seller-portal/leads` | — | فلاتر: `status` · `channel` · `entry_point` · `reel_id` · [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/seller-portal/leads/{lead}` | — | [accounts-businesses.md](accounts-businesses.md) |
| `PATCH` | `/seller-portal/leads/{lead}` | — | حالة lead |
| `POST` | `/seller-portal/leads/{lead}/messages` | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/seller-portal/leads/{lead}/read` | — | — |
| `GET` | `/seller-portal/reels` | — | ريلز المالك · `?status=` · `?type=` · [entitlements-billing.md](entitlements-billing.md) |
| `POST` | `/seller-portal/reels/{reel}/publish` | — | نشر مسودة |
| `POST` | `/seller-portal/reels/{reel}/sold` | — | تعليم مباع |

---

## Business portal

Prefix: `/business-portal` · كلها Sanctum.

| Method | Path | Throttle | سيناريو |
|--------|------|----------|---------|
| `GET` | `/business-portal/dashboard` | — | [accounts-businesses.md](accounts-businesses.md) |
| `GET` | `/business-portal/analytics` | — | [portal-analytics.md](portal-analytics.md) · `advanced_available` / `gates` / `usage` |
| `GET` | `/business-portal/leads` | — | نفس فلاتر seller-portal leads |
| `GET` | `/business-portal/leads/{lead}` | — | [accounts-businesses.md](accounts-businesses.md) |
| `PATCH` | `/business-portal/leads/{lead}` | — | حالة lead |
| `POST` | `/business-portal/leads/{lead}/messages` | `chat-message` | [contact-and-chat.md](contact-and-chat.md) |
| `POST` | `/business-portal/leads/{lead}/read` | — | — |
| `GET` | `/business-portal/reels` | — | ريلز المالك · `?status=` · `?type=` |
| `POST` | `/business-portal/reels/{reel}/publish` | — | نشر مسودة |
| `POST` | `/business-portal/reels/{reel}/sold` | — | تعليم مباع |
| `GET` | `/business-portal/profile` | — | [business-write.md](business-write.md) |
| `POST` | `/business-portal/profile` | — | إنشاء نشاط واحد («انضم كمقدّم») |
| `PUT` | `/business-portal/profile` | — | تعديل |
| `POST` | `/business-portal/publish` | — | نشر الحضور |
| `GET` | `/business-portal/branches` | — | قائمة فروع |
| `POST` | `/business-portal/branches` | — | إنشاء فرع |
| `PUT` | `/business-portal/branches/{branch}` | — | تعديل فرع |
| `DELETE` | `/business-portal/branches/{branch}` | — | حذف فرع |
| `GET` | `/business-portal/geocode` | `business-geocode` | lat/lng أو suggestions |
| `GET` | `/business-portal/verification` | — | حالة التحقق |
| `POST` | `/business-portal/verification/submit` | — | إرسال للمراجعة |
| `POST` | `/business-portal/verification/documents/{documentType}` | `business-verification-upload` | slug |

---

## Billing (P3 ✅)

Prefix: `/billing` · كلها Sanctum.

| Method | Path | Throttle | سيناريو |
|--------|------|----------|---------|
| `GET` | `/billing/plans` | — | [billing.md](billing.md) |
| `GET` | `/billing/subscription` | — | اشتراك + **`usage`** · [billing.md](billing.md) |
| `GET` | `/billing/payments` | — | [billing.md](billing.md) |
| `POST` | `/billing/checkout/plans/{plan}` | `billing-checkout` | slug · اشتراك أو account boost |
| `GET` | `/billing/checkout/return` | — | مزامنة بعد الدفع |
| `GET` | `/billing/reels/{reel}/boost/plans` | — | [billing.md](billing.md) |
| `POST` | `/billing/reels/{reel}/boost/checkout/plans/{plan}` | `billing-checkout` | listing boost |

---

## خارج نطاق تطبيق Flutter

| Method | Path | سبب الاستبعاد |
|--------|------|----------------|
| `POST` | `/whatsapp/webhook` | Webhook خادم ← واتساب؛ ليس لعميل الموبايل |

أخطاء و empty: [errors-and-empty.md](errors-and-empty.md).
