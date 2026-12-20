# المطلوب من الباك إند — أصوات إشعارات Roadik

آخر مطابقة مع كود Flutter: **6 ديسمبر 2026**. هذه مواصفة الإرسال المطلوبة للتطبيق قبل أول نشر. الأمثلة توضيحية؛ لم يُختبر حفظ الحقل وإرسال FCM على الخادم الحي ضمن هذه المراجعة.

## 1. السلوك المطلوب

| النوع | إعداد الصوت | النتيجة عند وصول FCM |
|---|---|---|
| إشعارات التطبيق العادية | `notification_sound_enabled=true` | إشعار بصوت الإشعارات العادية |
| إشعارات التطبيق العادية | `notification_sound_enabled=false` | إشعار ظاهر بدون صوت |
| رسالة محادثة جديدة | مستقل عن إعداد الصوت العادي | صوت الرسائل؛ لا يوجد Switch مستقل له داخل التطبيق |

- القيمة الافتراضية لـ`notification_sound_enabled` هي **`true`** عند عدم وجود اختيار محفوظ.
- إيقاف الصوت العادي لا يلغي وصول الإشعار، ولا يكتم صوت الرسائل. تفضيلات السماح بإرسال الإشعارات تظل مستقلة.
- تشغيل الأصوات مرتبط بوصول FCM جديد. جلب قائمة الإشعارات أو الرسائل القديمة وفتح إشعار سبق وصوله لا يشغّل صوتًا.
- صوت Splash يعمل محليًا في التطبيق مع كل ظهور للشاشة؛ لا يحتاج إعدادًا أو إرسالًا من الباك إند.

## 2. تسجيل الجهاز وتحديد المنصة

التطبيق يرسل إلى **`POST /api/v1/push/tokens`**:

```json
{
  "token": "DEVICE_FCM_TOKEN",
  "platform": "android",
  "app_version": "APP_VERSION"
}
```

- يحفظ الخادم التوكن والمنصة مع ارتباط الجهاز بالحساب، ويحدّثها عند إعادة التسجيل. `app_version` حقل يرسله التطبيق عند توفره.
- قيمتا منصة الموبايل هما `android` و`ios`. قد يكون للحساب أكثر من توكن لأجهزة مختلفة؛ تحدد المنصة لكل توكن.
- التطبيق ينشئ قنوات Android. الخادم يختار القناة المناسبة في كل رسالة؛ تسجيل الجهاز لا يحتاج توكنًا منفصلًا لكل قناة.

## 3. حفظ إعداد صوت الإشعارات العادية

دعم الحقل **`notification_sound_enabled`** بنوع Boolean في:

- **`GET /api/v1/notification-preferences`**: إرجاع القيمة المحفوظة داخل `data.preferences`.
- **`PUT /api/v1/notification-preferences`**: قبول القيمة وحفظها وإرجاعها داخل `data.preferences`.

التطبيق يرسل الحقل مع مفاتيح التفضيلات الثمانية الموجودة. مثال طلب حفظ كامل؛ القيم الأخرى هنا توضيحية ويُحفظ اختيار المستخدم لكل منها:

```json
{
  "notify_leads_in_app": true,
  "notify_leads_email": true,
  "notify_leads_whatsapp": true,
  "notify_leads_live_alert": true,
  "notify_leads_push": true,
  "notify_billing_in_app": true,
  "notify_billing_email": true,
  "notify_billing_whatsapp": true,
  "notification_sound_enabled": false
}
```

موضع الحقل في الرد التالي، مع استمرار إرجاع بقية التفضيلات وحقول الرد الحالية:

```json
{
  "status": true,
  "data": {
    "preferences": {
      "notification_sound_enabled": false
    }
  }
}
```

- الخادم يختار صوت الإشعار العادي وفق القيمة المحفوظة عند الإرسال.
- يقرأ التطبيق `true` أو `false` الصريحة من الرد. غياب الحقل أو `null` يُبقي اختيار الجهاز السابق؛ إن لم يوجد اختيار يبدأ بـ`true`.
- الـSwitch يطبّق الاختيار محليًا فورًا. تطابق إشعارات الخلفية مع الاختيار يحتاج نجاح حفظه على الخادم واستخدامه في الإرسال.
- يدعم التطبيق أيضًا إرجاع الحقل مباشرة داخل `data` من **`GET /api/v1/push/status`** اختياريًا. إن أُرجع هناك، يُستخدم نفس الاختيار المحفوظ.
- `fcm_enabled` في `/push/status` يحدد توفر Push؛ أما `notification_sound_enabled` فيحدد صوت الإشعارات العادية.

## 4. اختيار قناة Android وصوت iOS

تستخدم أسماء القنوات والأصوات التالية كما هي:

| الحالة | `android.notification.channel_id` | `android.notification.sound` | `apns.payload.aps.sound` |
|---|---|---|---|
| عادي والصوت مفعّل | `roadik_general_v1` | `roadik_notification` | `roadik_notification.wav` |
| عادي والصوت مغلق | `roadik_general_silent_v1` | يُحذف | يُحذف |
| رسالة جديدة | `roadik_chat_v1` | `roadik_chat` | `roadik_chat.wav` |

ملفات الأصوات موجودة داخل التطبيق. Android يستخدم اسم المورد دون امتداد، وiOS يستخدم اسم الملف بامتداد `.wav`. تُرسل القناة المحددة صراحةً لكل حالة.

## 5. تمييز إشعارات الرسائل

لرسالة جديدة يُستخدم **`data.type=lead_message_received`** مع **`data.channel=chat`** ومرجع المحادثة **`data.lead_reference`**.

التطبيق يتعرف أيضًا على الأنواع التالية الموجودة في سياق الرسائل:

- `chat_message` أو `chat_message_received` داخل `type` أو `notification_type`.
- `lead_received` مع `channel=chat` لأول رسالة تنشئ Lead.
- `channel=chat` عند غياب النوع.

وجود `lead_reference` وحده لا يصنّف الحدث كرسالة؛ إشعارات الاتصال أو تغيير الحالة تستخدم التصنيف المناسب لحدثها. يُحافظ على بيانات وجهة فتح الإشعار الموجودة لكل نوع.

## 6. أمثلة إرسال FCM HTTP v1

الأمثلة أجسام طلب كاملة تحتوي `message`. قيم `token` والمراجع تُستبدل بالقيم الحقيقية، وقيم `message.data` تُرسل كنصوص.

### أ. رسالة جديدة — حتى لو كان صوت الإشعارات العادية مغلقًا

```json
{
  "message": {
    "token": "DEVICE_FCM_TOKEN",
    "notification": {"title": "رسالة جديدة", "body": "وصلتك رسالة جديدة"},
    "data": {
      "type": "lead_message_received",
      "channel": "chat",
      "lead_reference": "LED-EXAMPLE"
    },
    "android": {
      "priority": "HIGH",
      "notification": {
        "channel_id": "roadik_chat_v1",
        "sound": "roadik_chat"
      }
    },
    "apns": {
      "payload": {"aps": {"sound": "roadik_chat.wav"}}
    }
  }
}
```

### ب. إشعار عادي — الصوت مفعّل

```json
{
  "message": {
    "token": "DEVICE_FCM_TOKEN",
    "notification": {"title": "إعجاب جديد", "body": "أعجب مستخدم بالريل الخاص بك"},
    "data": {"type": "reel_liked"},
    "android": {
      "priority": "HIGH",
      "notification": {
        "channel_id": "roadik_general_v1",
        "sound": "roadik_notification"
      }
    },
    "apns": {
      "payload": {"aps": {"sound": "roadik_notification.wav"}}
    }
  }
}
```

### ج. إشعار عادي — الصوت مغلق

```json
{
  "message": {
    "token": "DEVICE_FCM_TOKEN",
    "notification": {"title": "إعجاب جديد", "body": "أعجب مستخدم بالريل الخاص بك"},
    "data": {"type": "reel_liked"},
    "android": {
      "priority": "HIGH",
      "notification": {"channel_id": "roadik_general_silent_v1"}
    },
    "apns": {
      "payload": {"aps": {}}
    }
  }
}
```

الأمثلة تحافظ على `notification` لعرض الإشعار في الخلفية، وتستخدم إعداد المنصة المناسبة للتوكن. في المقدمة يتولى التطبيق العرض المحلي وفصل الأصوات؛ وداخل المحادثة المفتوحة يشغّل صوت الرسالة دون Banner إضافي. إعدادات الإشعارات في نظام الهاتف تظل نافذة.
