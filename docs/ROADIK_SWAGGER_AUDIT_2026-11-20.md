> Follow-up: profile update/avatar upload and a complete general photo-reel publish were successfully tested live after the initial audit. These results supersede the earlier skipped-write notes for those operations; see [live smoke report](ROADIK_LIVE_SMOKE_2026-11-20.md) and [redacted live result](roadik_api_contract/live_write_smoke_2026-11-20.json).

# تدقيق Swagger ونتائج API الحية — 20 نوفمبر 2026

## النتيجة

قرأنا Swagger من حساب المستخدم بعد إتمام تسجيل الدخول والتحقق بالبريد. المواصفة تحتوي **47 مسارًا و56 عملية**: 26 GET و30 عملية كتابة. اختبرنا العمليات الـ26 للقراءة، واختبرنا 26 عملية كتابة بإدخال غير صالح أو هدف غير موجود، وتركنا 4 عمليات كتابة لم تُنفذ لأنها قد تغيّر ملف الحساب أو تحذف بياناته. لم يُنفذ إنشاء حقيقي لريل أو تقييم أو رسالة أو متابعة.

| المخرج | الملف |
|---|---|
| نسخة OpenAPI التي قرأناها | [openapi_2026-11-20.json](roadik_api_contract/openapi_2026-11-20.json) |
| ردود القراءة العامة ونتائج 404/422 الآمنة، بعد تنقيحها | [live_responses_2026-11-20.json](roadik_api_contract/live_responses_2026-11-20.json) |
| ردود القراءة التي تتطلب تسجيل دخول، بعد تنقيحها | [authenticated_get_responses_2026-11-20.json](roadik_api_contract/authenticated_get_responses_2026-11-20.json) |

الملفات لا تحتوي رمز دخول أو رمز تحقق أو بريدًا أو رقم هاتف أو نصوص محادثات. استجابة التحقق الناجحة نفسها لم تُحفظ لأنها تتضمن token وبيانات حساب.

## مصفوفة العمليات الـ56

عمود «Body موثق؟» يوضح وجود تعريف `requestBody` في Swagger، وليس ما إذا كان الخادم يقبل body. اختبارات الكتابة استعملت بيانات ناقصة أو مراجع غير موجودة، باستثناء تسجيل الدخول الذي أكمله المستخدم. لا تعني استجابة DELETE الخاصة بـpush token أن الخادم لم يغيّر أي سجل؛ أُرسل فقط token تجريبي `x` وليس token الجهاز الحقيقي.

| الطريقة | مسار Swagger | النتيجة الحية | Body موثق؟ |
|---|---|---|---|
| `POST` | `/v1/auth/request-otp` | 200 للطلب الأول؛ 422 عند التكرار بسبب مهلة الإرسال | نعم |
| `POST` | `/v1/auth/verify-otp` | 200 بعد إتمام المستخدم التحقق؛ لم نحفظ استجابة التوكن | نعم |
| `POST` | `/v1/auth/google` | 401 برمز اختبار غير صالح | نعم |
| `GET` | `/v1/auth/me` | 200 | — |
| `POST` | `/v1/auth/logout` | لم يُختبر؛ سيُنهي جلسة الحساب | لا |
| `GET` | `/v1/businesses` | 200؛ الصفحة 2 رجعت 200 (11 عنصرًا) | — |
| `GET` | `/v1/businesses/{slug}` | 200 للتفاصيل؛ 404 لمعرّف غير موجود | — |
| `GET` | `/v1/businesses/{business}/reviews` | 200؛ page=2 وper_page=1 رجعت صفحة فارغة بشكل صحيح | — |
| `POST` | `/v1/businesses/{business}/reviews` | 422 بتقييم غير صالح (0) | لا |
| `GET` | `/v1/categories` | 200؛ intent غير صالح قُبل وأُعيد intent=null | — |
| `GET` | `/v1/categories/{slug}` | 200 | — |
| `POST` | `/v1/reels/{reel}/chat` | 422 بمعرّف ريل غير موجود | لا |
| `POST` | `/v1/businesses/{business}/chat` | 404 بنشاط غير موجود | لا |
| `POST` | `/v1/sellers/{seller}/chat` | 404 ببائع غير موجود | لا |
| `GET` | `/v1/chats` | 200 | — |
| `GET` | `/v1/chats/{reference}` | 200 | — |
| `GET` | `/v1/chats/{reference}/messages` | 200 | — |
| `POST` | `/v1/chats/{reference}/messages` | 422 بمعرّف محادثة غير موجود ورسالة فارغة | لا |
| `POST` | `/v1/chats/{reference}/read` | 404 بمحادثة غير موجودة | لا |
| `PATCH` | `/v1/chats/{reference}/status` | 422 بمحادثة غير موجودة وحالة غير صالحة | لا |
| `POST` | `/v1/reels/{reel}/contact` | 404 برِيل غير موجود | لا |
| `POST` | `/v1/businesses/{business}/contact` | 404 بنشاط غير موجود | لا |
| `POST` | `/v1/sellers/{seller}/contact` | 404 ببائع غير موجود | لا |
| `GET` | `/v1/push/status` | 200 | — |
| `POST` | `/v1/push/tokens` | 422 بقيمة token اختبار غير صالحة | لا |
| `DELETE` | `/v1/push/tokens` | 200 مع قيمة token تجريبية `x`؛ لم يُستخدم token الجهاز الفعلي | لا |
| `GET` | `/v1/feed` | 200 | — |
| `GET` | `/v1/following` | 200 | — |
| `POST` | `/v1/follows` | 404 بنشاط غير موجود | لا |
| `DELETE` | `/v1/follows` | 404 بنشاط غير موجود | لا |
| `GET` | `/v1/home` | 200 | — |
| `GET` | `/v1/languages` | 200 | — |
| `GET` | `/v1/profile` | 200 | — |
| `PUT` | `/v1/profile` | لم يُختبر؛ قد يحفظ تغييرات على الملف الشخصي | لا |
| `POST` | `/v1/profile/avatar` | 422 لغياب ملف الصورة | لا |
| `DELETE` | `/v1/profile/avatar` | لم يُختبر؛ قد يحذف صورة الحساب | لا |
| `GET` | `/v1/reels` | 200؛ الصفحة 2 رجعت 20 عنصرًا | — |
| `POST` | `/v1/reels` | 422 بمسودة فارغة | لا |
| `GET` | `/v1/reels/{reel}` | 200 | — |
| `PUT` | `/v1/reels/{reel}` | 404 برِيل غير موجود | لا |
| `DELETE` | `/v1/reels/{reel}` | 404 برِيل غير موجود | لا |
| `GET` | `/v1/reels/{reel}/manage` | 200 | — |
| `POST` | `/v1/reels/drafts/from-video` | 422 لغياب رمز/مصدر الفيديو | لا |
| `GET` | `/v1/saved-reels` | 200 | — |
| `POST` | `/v1/reels/{reel}/like` | 404 برِيل غير موجود | لا |
| `POST` | `/v1/reels/{reel}/save` | 404 برِيل غير موجود | لا |
| `POST` | `/v1/reels/media/upload-chunk` | 422 لغياب الملف | لا |
| `POST` | `/v1/reels/media/merge` | 422 لغياب الأجزاء | لا |
| `DELETE` | `/v1/reels/media` | لم يُختبر؛ قد يحذف وسائط رفع معلقة | لا |
| `GET` | `/v1/sellers/{seller}` | 200؛ لهذا الحساب seller=null مع redirect إلى نشاطه التجاري | — |
| `GET` | `/v1/vehicle/makes` | 200 | — |
| `GET` | `/v1/vehicle/models` | 200 | — |
| `GET` | `/v1/vehicle/generations` | 200 | — |
| `GET` | `/v1/vehicle/trims` | 200 | — |
| `GET` | `/v1/vehicle/years` | 200 | — |
| `GET` | `/v1/vehicle/mileage-bands` | 200 | — |

## ما ظهر في الردود الفعلية

- أغلفة الردود الحية تستخدم بنية من نوع `status/message/data/errors/meta`. واجهنا حالات النجاح والتحقق/الخطأ الأساسية دون افتراض أن كل نجاح يعيد object واحدًا؛ بعض القوائم تأتي كقائمة مباشرة أو داخل غلاف.
- `/home` يعيد `schema_version` و`mobile_layout` و`sections` و`mobile_layout_contract`.
- `/feed` يعيد معلومات التبويب والـcursor والدورة ورايات ظهور الريل والتواصل؛ اختُبر تبويب `for_you` وترقيم `cursor/cycle` من شكل الرد.
- تفاصيل النشاط تتضمن `contact` و`follow` و`review_state` و`lead_prompts` والفروع والريلز؛ التقييمات لها صفحات وحقول `id/rating/comment/author_name/created_at/status`.
- تسلسل كتالوج السيارة نجح: makes ثم models ثم generations ثم trims/years؛ وكذلك mileage bands.
- `GET /sellers/{id}` أعاد `seller: null` ووجهة تحويل إلى النشاط التجاري المرتبط بالحساب المستخدم. شاشة البائع الشخصي يجب أن تتعامل مع `redirect`، ولا تفترض أن `data.seller` موجود دائمًا.
- `GET /categories?intent=invalid` رجع 200 و`intent=null` بدل 422؛ التطبيق ينبغي أن يرسل القيم المدعومة فقط.
- وجدنا `image_url` لبعض التصنيفات بصيغة غير طبيعية تحتوي تمثيل JSON داخل مسار التخزين. سجلنا القيمة في fixture المنقّح؛ واجهة الموبايل تحتاج fallback لصورة مكسورة، والباك إند يحتاج إصلاح مصدر الرابط.

## فجوات Swagger والعقد

1. **أجسام الطلبات:** 27 من 30 عملية غير GET لا تحتوي `requestBody` موثقًا. العمليات الثلاث التي تصف body هي طلب OTP والتحقق منه وتسجيل Google. لذلك وثائق Swagger لا تكفي وحدها لتوليد طلبات التقييمات والمحادثات والمتابعة والتواصل والنشر والوسائط.
2. **نماذج الرد:** توجد 8 مكونات schema فقط، و10 عمليات فقط تصف JSON schema لرد النجاح؛ أغلب قوائم وملفات تفاصيل الأنشطة والريلز والمحادثات لا تملك response schema قابلاً للتوليد. Fixtures الحية تكمل الفجوة مؤقتًا ولا تُعد عقدًا بديلًا من الباك إند.
3. **ترقيم الصفحات:** التشغيل الحي قبل `page=2` لكل من businesses وreels والتقييمات. Swagger لا يعلن `page` لقائمتي businesses/reels أو reviews؛ ويعلن `per_page` للمراجعات. أضفنا `per_page=12` لطلب المراجعات مع الإبقاء على `page` الذي أثبتناه حيًا.
4. لم تظهر في هذا Swagger مسارات للخريطة `/map/branches`، أو دفع/اشتراك/Boost، أو تحليلات بوابة النشاط. هذا يعني أنها غير موجودة في **المواصفة التي فحصناها**، ولا يثبت عدم وجودها على خادم آخر.
5. `price_min/price_max` غير معلنين ضمن query parameters لمسارات Feed/Explore الحالية؛ لم نرسل معاملات غير موثقة ونفترض قبولها.

## تعديلات الموديلات التي ربطناها بردود Swagger الحية

- [feed_contract.dart](../lib/features/reels/data/feed_contract.dart): وسّعنا `FeedReel` ليحتفظ ببيانات نوع العرض والمدينة والسيارة والسعر والعدادات والاتصال والـCTA والـbadges وprompts؛ أضفنا `ReelLeadPrompt`.
- [discovery_api.dart](../lib/features/explore/data/discovery_api.dart): أضفنا حقول النشاط والفئة التي يعيدها الخادم مثل id/tagline/followers/campaign وdescription/image/service/vehicle/price/depth.
- [business_detail_api.dart](../lib/features/explore/data/business_detail_api.dart): احتفظنا بمعرّف النشاط والفروع والإحداثيات وبيانات التواصل والـprompts وعداد الريلز وfeed params، وحقول التقييم `id/createdAt/status`. أرسل طلب مراجعات الصفحة `page` ومعه `per_page`.
- [reel_authoring_api.dart](../lib/features/reels/authoring/reel_authoring_api.dart): وسّعنا خيار كتالوج المركبة لحقول slug/body type/year range/engine/transmission/summary.
- [lead_chat_api.dart](../lib/features/chat/data/lead_chat_api.dart): حفظنا createdAt وهوية الطرف المقابل ورابطه ونوعه وdeep links، بالإضافة إلى sender user id للرسالة.
- أضفنا fixtures منقّحة واختبارات تقرأها في [roadik_live_response_models_test.dart](../test/contracts/roadik_live_response_models_test.dart).

## ما لم يكتمل

- اختبارات الكتابة السلبية تثبت أن بعض التحقق والأخطاء يعمل، لكنها **لا تثبت نجاح** التقييم أو المتابعة أو إنشاء الريل أو إرسال الرسالة أو التواصل مع مالك النشاط.
- تركنا هذه العمليات الأربع دون استدعاء: `POST /auth/logout` لأنه ينهي الجلسة؛ `PUT /profile` لأنه قد يحفظ بيانات؛ `DELETE /profile/avatar` لأنه يحذف صورة؛ و`DELETE /reels/media` لأنه قد يحذف رفعًا معلقًا.
- لا يوجد مسار شراء/دفع ولا إتمام نشر حي اختبرناه هنا. لا تستخدم الحساب الأساسي لإرسال محتوى أو طلبات اختبار حقيقية؛ يلزم حساب/بيانات اختبار مخصصة لهذه الكتابات أو تأكيد من المستخدم قبلها.
- نتيجة DELETE push tokens مع قيمة `x` هي فقط status 200. لم نستخدم token الجهاز ولا ندعي أن حالة جدول push لم تتغير.
- نجاح الردود الحية يثبت الوصول إلى الخادم وقت الاختبار فقط؛ لا يثبت أن كل شاشة في Flutter صارت موصولة.

## التحقق

الـfixtures العامة تحتوي 19 ردًا محفوظًا، وملف الردود المسجلة بعد المصادقة يحتوي 10 ردود. جرى اختبار نماذج Feed/Business/Category/Review/Catalog/Chat عليها، مع الاحتفاظ بالموك وبقية شاشات التطبيق.

- `roadik_live_response_models_test.dart`: **5 اختبارات نجحت** على fixtures العامة والمصادقة.
- `business_detail_api_test.dart`: **4 اختبارات نجحت**، ومنها إرسال `page` و`per_page` معًا.
- تحليل ملفات الموديلات والاختبارات المرتبطة: **لا مشاكل**.
