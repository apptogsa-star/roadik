# مراجعة تحديث عقود Roadik للموبايل — 20 نوفمبر 2026

## الحكم المباشر

> **تحديث لاحق:** الجدول أدناه يسجل حالة التطبيق وقت مراجعة العقود قبل تنفيذ الكود. تم تنفيذ الربط اللاحق وتسجيله في [تقرير التنفيذ](ROADIK_API_IMPLEMENTATION_2026-11-20.md). لا تزال حالات الاختبار الحي في مصفوفة parity غير منجزة.

وصلت **18 وثيقة** في `C:\Users\ONLine\Downloads\flutter-scenarios`. مقارنةً بدفعة 17 نوفمبر: **6 ملفات جديدة**، و**7 ملفات قديمة حُدّثت**، و**5 بلا تعديل ظاهر في تاريخ الملف**. وصول العقد أو كتابة «P1–P5 ✅» في ملفات الباك إند يعني أن المسار موثق من جهته؛ **لا يعني أنه رُبط أو اختُبر في Flutter**. لم نستخدم حسابًا مصادقًا عليه أو ننفذ عملية دفع/نشر حيّة في هذه المراجعة.

العبارة السابقة في تقارير 17–18 نوفمبر أن إنشاء الريل، الفوترة، قراءة بائع C2C، وكتابة النشاط «بلا عقد موبايل» أصبحت **تاريخية وغير صحيحة للوضع الحالي**. الاستثناء الذي ما زال غير موثق هو فلتر السعر `price_min`/`price_max`. هذه الوثيقة هي حالة العقود الأحدث؛ التقارير السابقة تظل سجلًا لما كان متاحًا وقت كتابتها.

## ما تغيّر في الملفات

| الحالة | الملفات | الأثر |
|---|---|---|
| جديدة: عقود عمل | `reel-crud.md`, `billing.md`, `business-write.md`, `portal-analytics.md`, `saved-reels.md` | إنشاء/إدارة الريل وميديا، اشتراكات وBoost، إنشاء/تعديل نشاط وفروع وتوثيق، إحصاءات، قائمة المحفوظات |
| جديد: تحقق | `parity-qa.md` | 17 سيناريو QA يدوي، كلها غير معلّمة بالإنجاز داخل الوثيقة؛ ليست إثبات اختبار Flutter |
| حُدّثت | `README.md`, `api-surface.md`, `accounts-businesses.md`, `entitlements-billing.md`, `errors-and-empty.md`, `feed.md`, `visibility-rules.md` | إدراج مسارات P1–P5، `GET /sellers/{public_id}`، `seller_public_id`، `meta.entitlement_code`، وقواعد ظهور الأزرار الجديدة |
| بلا تعديل ظاهر | `auth-session.md`, `contact-and-chat.md`, `filters-explore.md`, `home-discovery.md`, `platform-extras.md` | الربط السابق لهذه المسارات لا يتغير بسبب هذه الدفعة؛ ما زالت له قيود الاختبار الحي السابقة |

### حالة كل ملف في هذه المراجعة

| الملف | وضع الملف | أثره على Flutter الآن |
|---|---|---|
| `README.md` | محدّث | فهرس P1–P5 تغير؛ مرجع الوضع الجديد |
| `api-surface.md` | محدّث | مسارات جديدة؛ لا يثبت ربطها |
| `auth-session.md` | سابق بلا تعديل ظاهر | Auth مربوط جزئياً كما في تقرير 18 نوفمبر؛ اختبار حي باقٍ |
| `accounts-businesses.md` | محدّث | Seller GET وredirect أضيفا؛ شاشة C2C لا تقرأهما |
| `contact-and-chat.md` | سابق بلا تعديل ظاهر | REST قائم جزئياً؛ Reverb باقٍ |
| `entitlements-billing.md` | محدّث | رموز رفض/ترقية وخطوات P1/P3/P4؛ واجهة الموك لم تُربط |
| `errors-and-empty.md` | محدّث | `meta.entitlement_code` غير محفوظ في الاستثناء الحالي |
| `feed.md` | محدّث | ربط Save موجود؛ list و`seller_public_id` يحتاجان عملًا |
| `filters-explore.md` | سابق بلا تعديل ظاهر | البحث مربوط سابقاً؛ السعر ما زال خارج العقد |
| `home-discovery.md` | سابق بلا تعديل ظاهر | Home مربوط جزئياً سابقاً؛ لا تغيير بسبب الدفعة |
| `platform-extras.md` | سابق بلا تعديل ظاهر | اللغات/الخريطة/Push حسب تقرير 18 نوفمبر |
| `visibility-rules.md` | محدّث | قواعد أزرار النشر والتواصل؛ جزء منها مطبق في Feed/Portal، والباقي مع المسارات الجديدة |
| `reel-crud.md` | جديد | حفظ/تعديل/حذف وميديا وكتالوج مركبة ما زالت غير مربوطة |
| `billing.md` | جديد | شاشات الاشتراك/الدفع الحالية موك؛ checkout المستضاف غير مربوط |
| `business-write.md` | جديد | الإنشاء/الفروع/التوثيق الحالية موك؛ عقود الكتابة وصلت |
| `portal-analytics.md` | جديد | GET وقراءة summary/advanced جزئياً؛ العرض المتقدم وgates/usage ناقصة |
| `saved-reels.md` | جديد | Save toggle موجود؛ قائمة المحفوظات غير موجودة فعلياً |
| `parity-qa.md` | جديد | خطة تحقق يدوي، 17 صفاً لم تُعلّم بالإنجاز |

## مقارنة العقد الجديد بالتطبيق الحالي

| المسار / الشاشة | العقد الذي وصل | الموجود فعليًا في Flutter | التغيير المطلوب |
|---|---|---|---|
| **نشر ريل** `ReelPublishScreen` | `POST /reels` لمسودة بوسيط فيديو **أو** صور عبر tokens؛ كتالوج مركبة؛ `GET manage` و`PUT` و`DELETE`؛ نشر/بيع منفصل | اختيار الميديا يغيّر `_hasMedia` فقط؛ التصنيفات والماركات محلية؛ `MerchantDemoCubit.saveReel` يحفظ موك. `OwnerPortalApi` يربط publish/sold لريل موجود | Picker ورفع/دمج ميديا، category/vehicle IDs حقيقية، حفظ المسودة، تعديل/حذف حسب `actions.can_edit/can_delete`، إظهار خطأ الاستحقاق وزر الترقية عند `upgrade_hint`. الإبقاء على معاينة الموك صريحة |
| **ريلاتي الحية** `LiveOwnerPortalScreen` | `can_publish`, `can_mark_sold`, `can_edit`, `can_delete` و`GET /reels/{id}/manage` | Publish/Sold فقط من `actions.*` | إضافة Edit/Delete بشروط الرد؛ تحديث القائمة بعد الحذف/التعديل؛ عدم إظهار staging drafts |
| **نشاطي والتوثيق والفروع** `CreateBusinessProfileScreen`, `BusinessVerificationScreen` | `GET/POST/PUT /business-portal/profile`, publish، branches CRUD، geocode، verification checklist/upload/submit | خطوات وأماكن ومستندات ونجاح إرسال محلية؛ لا API كتابة موصول | قراءة `create_options`، حساب واحد/نشاط واحد، نماذج branch IDs، upload حقيقي، حالة pending/approved من الخادم، منع حذف آخر فرع، publish بعد تحقق وتواصل |
| **الخطط/اشتراكي/المدفوعات** `PlansAndPricingScreen`, `PlanAndLimitsScreen`, `PaymentHistoryScreen` | `/billing/plans`, `/subscription`, `/payments`, checkout/return، boost plans/checkout | بطاقات وأسعار ومدفوعات موك؛ مسار شراء المنتجات القديم منفصل | رسم `sections` وfeatures/usage من الرد، حجب الشراء عند `billing.enabled=false`، checkout مستضاف مع عودة ومزامنة، عرض المدفوعات الحية. لا خلط مع product checkout |
| **تقارير النشاط** `LiveOwnerPortalScreen` | `summary`, `advanced_available`, `advanced`, `gates`, `usage` | GET للـdashboard والـanalytics موجود؛ parser يخفي advanced عند false، لكن الواجهة تعرض مؤشرات قليلة من dashboard/summary فقط | بطاقات summary الموثقة، period/rates/charts/top listings عند التوفر، usage وCTA ترقية من gates؛ توضيح 403 لغير مالك النشاط |
| **بروفايل بائع C2C** `LiveSellerProfileScreen` | `GET /sellers/{public_id}` مع `redirect.type=business`، بروفايل/ريلز/contact | الشاشة تعرض فقط ما حمله الريل أو الرابط، بلا GET؛ عند غياب public ID قد يمرّ reel ID إلى route | تحميل البائع بالـpublic_id، توجيه النشاط عند redirect، عرض الريلز والبيانات الحقيقية، Phone/Chat فقط. لا Follow/Reviews للبائع الشخصي |
| **المحفوظات** قائمة `RoadikTopHeader` | `GET /saved-reels` paginated بنفس بطاقة Feed؛ unsave يزيل العنصر | العنصر في القائمة يعرض SnackBar فقط؛ Save toggle من Feed موصول من قبل | شاشة محفوظات حية، empty، pagination، فتح الريل وإلغاء الحفظ مع إزالة البطاقة؛ Login للضيف |
| **أخطاء الاستحقاق** شبكة/شاشات النشر والدفع | `meta.entitlement_code`, `upgrade_hint`, و`message` | `ApiException` يحمل message/errors فقط؛ لا يحتفظ بـmeta | تمرير meta في parser والاستثناء، ربط الرمز بالفعل المناسب، مع إبقاء رسالة السيرفر ظاهرة |

## ما لا يتغير بهذه الدفعة

- `price_min` و`price_max` ما زالا غير مدعومين في API الاكتشاف. فلاتر أسعار المنتجات الحالية مسار مختلف.
- لا WhatsApp أو SMS أو Form أو Interest كزر تواصل في Flutter؛ Phone وChat فقط.
- Support tickets API خارج نطاق Flutter الإلزامي حسب README.
- شراء **المنتجات** الموجود في التطبيق ليس اشتراك/Boost؛ لا يُحذف أو يُستبدل بهذه العقود.
- `Reverb` ذُكر في عقد الشات القديم، لكن الملفات الحالية لا تعطي host/port/key وشكل حدث كاملًا؛ لا يمكن اعتبار التزامن الفوري مكتملًا.

## ترتيب تنفيذ عملي

1. **أساس مشترك:** احتفظ بـ`meta.entitlement_code` و`upgrade_hint` في الأخطاء، وحافظ على وضع demo منفصلًا. هذا يُستخدم في النشر والفوترة والنشاط.
2. **P5 قراءة:** بروفايل C2C والمحفوظات؛ GET وبيانات حقيقية قبل توسيع الأفعال.
3. **P1 تأليف الريل:** كتالوج المركبات، اختيار/رفع الميديا، المسودة، edit/delete، ثم publish/sold من البوابة الموجودة.
4. **P4 النشاط:** profile/create/options، فروع، التوثيق، ثم publish؛ يعتمد مسار service reel على حالة التوثيق.
5. **P2/P3:** توسيع analytics؛ ثم billing plans/subscription/payments وcheckout/return وBoost. يحتاج تدفق العودة إلى التطبيق تعريف App Link مناسب قبل إطلاق دفع حقيقي.
6. **تحقق حي:** حسابي client مع/بدون نشاط، ردود مصادَق عليها للشاشات الجديدة، وجهاز Android. مصفوفة `parity-qa.md` غير مغلقة حتى تمر السيناريوهات على Flutter وبيئة الاختبار.

## حدود الوثائق التي يلزم تثبيتها عند الربط

- `api-surface.md` خريطة method/path وليست نماذج JSON كاملة. `reel-crud.md` يوضح جسم الإنشاء والتوكن، لكن لا يسرد كل تفاصيل رد upload/merge/manage أو حدود chunk؛ اختبرها بعينات backend حقيقية قبل إنهاء مكوّن الرفع.
- `business-write.md` لا يسرد شكل `create_options`, verification checklist ولا أسماء كل حقول رد branches؛ ينبغي أن تتعامل المحوّلات مع غياب الحقول الاختيارية وتُراجع بعينة حية.
- `billing.md` يسرد أسماء مجموعات plans/return/boost، لكن لا يحدد App Link الخاص بالتطبيق ولا كل حقول بطاقة plan/return. لا تستنتج التفعيل من شاشة الدفع؛ `GET /billing/checkout/return` ثم `/subscription` هو الفيصل.
- `accounts-businesses.md` يثبت `GET /sellers/{public_id}` لكنه لا يعطي JSON مثاليًا للبائع أو redirect. يلزم fixture أو رد حي لترسيخ adapter.

## أثر هذه المراجعة وقت إعداد الوثيقة

هذه الدفعة **مراجعة وتحديث توثيق فقط**؛ لم تغيّر شاشة أو زرًا أو endpoint في كود Flutter بعد. أرقام نجاح اختبارات 18 نوفمبر تظل دليلاً على ربط الدفعة السابقة فقط، ولا تغطي مسارات P1–P5 الجديدة.
