# Notifications — inbox + preferences

> روابط داخلية: [api-surface.md](api-surface.md) · [platform-extras.md](platform-extras.md) · [support.md](support.md) · [contact-and-chat.md](contact-and-chat.md) · [auth-session.md](auth-session.md)

صندوق إشعارات داخل التطبيق + تفضيلات القنوات. تسجيل FCM منفصل في [platform-extras.md](platform-extras.md).

---

## 1) Inbox

| Method | Path | ملاحظة |
|--------|------|--------|
| `GET` | `/notifications` | `?filter=` · `?per_page=` (1…50) |
| `GET` | `/notifications/unread-count` | بادج سريع |
| `POST` | `/notifications/{id}/read` | عنصر واحد |
| `POST` | `/notifications/read-all` | الكل |

كلها Sanctum. إن جدول الإشعارات غير جاهز → `503` (ما عدا unread-count يعيد `available: false`).

### فلاتر

`all` · `unread` · `leads` · `billing` · `activity` · `support`

التسميات في `meta.filters`. العدد غير المقروء في `meta.unread_count`.

### عنصر

| حقل | استخدام |
|-----|---------|
| `id` | UUID — مسار `/read` |
| `notification_type` | مفتاح تعريفي (مثل `lead_received`) |
| `title` / `body` | عرض القائمة |
| `read_at` | null = غير مقروء |
| `deep_link` | تنقّل داخل التطبيق |
| `data` | حقول إضافية (`lead_reference`, `ticket_reference`, …) |

```text
Tap item → POST /notifications/{id}/read → Navigate(deep_link)
Realtime (اختياري): private-users.{userId} + event NotificationCreated
```

Auth البث: `POST /broadcasting/auth` (موجود).

---

## 2) Deep links الشائعة

| مصدر | screen تقريبي |
|------|----------------|
| Support ticket | `support_ticket` + `reference` (أو `support` بدون مرجع) |
| Lead `channel=chat` | `chat` + `reference` |
| Lead أخرى | `portal_lead` + `reference` |
| Billing / boost | `billing_subscription` |
| Verification | `business_verification` |
| افتراضي | `notifications` |

تجاهل `data.url` الويب في الموبايل — اعتمد `deep_link`.

---

## 3) Preferences

```http
GET /notification-preferences
PUT /notification-preferences
```

### جسم PUT (كل الحقول مطلوبة)

```json
{
  "notify_leads_in_app": true,
  "notify_leads_email": true,
  "notify_leads_whatsapp": false,
  "notify_leads_live_alert": true,
  "notify_leads_push": true,
  "notify_billing_in_app": true,
  "notify_billing_email": true,
  "notify_billing_whatsapp": true
}
```

السيرفر يفرض: بدون email → قنوات البريد تُطفأ · بدون phone → واتساب يُطفأ.

### رد GET/PUT

| مفتاح | معنى |
|-------|------|
| `preferences` | القيم الحالية |
| `capabilities.has_email` / `has_phone` | إظهار/تعطيل مفاتيح |
| `capabilities.fcm_enabled` | هل FCM مُعدّ على السيرفر |
| `capabilities.push_enabled_for_user` | `notify_leads_push` |
| `capabilities.whatsapp_*_available` | بوابة واتساب للمنصة |
| `categories` | عناوين أقسام الواجهة |

عند إطفاء `notify_leads_push`: اشتراكات **Web Push** تُزال. توكنات FCM تبقى حتى `DELETE /push/tokens`.

---

## Checklist

- [ ] بادج من `/unread-count` أو `meta.unread_count`  
- [ ] فتح عنصر يمرّ بـ `/read` ثم deep link  
- [ ] شاشة التفضيلات تحترم `capabilities`  
- [ ] FCM registration منفصل عن تفضيل `notify_leads_push`  
