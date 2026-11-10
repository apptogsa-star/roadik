# جرد الميزات الموجودة في Flutter

التصنيف: **واجهة فقط** = تفاعل محلي/بيانات ثابتة؛ **كود API** = مسار خادم موجود ولم يُختبر تشغيلًا؛ **جزئي** = بعض الخطوات تعمل وبعضها تجريبي.

| الميزة | الحالة في الكود | الدليل |
|---|---|---|
| دخول البريد/واتساب OTP وGoogle المشروط بالإعدادات | كود API | `auth/presentation/pages/login_screen.dart:49`، `auth/data/datasources/auth_remote_data_source.dart:33` |
| دخول الضيف | موجود في الكود | `login_screen.dart:59` |
| الرئيسية والفئات والمنتجات والمتاجر والطلبات | شاشات ومستودعات API موجودة | `home`، `categories`، `stores`، `products`، `checkout`، `my_orders` |
| مدخل «ابدأ نشاطك التجاري» | واجهة ملاحة | `home/presentation/widgets/merchant_promo_banner.dart:63` |
| إنشاء نشاط: نوع، اسم، وصف، موقع، تواصل، تنبيهات، شعار وغلاف | واجهة فقط؛ الانتقال بين الخطوات بلا تحقق أو حفظ | `reels/presentation/pages/create_business_profile_screen.dart:198` و`:214` |
| خريطة اختيار موقع النشاط ورفع الشعار/الغلاف | عناصر غير موصولة | `create_business_profile_screen.dart:758` و`:990` و`:1033` و`:1046` و`:1089` |
| مستندات توثيق النشاط | واجهة فقط؛ يغيّر العلامات المحلية ويعرض نجاحًا | `business_verification_screen.dart:27` و`:46` |
| استكشاف الأنشطة التجارية | بيانات ثابتة، تصفية محلية | `explore/presentation/pages/explore_screen.dart:88` و`:322` |
| خريطة الأنشطة وفلاترها | واجهة ببيانات أماكن ثابتة | `map/presentation/pages/roadik_map_screen.dart:88`، `map/presentation/widgets/map_filter_sheet.dart` |
| فتح صفحة النشاط من بطاقة الاستكشاف | غير موجود في البطاقة الحالية | `explore_screen.dart:1088`؛ البطاقة `Container` دون فعل انتقال |
| صفحة بائع فردي | موجودة بشكل مبسط للتواصل فقط | `chat/presentation/pages/seller_profile_screen.dart:5` |
| استكشاف الريلز ومشغل ملء الشاشة | بيانات تجريبية؛ تشغيل وسائط تجريبية | `explore_screen.dart:225` و`:374`، `reels/data/reel_demo_media.dart` |
| إعجاب/متابعة/حفظ/تعليق الريل | محلي داخل المشغل | `reels/presentation/widgets/tiktok_style_reel_player.dart:47` و`:423` و`:762` |
| مشاركة الريل | رسالة أن المشاركة غير متاحة للتجربة | `tiktok_style_reel_player.dart:495` |
| اتصال/محادثة من الريل | جزئي؛ API للبيانات الحقيقية، محادثة تجريبية للريل التجريبي | `chat/presentation/lead_contact_coordinator.dart:54` و`:140`، `chat/data/lead_chat_api.dart` |
| صندوق محادثات المشتري | كود API | `chat/presentation/pages/chats_list_screen.dart:49` |
| نشر ريل: موضوع، فيديو/صور، وصف، ماركة | واجهة فقط؛ اختيار الوسيط علامة محلية والنجاح مؤقت | `reels/presentation/pages/reel_publish_screen.dart:73` و`:298` |
| «ريلاتي»: إدارة المنشورات | زر بلا فعل | `profile/presentation/pages/profile_screen.dart:336` |
| العملاء المحتملون | بطاقات أصفار وفلاتر شكلية | `reels/presentation/pages/leads_screen.dart:19` و`:239` |
| الملف التجاري، الإحصاءات، الخطة، الأسعار، سجل الدفع | قيم ثابتة | `profile_screen.dart:96`، `plan_and_limits_screen.dart:106`، `payment_history_screen.dart:9` |
| تقارير زيارات/مشاهدات/تحويلات التاجر | لا تظهر شاشة تقرير أو استدعاء API مخصص لها | بحث في `lib` عن `analytics`/`reports`/`dashboard` |

مهم: شاشة الملف الحالية تعرض بيانات اسم وعدادات ثابتة، وقد تُفتح من مسار `/profile` دون إثبات حالة نشاط التاجر: [`app_routes.dart:143`](../../lib/config/routes/app_routes.dart).
