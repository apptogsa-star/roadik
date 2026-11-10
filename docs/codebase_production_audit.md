# Codebase Production Audit

تاريخ المراجعة: 2026-05-21  
المشروع: `elbayan`  
نوع المراجعة: Senior codebase audit قبل Production

## الملخص التنفيذي

المشروع فيه قاعدة جيدة:

- استخدام `features/` بدل تنظيم flat
- وجود `core/` منفصل
- وجود `Cubit` في أغلب الشاشات
- وجود محاولات واضحة لتطبيق `data / domain / presentation`

لكن في المقابل، البنية الحالية **غير متجانسة** بما يكفي لمرحلة Production الكبيرة، وفيها مشاكل تنظيمية ولوچيك متراكب قد تزيد تكلفة التطوير والصيانة بشكل سريع.

### التقييم العام

- **الجاهزية المعمارية الحالية**: `5.5 / 10`
- **جودة الفصل بين UI و Logic**: `4.5 / 10`
- **اتساق الـ Clean Architecture**: `4 / 10`
- **قابلية التوسع والصيانة**: `5 / 10`
- **جاهزية فريق متعدد المطورين**: `4.5 / 10`

### الحكم المختصر

المشروع **قابل للإطلاق** إذا كان الإطلاق محدود النطاق والفريق صغير،  
لكنه **ليس في أفضل حالة Production-ready** من زاوية التنظيم والاستدامة.

أكبر مشكلة حاليًا ليست أن الكود “لا يعمل”، بل أن:

- فيه features كبيرة جدًا مركزية أكثر من اللازم
- فيه coupling بين طبقات غير المفروض تعتمد على بعضها
- فيه شاشات وكيوبيتس تجمع أكثر من مسؤولية
- فيه تفاوت كبير بين feature و feature في تطبيق نفس المعايير

## أخطر الملاحظات

### 1. شاشة الـ Checkout ضخمة جدًا ومحمّلة بمسؤوليات كثيرة

الملف [lib/features/checkout/presentation/pages/checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart:1) وصل إلى `1224` سطر، ودا أكبر ملف feature UI في المشروع.

المشكلة ليست في الحجم فقط، لكن في نوعية المسؤوليات الموجودة داخله:

- إدارة form state
- حفظ واسترجاع draft محليًا
- geocoding / reverse geocoding
- quote trigger logic
- submit logic
- payment transition logic
- pickup map preview
- delivery mode UX
- rendering لكل sections

أمثلة واضحة:

- draft persistence داخل نفس الشاشة: [checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart:57)
- quote trigger logic داخل UI layer: [checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart:196)
- submit orchestration داخل نفس الصفحة: [checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart:288)

**الأثر**:

- صعوبة عالية جدًا في الاختبار
- صعوبة onboarding لأي مطور جديد
- أي تعديل صغير في checkout معرض لكسر flow آخر

### 2. `HomeCubit` تحوّل إلى Orchestrator عام لعدة bounded contexts

الملف [lib/features/home/presentation/cubit/home_cubit.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/cubit/home_cubit.dart:17) يجمع:

- home payload
- products listing
- category selection
- brand filters
- nearest/location filters
- stores listing
- favorites optimistic updates

وكمان `CategoryScreen` و `SearchScreen` مبنيين على نفس الـ `HomeCubit` بدل وجود state management خاص بكل feature:

- [lib/features/categories/presentation/pages/category_screen.dart](/d:/android%20tog/elbayan/lib/features/categories/presentation/pages/category_screen.dart:41)
- [lib/features/search/presentation/pages/search_screen.dart](/d:/android%20tog/elbayan/lib/features/search/presentation/pages/search_screen.dart:38)

**الأثر**:

- coupling عالي بين Home / Search / Categories
- صعوبة عزل bugs
- احتمالية side effects عند تعديل أي filter logic

### 3. Presentation layer معتمدة مباشرة على Data models في أكثر من Feature

دي من أوضح علامات عدم اكتمال الـ clean layering.

أمثلة:

- [home_screen.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/pages/home_screen.dart:27) يستورد `categories_model`, `banners_model`, `product_model`
- [product_details_screen.dart](/d:/android%20tog/elbayan/lib/features/products/presentation/pages/product_details_screen.dart:14) يستورد `product_details_model`
- [store_details_screen.dart](/d:/android%20tog/elbayan/lib/features/stores/presentation/pages/store_details_screen.dart:7) يستورد `shop_details_model`

**الأثر**:

- تغيير response/model في data layer ينعكس مباشرة على UI
- صعوبة استبدال source أو عمل unit tests مع Entities مستقرة

### 4. حقن dependencies مركزي ومتشابك أكثر من اللازم

الملف [lib/injection_container.dart](/d:/android%20tog/elbayan/lib/injection_container.dart:77) يعرّف كل شيء في مكان واحد:

- repositories
- datasources
- cubits
- use cases

وده مقبول في المشاريع الصغيرة، لكن مع `239` ملف Dart و`16` feature أصبح bottleneck واضح.

كمان فيه عدم اتساق:

- بعض الشاشات تعتمد على providers global من `main.dart`
- بعض الشاشات تنشئ cubit داخل الصفحة مباشرة مثل [store_details_screen.dart](/d:/android%20tog/elbayan/lib/features/stores/presentation/pages/store_details_screen.dart:21)

**الأثر**:

- صعوبة تتبع lifecycle
- صعوبة modularization
- أي إضافة جديدة تزيد `init()` أكثر

### 5. `main.dart` يحمل Cubits شاشة-محددة على مستوى التطبيق كله

في [lib/main.dart](/d:/android%20tog/elbayan/lib/main.dart:49) يتم حقن Cubits مثل:

- `ProductDetailsCubit`
- `CheckoutCubit`
- `MyOrdersCubit`

على مستوى `MultiBlocProvider` الرئيسي.

**المشكلة**:

هذه ليست app-wide states كلها. بعضها screen-scoped أو flow-scoped.

**الأثر**:

- state يبقى حي أكثر من اللازم
- صعوبة إعادة تهيئة الشاشة clean
- احتمالات stale state أعلى

### 6. Naming وعدم الاتساق المعماري واضحين في الهيكل نفسه

أوضح مثال:

- `domin` بدل `domain` في:
  - [lib/features/auth/domin](/d:/android%20tog/elbayan/lib/features/auth/domin)
  - [lib/features/my_orders/domin](/d:/android%20tog/elbayan/lib/features/my_orders/domin)

هذا ليس مجرد typo شكلي، لكنه علامة على غياب standard enforced naming.

### 7. Localization يدوي وضخم جدًا

الملفات:

- [lib/core/utils/app_strings.dart](/d:/android%20tog/elbayan/lib/core/utils/app_strings.dart:1) `820` سطر
- [lib/core/localization/app_localizations.dart](/d:/android%20tog/elbayan/lib/core/localization/app_localizations.dart:1) `778` سطر

الأسلوب الحالي workable، لكنه ثقيل وقابل للأخطاء البشرية، خصوصًا مع نمو التطبيق.

**الأفضل**:

- الانتقال إلى `ARB + gen_l10n`
- أو على الأقل تقسيم strings حسب modules

### 8. فيه مؤشرات على logic bugs أو APIs نصف-محذوفة / نصف-مدعومة

أهم مثال:

- `AuthRepository.register(...)` يستقبل `email` كأول بارامتر: [auth_repository.dart](/d:/android%20tog/elbayan/lib/features/auth/domin/repositories/auth_repository.dart:10)
- لكن `AuthRepositoryImpl.register(...)` يمرر الاستدعاء إلى remote data source بدون إرسال `email` أصلًا بالشكل المتوقع: [auth_repository_impl.dart](/d:/android%20tog/elbayan/lib/features/auth/domin/repositories/auth_repository_impl.dart:38)
- وفي المقابل `AuthRemoteDataSourceImpl.register(...)` أصلًا يرمي `AuthFailure` لأن registration غير مدعومة: [auth_remote_data_source.dart](/d:/android%20tog/elbayan/lib/features/auth/data/datasources/auth_remote_data_source.dart:67)

**الأثر**:

- وجود API surface غير موثوق
- صعوبة معرفة ما هو supported وما هو legacy

### 9. Checkout data layer لا تستخدم نفس abstraction الشبكية المستخدمة في بقية المشروع

الملف [lib/features/checkout/data/datasources/checkout_remote_datasource.dart](/d:/android%20tog/elbayan/lib/features/checkout/data/datasources/checkout_remote_datasource.dart:14) يعتمد على `Dio` مباشرة ويكتب endpoints داخله يدويًا.

بينما باقي أجزاء المشروع تعتمد أكثر على `ApiClient`.

**الأثر**:

- تكرار سلوك الشبكة
- inconsistency في interceptors / parsing / error handling
- زيادة تكلفة maintenance

## الملاحظات المعمارية العامة

## ما هو جيد حاليًا

- وجود `features` منفصلة
- وجود `core` واضح
- وجود بعض `repository` abstractions
- فصل مقبول بين widgets و pages في عدة أماكن
- استعمال `Equatable` و `Cubit` في أجزاء كثيرة

## ما يحتاج إعادة ضبط

- اعتماد موحد على `domain` الحقيقي
- تقليل اعتماد presentation على data models
- تفكيك الملفات العملاقة
- عزل flow-specific state عن app-wide state
- توحيد routing و dependency composition

## تقييم كل Feature

الدرجات هنا من `10`.

### 1. Auth — `6 / 10`

**إيجابيات**

- بنية واضحة نسبيًا
- Cubit بسيط وسهل الفهم
- Google sign-in flow موجود

**سلبيات**

- folder naming غير صحيح: `domin`
- repository / remote contracts فيها بقايا API غير مدعومة
- strings hardcoded في cubit مثل `Guest Login Successfully`: [auth_cubit.dart](/d:/android%20tog/elbayan/lib/features/auth/presentation/cubit/auth_cubit.dart:39)
- login screen ما زالت UI-heavy رغم أنها أقل خطورة من checkout

**الخلاصة**

Feature قابلة للعمل، لكن تحتاج cleanup واضح في contracts والدومين قبل أي توسع.

### 2. Cart — `7 / 10`

**إيجابيات**

- `CartCubit` بسيط ومفهوم: [cart_cubit.dart](/d:/android%20tog/elbayan/lib/features/cart/presentation/cubit/cart_cubit.dart:7)
- فصل السلة عن checkout أصبح أفضل من السابق
- responsibilities محدودة نسبيًا

**سلبيات**

- `cart_screen.dart` ما زال كبيرًا نسبيًا (`254` سطر)
- بعض naming والstate messaging ما زال بسيط أكثر من اللازم

**الخلاصة**

من أفضل features الحالية من ناحية الوضوح، لكنه يحتاج polish فقط.

### 3. Categories — `5.5 / 10`

**إيجابيات**

- UX filtering غني
- فصل نسبي لجزء من widgets

**سلبيات**

- معتمد بالكامل تقريبًا على `HomeCubit`
- `category_screen.dart` كبير (`440` سطر)
- feature ليست مستقلة state-wise

**الخلاصة**

Feature جيدة للمستخدم، لكنها architecturally تابعة لـ Home أكثر من اللازم.

### 4. Checkout — `3.5 / 10`

**إيجابيات**

- feature غنية
- فيها domain/usecases مقارنة بfeatures أخرى
- دعم guest / payment / map / pickup / delivery

**سلبيات**

- أكبر hotspot في المشروع
- page file عملاق جدًا
- cubit كبير
- local persistence + network orchestration + UI rendering في مكان واحد
- data source يستخدم `Dio` raw بدل الـ stack الموحدة

**الخلاصة**

أكثر Feature تحتاج refactor قبل أي توسع جديد.  
لو هتبدأ remediation plan، ابدأ من هنا.

### 5. Favorites — `7 / 10`

**إيجابيات**

- صغيرة وواضحة
- footprint محدود

**سلبيات**

- feature flagged وليست deeply integrated
- تحتاج التحقق من consistency مع باقي product favorite flows

**الخلاصة**

صغيرة ومقبولة، ليست مصدر قلق أولي.

### 6. Home — `4.5 / 10`

**إيجابيات**

- dynamic home concept جيد جدًا
- payload-driven sections فكرة ممتازة

**سلبيات**

- `home_screen.dart` كبير (`599` سطر)
- dynamic rendering + navigation + coupon card + inline model موجودين في ملف واحد: [home_screen.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/pages/home_screen.dart:157), [home_screen.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/pages/home_screen.dart:622)
- UI تعتمد على data models مباشرة
- `HomeCubit` overloaded جدًا

**الخلاصة**

منطقة قوية وظيفيًا لكن معقدة تنظيميًا، وتحتاج decomposition.

### 7. Main Screen — `6.5 / 10`

**إيجابيات**

- بسيطة نسبيًا
- navigation shell واضح

**سلبيات**

- تحميل بيانات features متعددة من shell نفسه يزيد coupling

**الخلاصة**

مقبولة، لكن يجب تقليل orchestration منها على المدى المتوسط.

### 8. More — `6.5 / 10`

**إيجابيات**

- screens بسيطة
- low-risk نسبيًا

**سلبيات**

- scattered structure
- بعض الملفات ما زالت page-heavy
- mix بين `more_screen.dart` و `presentation/pages/*`

**الخلاصة**

ليست مشكلة كبيرة حاليًا، لكن تحتاج توحيد style.

### 9. My Orders — `6 / 10`

**إيجابيات**

- UX واضح
- widgets مفصولة نسبيًا في order details

**سلبيات**

- استخدام `domin` بدل `domain`
- state management قديم نسبيًا مقارنة بباقي المشروع
- page + details hierarchy جيدة UI-wise لكن domain layering ضعيفة

**الخلاصة**

Feature مقبولة وظيفيًا، لكنها تحتاج naming cleanup وتوحيد layering.

### 10. Notifications — `2 / 10`

**الحالة**

- feature شبه stub
- ملف واحد فقط: model

**الخلاصة**

إما تُستكمل أو تُزال من تقييم readiness الحالي.

### 11. OnBoarding — `6 / 10`

**إيجابيات**

- معزولة نسبيًا
- لا تؤثر كثيرًا على business complexity

**سلبيات**

- `on_boarding.dart` كبير نسبيًا (`399` سطر)
- أقرب لملف UI monolith

### 12. Products — `5.5 / 10`

**إيجابيات**

- فيه decomposition جيد داخل `widgets/product_details/*`
- Cubit واضح نسبيًا

**سلبيات**

- `product_details_screen.dart` still stateful-heavy
- presentation تعتمد على `ProductDetails` data model مباشرة: [product_details_screen.dart](/d:/android%20tog/elbayan/lib/features/products/presentation/pages/product_details_screen.dart:14)
- models كبيرة جدًا، خاصة [product_details_model.dart](/d:/android%20tog/elbayan/lib/features/products/data/models/product_details_model.dart:1)

**الخلاصة**

متوسط إلى جيد، لكنه يحتاج entity mapping وتقليل coupling.

### 13. Profile — `6.5 / 10`

**إيجابيات**

- feature بسيطة نسبيًا
- Cubit مفهوم

**سلبيات**

- UI page متوسطة الكبر
- بعض logic التفاعلي موجود في page بدل abstraction أو widgets أصغر

### 14. Search — `5 / 10`

**إيجابيات**

- UX جيدة نسبيًا
- وجود `Debouncer`

**سلبيات**

- feature تعتمد على `HomeCubit` بدل state خاص بها: [search_screen.dart](/d:/android%20tog/elbayan/lib/features/search/presentation/pages/search_screen.dart:38)
- `search_screen.dart` كبير (`373` سطر)

**الخلاصة**

Search حاليًا ليست feature مستقلة معماريًا.

### 15. Stores — `5.5 / 10`

**إيجابيات**

- feature boundaries أفضل من غيرها
- store details flow واضح

**سلبيات**

- page تعتمد على data model مباشرة: [store_details_screen.dart](/d:/android%20tog/elbayan/lib/features/stores/presentation/pages/store_details_screen.dart:7)
- cubit state داخل نفس الملف مع cubit implementation: [store_details_cubit.dart](/d:/android%20tog/elbayan/lib/features/stores/presentation/cubit/store_details_cubit.dart:9)
- `dynamic productsResponse` في UI: [store_details_screen.dart](/d:/android%20tog/elbayan/lib/features/stores/presentation/pages/store_details_screen.dart:43)

**الخلاصة**

Feature جيدة بصريًا، لكنها تحتاج strongly typed presentation contract.

### 16. Valuation — `6 / 10`

**إيجابيات**

- صغيرة ومفهومة

**سلبيات**

- يبدو منفصلًا stylistically عن بقية المشروع
- محتاج alignment مع نفس patterns المعمارية

## ملاحظات خاصة بالتنظيم

### مؤشرات حجم الملفات

أكبر الملفات المؤثرة معماريًا:

- `checkout_screen.dart` — `1224` سطر
- `home_screen.dart` — `599` سطر
- `product_details_model.dart` — `474` سطر
- `category_screen.dart` — `440` سطر
- `on_boarding.dart` — `399` سطر
- `search_screen.dart` — `373` سطر
- `checkout_models.dart` — `362` سطر

### أكبر features من حيث الحجم

- `checkout` — `3393` سطر / `18` ملف
- `products` — `2442` سطر / `19` ملف
- `my_orders` — `2217` سطر / `21` ملف
- `stores` — `1782` سطر / `17` ملف
- `home` — `1677` سطر / `11` ملف

## الخطة المقترحة للإصلاح

## Phase 1 — قبل أي توسع جديد

1. تفكيك `checkout_screen.dart` إلى:
   - `checkout_customer_section.dart`
   - `checkout_fulfillment_section.dart`
   - `checkout_pickup_section.dart`
   - `checkout_delivery_manual_section.dart`
   - `checkout_delivery_map_section.dart`
   - `checkout_payment_section.dart`
   - `checkout_summary_section.dart`
   - `checkout_submit_controller.dart` أو usecase/orchestrator

2. تقليل مسؤوليات `CheckoutCubit`
   - location handling service
   - draft persistence service
   - quote orchestration service/usecase

3. فصل `Search` و `Categories` عن `HomeCubit`
   - `SearchCubit`
   - `CategoryListingCubit`

4. توحيد naming:
   - `domin` -> `domain`

5. منع presentation من استيراد data models مباشرة

## Phase 2 — تحسين clean architecture

1. إضافة `entities` لكل features الأساسية:
   - auth
   - products
   - stores
   - my_orders

2. إضافة `usecases` عند features التي ما زالت تعتمد على repository مباشرة من presentation

3. نقل screen-scoped cubits من `main.dart` إلى مستوى route/screen

4. توحيد networking عبر `ApiClient` abstraction

## Phase 3 — تحسين جودة الفريق والاستدامة

1. استخدام `gen_l10n`
2. تبني lint set صارم
3. تبني guideline رسمي:
   - max file size
   - ممنوع presentation تعتمد على data model
   - ممنوع cubit يدير أكثر من bounded context
   - naming conventions ثابتة

## التوصية النهائية

لو الهدف هو **إطلاق Production مستقر وقابل للنمو**:

- لا أنصح بإضافة features جديدة كبيرة قبل remediation sprint قصيرة
- أول Sprint يجب أن يركز على:
  - `checkout`
  - `home/search/categories`
  - `main.dart + injection_container.dart`

### الأولوية القصوى

1. `Checkout`
2. `HomeCubit` / `Search` / `Categories`
3. presentation-data coupling
4. naming + dependency composition

## Progress Update — 2026-05-21

تم تنفيذ دفعة أولى منخفضة المخاطرة من الخطة، مع الحفاظ على الـ flows الحالية:

1. `Auth`
   - إزالة surface غير مدعومة مثل `register` و `resetPassword` و `resendOtp` و `updateToken`
   - تنظيف العقود والتنفيذات المرتبطة بها
   - توحيد لوجو صفحات التحقق/الدخول عبر widget واحدة تعتمد على `settings.logoUrl`

2. `Routing / DI`
   - نقل `CheckoutCubit` و `ProductDetailsCubit` من `main.dart` إلى مستوى الـ route
   - تقليل الـ global state غير الضروري

3. `Checkout`
   - اعتماد مسار checkout واحد فقط تحت `features/checkout`
   - إزالة طلب `quote` التلقائي من تغييرات المدينة/الحي/الموقع
   - قصر `quote` على لحظة التأكيد النهائي قبل إرسال الطلب
   - تقليل حجم [checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart) من `1224` سطر إلى `978` سطر
   - استخراج مكونات UI مستقلة:
     - [checkout_section_card.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_section_card.dart)
     - [checkout_payment_section.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_payment_section.dart)
     - [checkout_summary_section.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_summary_section.dart)
     - [checkout_action_chip.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_action_chip.dart)
     - [checkout_delivery_mode_button.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_delivery_mode_button.dart)

4. `Home`
   - إخراج منطق الفلاتر المشتقة إلى:
     - [home_filter_helper.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/cubit/home_filter_helper.dart)
   - إخراج منطق الحصول على الموقع إلى:
     - [home_location_service.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/cubit/home_location_service.dart)
   - تقليل حجم [home_cubit.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/cubit/home_cubit.dart) من `305` سطر إلى `274` سطر
   - جعل `HomeCubit` أقل coupling مع `Geolocator` مباشرة

## Next Recommended Batch

1. تفكيك `CustomerInfo` و `Pickup/Delivery` sections من `checkout_screen.dart`
2. نقل draft persistence و address resolution helpers إلى services/view-model helpers مستقلة
3. فصل `HomeCubit` إلى state management مخصص لكل من:
   - `Home`
   - `Search`
   - `Categories`

---

إذا أردت، يمكن تحويل هذا التقرير في المرحلة التالية إلى:

- **Refactor roadmap لمدة 2-4 أسابيع**
- أو **Backlog tasks / Jira-style tickets**
- أو **Checklist تنفيذية Feature by Feature**

## Progress Update - 2026-05-22

Additional implementation progress completed after the first batch:

1. `Checkout`
   - Reduced [checkout_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/checkout_screen.dart) further to `549` lines.
   - Removed remaining compile errors and stale fallback code after widget extraction.
   - Cleaned unused imports and replaced most local `withOpacity` usages with `withValues`.
   - Rebuilt [checkout_customer_info_section.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_customer_info_section.dart) and [checkout_pickup_section.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/checkout_pickup_section.dart) with cleaner text/content handling.
   - Checkout analyze status is now clean except for one Mapbox deprecation info on `cameraOptions`.

2. `Home`
   - Extracted dynamic home-section rendering into:
     - [home_dynamic_section.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/widgets/home_dynamic_section.dart)
   - Reduced [home_screen.dart](/d:/android%20tog/elbayan/lib/features/home/presentation/pages/home_screen.dart) from `599` lines to `118` lines.
   - Moved section-specific UI for sliders, categories, products, brands, and coupons out of the page file.
   - Preserved the current runtime flow while making the page much easier to review and extend.

3. `Verification Snapshot`
   - `dart analyze` on the updated `home` and `checkout` presentation files passes without errors.
   - Current remaining analyzer note in this batch:
     - `checkout_pickup_section.dart`: one Mapbox API deprecation (`cameraOptions`)

4. `Location Picker`
   - Reduced [location_picker_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/location_picker_screen.dart) to `242` lines with cleaner structure.
   - Extracted:
     - [location_picker_search_bar.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/location_picker_search_bar.dart)
     - [location_picker_bottom_panel.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/location_picker_bottom_panel.dart)
   - Centralized transient feedback/snackbar handling inside the screen flow.

5. `Product Details`
   - Reduced [product_details_screen.dart](/d:/android%20tog/elbayan/lib/features/products/presentation/pages/product_details_screen.dart) to `112` lines.
   - Extracted the heavy product body composition into:
     - [product_details_content.dart](/d:/android%20tog/elbayan/lib/features/products/presentation/pages/product_details/widgets/product_details_content.dart)
   - Kept the add-to-cart and variant-selection behavior unchanged while making the page shell much lighter.

6. `Order Success`
   - Refactored [order_success_screen.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/pages/order_success_screen.dart) to use dedicated UI building blocks.
   - Added:
     - [order_success_card.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/order_success_card.dart)
     - [order_success_step.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/order_success_step.dart)
     - [order_success_detail_row.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/order_success_detail_row.dart)
     - [order_success_actions.dart](/d:/android%20tog/elbayan/lib/features/checkout/presentation/widgets/order_success_actions.dart)
   - Verified with `dart analyze` and no issues remain in the extracted order-success flow.
