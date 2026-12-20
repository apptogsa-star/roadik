# Roadik — Home Slider Navigation & Deep Link Contract

وثيقة الاتفاق (Contract) بين **Backend** و**Mobile App** لتوجيه النقرات (Navigation) في سلايدر الصفحة الرئيسية.

---

## 1. بنية عنصر السلايدر (Slider Item Schema)

كل عنصر في قائمة السلايدر (`items[]`) يُعيد الحقول التالية الخاصة بالتوجيه:

```json
{
  "id": 12,
  "title": "اعرض عربيتك للبيع",
  "subtitle": "انشر إعلانك في دقائق واوصل لآلاف المشترين",
  "mobile_image": "https://cdn.goroadik.com/banners/sell-your-car.webp",
  "deep_link": {
    "type": "screen",
    "screen": "reel_publish",
    "params": {
      "kind": "commercial"
    }
  },
  "link": null
}
```

### قواعد الأولوية والسلوك
1. **`deep_link`** (تنقل داخل التطبيق): يُنفَّذ أولاً إذا كان موجوداً وكانت `type == "screen"`.
2. **`link`** (رابط خارجي): يُنفَّذ إذا كان `deep_link == null` (أو كـ fallback لنسخ التطبيق الأقدم التي لا تدعم `screen` جديد)، بشرط أن تكون `type == "url"` ورابط `http` أو `https`.
3. **بانر عرض فقط (بدون نقر)**: يُرسَل `"deep_link": null` و `"link": null`.

---

## 2. جدول مفاتيح الشاشات (`screen`) والـ `params`

| `screen` Key | الوجهة في التطبيق | `params` المطلوبة / الاختيارية | يتطلب تسجيل دخول؟ |
| :--- | :--- | :--- | :---: |
| **`reel_publish`** | إنشاء ريل جديد (مثل: اعرض عربيتك للبيع) | `kind`: `"commercial"` (بيع سيارة) \| `"service"` (خدمة) \| `"general"` (عام) — الافتراضي `"general"` | نعم |
| **`business`** | صفحة نشاط تجاري (معرض / ورشة / مركز خدمة) | `slug` *(مطلوب، مثال: `"auto-care"`)* — أو `public_id` / `id` | لا |
| **`feed`** | شاشة الريلز أو فتح ريل معين مباشرة | `reel` *(اختياري — slug الريل)* | لا |
| **`explore`** | صفحة الاستكشاف مع فلاتر جاهزة | `focus`: `"all"` \| `"businesses"` \| `"reels"`<br>`category` *(اختياري — slug القسم)*<br>`make` *(اختياري — slug الماركة)* | لا |
| **`map`** | شاشة الخريطة | `category` *(اختياري — slug القسم)* | لا |
| **`create_business`** | إنشاء نشاط تجاري (تسجيل معرض أو ورشة) | `{}` | نعم |
| **`plans`** | الباقات والاشتراكات (أو ترويج ريل) | `reel_id` *(اختياري — يفتح تبويب ترويج الريل مباشرة)* | نعم |
| **`add_request`** | شاشة إضافة طلب / خدمة | `{}` | لا |
| **`seller`** | صفحة بائع فردي | `public_id` *(مطلوب)*، `name` *(اختياري)* | لا |
| **`search`** | شاشة البحث | `q` *(اختياري — كلمة بحث مبدئية)* | لا |
| **`support`** | مركز الدعم الفني | `{}` | لا |
| **`chat`** | محادثة معينة | `reference` *(مطلوب)* | نعم |
| **`portal_lead`** | لوحة تحكم التاجر — العملاء والطلبات (Leads) | `lead_id` أو `reference` *(اختياري)* | نعم |
| **`portal_reel`** | لوحة تحكم التاجر — إدارة الريلز الخاصة بي | `{}` | نعم |

---

## 3. أمثلة JSON لكل سيناريو

### 1) بانر «اعرض عربيتك للبيع» (إنشاء ريل بيع سيارة)
```json
"deep_link": {
  "type": "screen",
  "screen": "reel_publish",
  "params": {
    "kind": "commercial"
  }
},
"link": null
```

### 2) بانر «انشر خدمتك» (إنشاء ريل خدمة)
```json
"deep_link": {
  "type": "screen",
  "screen": "reel_publish",
  "params": {
    "kind": "service"
  }
},
"link": null
```

### 3) بانر نشاط تجاري معين (معرض / ورشة)
```json
"deep_link": {
  "type": "screen",
  "screen": "business",
  "params": {
    "slug": "auto-care-cairo"
  }
},
"link": null
```

### 4) بانر يفتح ريل معين
```json
"deep_link": {
  "type": "screen",
  "screen": "feed",
  "params": {
    "reel": "mercedes-c180-2024-offer"
  }
},
"link": null
```

### 5) بانر قسم معين في الاستكشاف (مثال: مراكز الصيانة أو السيارات)
```json
"deep_link": {
  "type": "screen",
  "screen": "explore",
  "params": {
    "focus": "businesses",
    "category": "maintenance-repair"
  }
},
"link": null
```

### 6) بانر «سجّل نشاطك التجاري على روديك»
```json
"deep_link": {
  "type": "screen",
  "screen": "create_business",
  "params": {}
},
"link": null
```

### 7) بانر عروض الباقات والاشتراكات
```json
"deep_link": {
  "type": "screen",
  "screen": "plans",
  "params": {}
},
"link": null
```

### 8) بانر الخريطة (مثال: أقرب خدمة إنقاذ طريق)
```json
"deep_link": {
  "type": "screen",
  "screen": "map",
  "params": {
    "category": "roadside-assistance"
  }
},
"link": null
```

### 9) بانر رابط خارجي (موقع / واتساب / حملة خارجية)
```json
"deep_link": null,
"link": {
  "type": "url",
  "url": "https://www.goroadik.com/campaigns/summer"
}
```

### 10) بانر للعرض فقط (غير قابل للنقر)
```json
"deep_link": null,
"link": null
```

---

## 4. ملاحظات التكامل

- **الشاشات التي تتطلب تسجيل دخول**: إذا كان المستخدم غير مسجل دخول (`Guest`)، يتولى التطبيق تحويله تلقائياً إلى شاشة تسجيل الدخول دون الحاجة لتدخل من الـ Backend.
- **التوافق المستقبلي (Forward Compatibility)**: إذا أُضيف `screen` جديد مستقبلاً ولم يكن مدعوماً في نسخة تطبيق أقدم، يتجاهل التطبيق النقرة بأمان (أو يفتح `link.url` إن وُجد).
- **توصية للوحة التحكم (Admin Panel)**: يُفضَّل اختيار `screen` من قائمة ثابتة (Enum / Dropdown) مع حقول ديناميكية للـ `params` (مثل اختيار النشاط التجاري أو الريل أو القسم) لتفادي الأخطاء الإملائية في الـ keys.
