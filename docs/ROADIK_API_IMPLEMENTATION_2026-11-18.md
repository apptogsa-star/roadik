# تنفيذ عقود Roadik API في Flutter — 18 نوفمبر 2026

> **تحديث لاحق:** وصلت عقود P1–P5 في 19 نوفمبر. راجع [تقرير 20 نوفمبر](ROADIK_API_UPDATE_2026-11-20.md) قبل استخدام قسم «العقود المفقودة» أدناه؛ حالة الكود المسجلة هنا تخص 18 نوفمبر فقط.

## الحكم السريع

ربطنا هذا اليوم **Feed، البحث في Explore، تفاصيل النشاط التجاري، فروع الخريطة، وتباطؤ OTP** بالعقود المتاحة، وصححنا ملاحة Home وحالات فشله. وفي دفعة 18 نوفمبر الثانية وصلنا قراءة وإجراءات **بوابات المالك، قائمة المتابعات، وتقليب تقييمات النشاط** كما هو موضح أدناه. بقي الدفع وإنشاء الريل بلا عقد موبايل كافٍ. وجود شاشة الموك لا يثبت حفظ بياناتها في الخادم. أبقينا تجارب الموك بمدخل معاينة واضح، ولم نحذف صفحات أو dependencies قائمة.

## تحديث الدفعة الثانية — بوابة المالك والمتابعات

| الشاشة أو المسار | ما تغير فعليًا | API | القيد الحالي |
|---|---|---|---|
| ريلاتي | الحساب المسجل يفتح قائمة المالك الحية مع تحميل/فراغ/خطأ/إعادة/مزيد. «نشر» يظهر فقط عند `actions.can_publish`، و«مباع» فقط عند `actions.can_mark_sold`؛ نجاح الإجراء يعيد تحميل القائمة. شاشة الديمو بقيت مدخلاً مستقلًا. | `GET /auth/me` لاختيار seller/business، `GET …/reels`، `POST …/reels/{id}/publish|sold` | نحتاج عينة رد مصادَق عليها لتثبيت أسماء حقول البطاقة؛ لم نضف Edit/Hide/Delete للحي لأن عقودها غير موجودة. |
| العملاء المحتملون | التبويب ومدخل الملف الشخصي يعرضان قائمة حية وتفاصيل الطلب. رد الشات من `actions.can_reply_chat`؛ الإغلاق من `terminal_actions` فقط، ولا يرسل التطبيق `contacted/negotiating` للشات. قراءة الطلب لا تمنع فتحه إذا فشل read receipt. Push `portal_lead` يفتح الطلب المقصود عند إمكانية إيجاده أو طلبه بمعرّفه. | `GET …/leads` و`/{id}`، `POST …/leads/{id}/read|messages`، `PATCH …/leads/{id}` | شكل `reference` في Push ومعرّف الـlead يحتاج fixture واختبارًا حيًا. رد الشات الذي يحمل reference يفتح شاشة Chat REST الموجودة. |
| التقارير | الحساب المسجل يقرأ dashboard؛ business يقرأ analytics. تعرض الواجهة المؤشرات المعروفة فقط، وتخفي `advanced` إن `advanced_available=false`. الديمو يظل منفصلًا. | `GET …/dashboard`، `GET /business-portal/analytics` | التقرير الكامل وحقول advanced تحتاج JSON موثقًا بأسماء/وحدات المؤشرات قبل عرضها للمستخدم؛ لا تُحسب مؤشرات من صفحة جزئية. |
| قائمة الأنشطة المتابَعة | زر جديد في الملف الشخصي للحساب المسجل يفتح قائمة حية مع تحميل/فراغ/خطأ/إعادة/مزيد، وتفتح البطاقة صفحة النشاط الحية. | `GET /following?per_page=12&page=N` | شكل عنصر القائمة المصادَق عليه يحتاج fixture؛ الرد غير المفهوم يظهر كخطأ بدلاً من قائمة فارغة. |
| تقييمات النشاط | عند وجود مراجعات أكثر من معاينة التفاصيل، زر «المزيد» يقرأ الصفحات الحية ويستبدل المعاينة بالصفحة الأولى ثم يضيف التالية. | `GET /businesses/{slug}/reviews?page=N` | يحتاج اختبار رد صفحات فعلي مع نشاط له تقييمات كافية. |

**معيار الصدق في العرض:** لم نختبر هذه المسارات بحساب مسجل على خادم Roadik في هذه الدفعة. اختبارات Dio تحقق المسارات والجسم والأعلام وصيغتين من pagination (`data: []` مع `meta`، و`data.data: []`). لو أعاد الخادم شكلًا مختلفًا، تظهر رسالة قابلة للإعادة بدل نجاح وهمي. `Reverb` لم يوصل لأن الملفات لا تتضمن WebSocket host/port/key أو payload الحدث، رغم أنها تذكر `broadcast_channel` و`ChatMessageCreated` و`POST /broadcasting/auth`؛ Chat REST وFCM foreground ما زالا قائمين.

مصدر العقود: ملفات `C:\Users\ONLine\Downloads\flutter-scenarios` التي سُجلت في [مراجعة 17 نوفمبر](ROADIK_API_REVIEW_2026-11-17.md). قرأنا ردودًا عامة حية من `/api/v1/feed`، `/reels`، `/businesses`، `/businesses/cairo-rent-a-car`، `/categories`، و`/map/branches` في 18 نوفمبر. لم نستخدم حسابًا مسجلًا ولم نرسل طلبًا يغيّر بيانات الخادم.

## 1. ماذا تغير في الشاشات والأزرار؟

| الشاشة | قبل التنفيذ | التنفيذ الحالي | API المستعمل | ما لم يكتمل |
|---|---|---|---|---|
| Reels/Feed | قائمة عينات ومشغل موبايل وتفاعلات محلية | القائمة الافتراضية حية؛ تبويبا «لك/المتابَعة»، حالة تحميل/فراغ/خطأ/إعادة، وبداية من slug محدد. الصور تعمل بلا مشغل فيديو، والصور المتعددة تمرير أفقي. الموك متاح بزر معاينة. | `GET /feed` | الخادم أعاد `has_more=true` مع `next_cursor=null` في العينة؛ يمنع التطبيق تكرار الصفحة، ولذلك لا يمكنه جلب التالي حتى يصحح الخادم العقد/الرد. |
| أزرار الريل | Call/Chat وLike/Save/Follow وشارة توثيق كانت قد تظهر محليًا | الريل المباع/العام/المملوك/غير القابل للتواصل يخفي CTA التواصل حسب flags؛ ريل المالك يخفي Like/Save كمشتري؛ Follow والتوثيق من flags؛ `overlay_cta_mode=link` يفتح بروفايل النشاط. رابط المشاركة من `share_url`. | `POST /reels/{slug}/like`، `POST /reels/{slug}/save`، `POST|DELETE /follows` | تعليقات الريل الحي لم يرد لها عقد API في الدفعة، فزر التعليقات التجريبي لا يظهر عليه. `report` ما زال واجهة معاينة غير موصولة. |
| الدخول بعد تفاعل على ريل | الزائر ينتقل للدخول | يحتفظ Like/Save/Follow بالنية، ويعيد المحاولة مرة واحدة بعد الدخول ثم يجدد Feed. | الطرق السابقة بعد Auth | لم ننفذ اختبار دخول حي أو حالة فشل المصادقة على جهاز. |
| Explore | نتائج أعمال وريلز وعينات ثابتة وفلاتر محلية | يبحث في نتائج حية؛ يرسل search/category/vehicle filters المدعومة فقط، يقرأ تصنيفات الأبناء من الخادم، يعرض تحميل/فراغ/خطأ/إعادة/مسح فلاتر، وزر المزيد من pagination. زر «بالقرب مني» يطلب إذن الموقع عند الضغط فقط ويرسل الإحداثيين معًا؛ مع رفض الإذن يبقى `near=1` ونتائج fallback بلا ادعاء مسافة دقيقة. الموك متاح للمعاينة. | `GET /reels`، `GET /businesses`، `GET /categories` | فلتر السعر غير موجود في عقد الاكتشاف. بعض خيارات الترتيب المحلية غير مدعومة على الخادم. يلزم اختبار إذن GPS على جهاز. |
| Home وروابط الأقسام | `/home` ديناميكي جزئيًا؛ روابط Feed/Map كانت تفتح تبويبًا غير مقصود، وفشل أول تحميل لا يظهر بوضوح | Feed يفتح تبويب الريلز مع slug، والخريطة تفتح تبويب الخريطة، والنشاط يفتح تفاصيله الحية. فشل أول تحميل يعرض الخطأ وإعادة المحاولة مع توضيح بيانات المعاينة؛ فشل التحديث يحتفظ بالأقسام المحملة ويعرض إعادة المحاولة. | `GET /home` الموجود من قبل | نحتاج عينات لكل section وpush payload واختبار ملاحة على جهاز. |
| تفاصيل النشاط | نفس شاشة البائع تعرض خدمات وتقييمات ديمو حتى عند فتح بطاقة حية | بطاقة نشاط حي تفتح صفحة مستقلة تقرأ الاسم والوصف والغلاف والفروع والريلز والتقييمات من الخادم؛ Call فقط برقم، Follow حسب `follow.*`، وكتابة تقييم فقط عند `review_state.can_submit`. متابعة الزائر تُستأنف مرة واحدة بعد الدخول وتُحدث الصفحة. بطاقة Home الحية تمرر slug وتفتح هذه الصفحة. | `GET /businesses/{slug}`، `POST /businesses/{slug}/reviews`، Follow، Phone/Chat الموجودة | لا ردود فعلية لاختبار إرسال تقييم/Follow من حساب على جهاز. |
| البائع الشخصي C2C | نفس شاشة ديمو النشاط كانت تعرض خدمات وتقييمات وعدادات مفترضة للبائع الحي وتستخدم هدف Business للتواصل | مسار C2C الحي يفتح صفحة موبايل مختصرة بالمعلومات التي جاءت من الرابط فقط؛ Chat وPhone يذهبان إلى هدف Seller عبر `public_id`، وCall لا يظهر بلا `phone_url`. شاشات الديمو القديمة بقيت كما هي. | `POST /sellers/{id}/chat` و`/contact` عبر `LeadContactCoordinator` | لا يوجد `GET /sellers/{id}`؛ لذلك لا تُعرض خدمات أو تقييمات أو ريلز للبائع الحي حتى يصل عقد قراءة. فتح مؤلف ريل C2C حي يظل مقيدًا إذا لم يصل `public_id` صريح في سياق الريل. |
| الخريطة | 21 مكانًا تجريبيًا، وقد يظهر رقم وWhatsApp تجريبيان في popup | تقرأ GeoJSON لفروع حية، وتحافظ على تجربة الخريطة الحالية؛ popup الحي يفتح صفحة النشاط ولا يعرض WhatsApp أو رقمًا تخمينيًا، والموك اختياري. | `GET /map/branches` | فلاتر الخريطة تعمل محليًا على القائمة المحملة؛ اختبار GPS/Mapbox على جهاز حقيقي مطلوب. |
| Login/OTP | `403` بريد و`503` واتساب كانا يعالجان | `429` يقرأ `Retry-After` أو `retry_after`، ويمنع إعادة طلب/تحقق OTP فوريًا خلال المهلة ويعرض عداد انتظار؛ Google يختفي بعد `403`. | Auth endpoints القائمة | لم نجرب ردود `429` أو Google `403` حية على جهاز. |

**أزرار جديدة/متغيرة:** ظهر «عرض المزيد» و«بالقرب مني» في Explore الحي، و«مسح فلاتر السيارة» أثناء التحميل، و«معاينة بيانات تجريبية» عند فشل التحميل، و«إعادة المحاولة» عند خطأ Home. خُفي Call/Like/Save/Follow/تعليقات الريل الحي حيث تقتضي أعلام الرد. في صفحة النشاط الحي أخفينا التقييم والاتصال عند غياب الأهلية/الرقم. لم نحذف هذه الأزرار من شاشات الديمو.

## 2. كيف تتحرك البيانات؟

1. `ReelsScreen` يطلب صفحة Feed عامة ويمرر كل item إلى `FeedReel` ثم `ReelVideoItem` ثم مشغل الموبايل. الانتقال بين التبويبين يطلب صفحة مستقلة. عند نهاية القائمة لا يطلب الصفحة التالية إلا لو وصل cursor وcycle صالحان.
2. الأفعال المحمية ترسل الطلب للخادم وتعرض حالة Like/Save/Follow التي أعادها، بدل افتراض نجاح محلي. الزائر يذهب للدخول مع حفظ الفعل مؤقتًا.
3. Explore يرسل نفس حقول التصفية المدعومة إلى `/reels` و`/businesses`، ويستخدم `/categories` لشرائح التصنيف الفرعية الحية. الصفحات التالية تستخدم `meta.current_page/last_page`. فتح ريل ينقل slug والفلاتر إلى Feed.
4. بطاقة نشاط حي تحمل `business_slug` إلى route منفصل؛ الصفحة تقرأ `contact`, `follow`, `review_state`, `branches`, `reels`, `reviews`. اتصال Phone/Chat يمر عبر `LeadContactCoordinator` الموجود، فلا يختصر تسجيل الـlead.
5. `/map/branches` يُقرأ مباشرة كـ`FeatureCollection`: الإحداثيات `[longitude, latitude]`. popup النشاط الحي يوجّه إلى صفحة النشاط، حيث تتوفر قنوات التواصل الموثقة.
6. عند تفعيل «بالقرب مني» في Explore ينتظر التطبيق نتيجة إذن الموقع. يرسل `near=1` في query، ويرسل `X-Device-Lat` و`X-Device-Lng` معًا في headers لطلبات Reels/Businesses والانتقال إلى Feed. إذا لم يتوفر الموقع لا يرسل أيًا منهما وتظل النتائج العامة ممكنة. إيقاف الفلتر يمسح الإحداثيات.
7. روابط أقسام Home إلى Feed/Map/Business صارت تُوجّه للمسارات الحية الصحيحة؛ عند غياب slug في deep link يأخذه من item إن كان متاحًا.

## 3. فروق مؤكدة في رد الخادم

- `/feed` يرد بعناصر داخل `data.items` وبـ`tabs`, `start_reel_slug`, `next_cursor`, `next_cycle`; بعض العناصر صور فقط بلا `video_url`.
- في العينة العامة كان `has_more=true` مع `next_cursor=null` حتى عند `per_page=30`. هذه ملاحظة رد حي، وليست افتراضًا أن pagination يعمل كاملاً.
- `/reels` و`/businesses` يردان بـ`data: []` و`meta` لصفحات الاكتشاف؛ لا نعتبر القائمة الفارغة فشل شبكة.
- أسماء بعض التصنيفات الفرعية في الموك تختلف عن slugs الحية، لذلك تستخدم شرائح Explore الحية أبناء `/categories` بدل إرسال alias قديم.
- `/businesses/{slug}` يرد بكائن `data.business` يحوي `contact`, `follow`, `review_state`, `branches`, `reels`, `reviews`. مثال عام أظهر `follow.show_button=true` و`can_follow=false` للزائر، و`review_state.requires_lead=true`.
- `/map/branches` يرد GeoJSON مستقلًا عن غلاف `{status,data}`. أحد الفروع أعاد `has_phone=true` مع `phone=null`؛ لذلك لا نعرض رقم اتصال مفترضًا من علامة الخريطة.

## 4. ما الذي بقي وسبب توقف ربطه؟

| الأولوية | المسار | السبب المحدد | خطوة المتابعة |
|---|---|---|---|
| عالية | Portal بعد الربط الأول | القراءة والإجراءات الموثقة مربوطة الآن، لكن شكل JSON المصادَق عليه لقوائم ريلاتي وLeads وDashboard/Analytics لم يصل؛ قد تظهر رسالة خطأ قابلة للإعادة إذا اختلف الرد. | أمثلة JSON من seller/business للحالات الفارغة والممتلئة و`actions` true/false، ثم تثبيت المحولات وعرض مؤشرات advanced المعرّفة. |
| عالية | Reverb وdeep links للشات | Chat REST وFCM foreground قائمان، و`portal_lead` يصل إلى شاشة الطلبات؛ لا يوجد WebSocket host/port/key أو payload لـ`ChatMessageCreated`. | إرسال إعداد الاتصال الآمن وشكل الحدث وعينة Push لـ`chat` و`portal_lead`، ثم تنفيذ Reverb واختبار جلسة حية. |
| متوسطة | المتابعات والتقييمات بعد الربط | `GET /following` وتقليب `GET /businesses/{slug}/reviews` مربوطان في واجهة الموبايل. | اختبار رد مصادَق لقائمة المتابعات وعينة تقييمات متعددة الصفحات؛ تعديل المحول فقط إذا اختلف الشكل. |
| متوسطة | Near في Explore وربط الخريطة بالفلاتر | زر Near وGPS في Explore وFeed منجزان؛ الخريطة ما زالت تستهلك فلاترها المحلية على الفروع المحملة. | اختبار إذن الموقع على جهاز، ثم مراجعة توافق فلاتر الخريطة مع حقول GeoJSON الفعلية. |
| متوسطة | Home sections وPush deep links | صُححت وجهات Feed/Map/Business وأضيف خطأ/Retry؛ تغطية أنواع الأقسام وpush payload ما زالت جزئية. | fixtures لكل section وpush payload واختبار على جهاز. |
| عقد مفقود | إنشاء ريل كامل، subscription/Boost checkout، بروفايل C2C قراءة، فلتر السعر | لا يوجد عقد موبايل موثق لـ`POST /reels` أو checkout أو `GET /sellers/{id}` أو `price_min/max`. | لا نرسل طلبات تخمينية؛ تُبقى واجهات الموك حتى وصول العقود. |

## 5. التحقق وحدوده

- بعد دفعة Portal والمتابعات: **17 اختبارًا مركزًا نجح** عبر عقود Portal، صلاحيات أزراره وحالة Retry، تقييمات النشاط، المتابعات، وصفحتي Business وC2C الحيتين. تحليل Dart للملفات التي تغيرت في هذه الدفعة: **لا مشاكل**. `git diff --check` خرج بنجاح، مع تنبيهات أسطر CRLF في ملفات أخرى موجودة بالمستودع.
- أصلحنا تمدد صف ملخص تقييمات شاشة البائع الديمو في العرض الضيق (`Expanded` مع اقتطاع النص). الاختباران المرتبطان بطلب الخدمة ما زالا يفشلان منفصلين بسبب shader في بيئة الاختبار وتوقعات نصوص داخل نافذة الطلب؛ لذلك لا نعد شاشة الديمو مختبرة بنجاح بعد هذا الإصلاح.
- أعدنا تشغيل `flutter test --no-pub` كاملًا بعد هذه الدفعة: **79 نجاحًا و8 إخفاقات**؛ عدد الإخفاقات نفسه قبلها، في اختبارات شاشة البائع وتعديل الريل والتفاعل، واثنين من توقعات الشريط السفلي، وأخطاء shader في بيئة الاختبار. لم يظهر إخفاق جديد من اختبارات Portal أو المتابعات. لم نعد محاولة بناء Android بعد هذه الدفعة. لم تُنفذ طلبات Portal حية بحساب مسجل.
- نجحت الاختبارات المركزة لردود Feed/Discovery/Business/Map وواجهة الريل والجلسة: من بينها اختبار `429`، التبويبين، أخطاء الشبكة، CTA الريل، وحجب الاتصال في صفحة النشاط. نجحت أيضًا اختبارات هيدر GPS المزدوج، زر Near في Explore، ووجهات Feed/Map/Business من Home. بعد التشغيل الكامل نجح اختبار استمرار إحداثيات Near إلى Feed واختبار عدم عرض خدمات/تقييمات ديمو للبائع C2C الحي.
- `dart analyze` للملفات الجديدة والمتغيرة: لا أخطاء؛ تحذير info قديم في Mapbox عن `cameraOptions`.
- تشغيل `flutter test --no-pub` الكامل بعد تحديث Home وNear، قبل هذه الدفعة: **64 نجاحًا و8 إخفاقات**. شملت الإخفاقات اختبارات Chat/تعديل ريل/Widgets، ومنها تجاوز عرض في شاشة البائع، واختلاف نص شريط التنقل، وخطأ shader في بيئة الاختبار. أضفنا بعده اختبار استمرار إحداثيات Near من Explore إلى Feed؛ فشل أولًا وكشف أن Feed كان يسقط الإحداثيات، ثم صُحح ونجح الاختبار المركز. مجموعة المشروع كلها لم تصبح خضراء، والاختبارات المحلية لا تثبت API مصادَقًا عليه.
- محاولة `flutter build apk --debug --no-pub` لم تُنتج APK جديدًا خلال فترة التحقق؛ ظهر تعذر أولي في اتصال Kotlin compile daemon ثم تابع Gradle مع تحذيرات توافق للإصدارات. أوقفنا المحاولة الطويلة دون نتيجة بناء نهائية، ولذلك **لا ندّعي نجاح بناء Android**. ملف APK الموجود في `build/` أقدم من هذه التغييرات.
- لم نجرب على هاتف فعلي، ولم نرسل Phone/Chat/Follow/Review حية، ولم نختبر تشغيل فيديو موقع محمي على الجهاز.

## 6. الملفات الرئيسية التي أضيفت أو عُدلت اليوم

- طبقة Feed: `lib/features/reels/data/feed_contract.dart`, `feed_api.dart`, `feed_reel_adapter.dart`؛ وربط `reels_screen.dart`, `tiktok_style_reel_player.dart`, `reel_cache_service.dart`, و`reel_social_coordinator.dart`.
- Explore/Business: `lib/features/explore/data/discovery_api.dart`, `business_detail_api.dart`؛ وربط `explore_screen.dart` وصفحة `live_business_profile_screen.dart`.
- الخريطة: `lib/features/map/data/map_branches_api.dart`, `roadik_map_screen.dart`, `map_place_popup.dart`.
- Auth: `auth_remote_data_source.dart`, `auth_cubit.dart`, `auth_state.dart`, `login_screen.dart`, `verify_email_screen.dart`, و`failures.dart` لحالة `429`.
- الملاحة والترجمة وDI: `app_routes.dart`, `main_screen.dart`, `home_navigation.dart`, `home_dynamic_section.dart`, `home_cubit.dart`, `home_state.dart`, `home_screen.dart`, `app_strings.dart`, `app_localizations.dart`, `injection_container.dart`.
- C2C الحي: `lib/features/chat/presentation/pages/live_seller_profile_screen.dart` مع إبقاء `seller_profile_screen.dart` للموك الصريح.
- Portal الحي: `lib/features/merchant_flow/data/owner_portal_api.dart` و`presentation/pages/live_owner_portal_screen.dart`؛ ربط `app_routes.dart` و`merchant_main_shell.dart` ومدخل Leads في `profile_screen.dart`.
- المتابعات والتقييمات: توسعة `business_detail_api.dart` و`live_business_profile_screen.dart`، وإضافة `following_businesses_screen.dart` ومدخله في الملف الشخصي.
- اختبارات الدفعة الثانية: `test/features/merchant_flow/owner_portal_api_test.dart`, `live_owner_portal_screen_test.dart`, `test/features/explore/following_businesses_screen_test.dart`، وتوسعة `business_detail_api_test.dart`.
- اختبارات مركزة جديدة داخل `test/features/reels`, `test/features/explore`, `test/features/map`، وتوسعة `auth_session_restore_test.dart`.

لم نغيّر product checkout القائم، ولم نلمس ملفات Flutter غير المتعلقة بهذه المسارات بقصد تنظيفها؛ حالة المستودع كانت تحتوي تعديلات أخرى قبل هذه الدفعة.
