# مشاركة الموقع في محادثات Roadik — 6 ديسمبر 2026

**تحديث 7 ديسمبر:** أُصلح الرجوع إلى الشات نفسه أثناء وجود التطبيق في الخلفية، وأُضيف منع محادثة النفس وتحسين زر الموقع وشاشة الاختيار. [تفاصيل الإصلاحات والتحقق](ROADIK_CHAT_LOCATION_FIXES_2026-12-07.md).

## النطاق المنفذ

- إرسال الموقع الحالي من داخل المحادثة كرابط Google Maps في رسالة نصية.
- استقبال رابط موقع يشاركه المستخدم من Google Maps إلى Roadik.
- اختيار محادثة مفتوحة، ثم مراجعة المسودة والضغط على إرسال.
- استقبال روابط النقاط الثابتة وروابط المشاركة المباشرة؛ Google Maps يدير التتبع والمدة وإيقاف المشاركة للرابط المباشر.
- استُخدمت واجهات الرسائل الموجودة؛ لا endpoint جديد ولا موديل ميديا أو موقع جديد مطلوب من الباك إند.

## رحلة الموقع الحالي

1. داخل المحادثة، يضغط المستخدم زر الموقع بجانب حقل الكتابة.
2. يختار «إرسال موقعي الحالي».
3. تُطلب قراءة GPS جديدة باستخدام `LocationRequest.userRefresh` وخدمة الموقع الموجودة، مع معالجة الإذن وإعدادات النظام.
4. يُنشأ رابط `https://www.google.com/maps/search/?api=1&query=LAT%2CLNG` بإحداثيات صحيحة.
5. يُوضع الرابط في مسودة المحادثة وتظهر معاينة لفتحه. إن كانت هناك رسالة لم تُرسل، يُطلب تأكيد استبدالها.
6. الضغط على إرسال يستخدم حقل `message` في API الرسائل المعتاد. جلب الموقع وحده لا يرسل رسالة.
7. المستلم يفتح بطاقة الموقع خارج Roadik. تبقى النقطة المرسلة ثابتة عند وقت الإرسال.

رفض الإذن أو فشل GPS لا ينتج نقطة افتراضية. لا تُرسل إحداثيات افتراضية للقاهرة أو موقع قديم بدلًا من القراءة المطلوبة.

## رحلة الموقع المباشر عبر Google Maps

1. داخل المحادثة يختار المستخدم «موقع مباشر عبر Google Maps».
2. تظهر تعليمات بدء المشاركة وتحديد مدتها في Google Maps، مع زر يستخدم رابط Google الرسمي لفتح مشاركة الموقع.
3. يبدأ المستخدم المشاركة المباشرة في تطبيق Google Maps، ثم يشارك الرابط إلى Roadik. نسخ الرابط ولصقه في المحادثة متاح أيضًا.
4. على Android، إذا كانت المحادثة التي بدأ منها المستخدم ما زالت مفتوحة وهي الشاشة الحالية، يعود الرابط لمسودتها مباشرة. خلاف ذلك تظهر شاشة الاختيار، مع تقديم المرجع المقترح خلال عشر دقائق.
5. يوضع الرابط في مسودة المحادثة الحالية أو المختارة؛ المستخدم يؤكد الإرسال بنفسه.
6. المستلم يضغط الرابط ويفتح Google Maps لمتابعة الموقع.

التطبيق يعرض عنوانًا عامًا «موقع على Google Maps». لا يستنتج أن رابطًا مختصرًا يمثل Live أو يعرض حالة «نشط الآن» أو عداد مدة لا يملك بياناتها.

بدء التتبع وإيقافه يتمان داخل Google Maps. لم يُنفذ تتبع GPS في خلفية Roadik أو إنشاء رابط Google Live تلقائيًا.

## Android

- أضيف استقبال `ACTION_SEND` لنوعي `text/plain` و`text/uri-list` في `AndroidManifest.xml`.
- `IncomingMapShareBridge.kt` يستقبل المشاركة عند بدء التطبيق أو وصول Intent جديد إلى التطبيق المفتوح.
- جسر `com.goroadik.app/map_sharing` يبقي المشاركة حتى تصبح واجهة التطبيق جاهزة، ثم يسلمها إلى شاشة اختيار المحادثة.
- يتعرف التطبيق على روابط HTTPS من مسارات Google Maps المحددة و`maps.app.goo.gl` و`goo.gl/maps`؛ يرفض النطاقات المشابهة والروابط ببيانات دخول أو منفذ غير معتاد.
- المشاركة المرفوضة تعرض رسالة واضحة؛ الإلغاء لا يرسل رسالة. قائمة الاختيار تشمل المحادثات المفتوحة من دوري buyer وowner مع إزالة التكرار والتحميل بالصفحات.
- إذا احتاج المستخدم تسجيل الدخول، يُحتفظ بسياق المشاركة وتعود الواجهة لاختيار المحادثة بعد نجاح الدخول.
- ظهور Roadik في قائمة المشاركة يحتاج تثبيت نسخة Android تحتوي هذه التعديلات. ترتيب التطبيق في قائمة النظام قد يختلف.

## iOS

أضيف هدف **`RoadikShare`** من نوع Share Extension، وأُدرج ضمن اعتماد Runner ومرحلة Embed App Extensions في إعدادات Debug وRelease وProfile.

- يقبل روابط الويب والنصوص من نافذة المشاركة.
- يعرض المحادثات المفتوحة مع البحث ثم تأكيد المستلم والرابط قبل الإرسال.
- يرسل من نافذة المشاركة نفسها باستخدام `POST /api/v1/chats/{reference}/messages`؛ لا يعتمد على فتح التطبيق الكامل تلقائيًا من Extension.
- يستخدم `SharingSessionStore.swift` مع Keychain مشترك لقراءة جلسة المستخدم. التوكن لا يُحفظ في UserDefaults ولا يُضمَّن في رابط الموقع.
- يحفظ App Group اللغة ومرجع المحادثة المقترحة فقط. مسح جلسة التطبيق يمسح نسخة التوكن المشتركة.
- احتُفظ بمجموعة Keychain الأصلية لـRunner أولًا في entitlements حتى يظل التخزين الآمن الحالي قابلًا للقراءة.
- إذا لم تتوفر جلسة صالحة، تطلب نافذة المشاركة فتح Roadik وتسجيل الدخول ثم إعادة المشاركة.
- لم تُضف مكتبة Google Maps أو dependency Flutter جديدة لهذه الميزة.

### إعداد التوقيع المطلوب على Mac

1. فتح `ios/Runner.xcworkspace` أو مشروع Xcode بحسب إعداد iOS الحالي للمشروع.
2. اختيار نفس Apple Development Team لهدفي `Runner` و`RoadikShare`.
3. تفعيل App Groups للهدفين وتسجيل المجموعة **`group.com.goroadik.app.sharing`** في حساب Apple Developer.
4. تفعيل Keychain Sharing للهدفين والتأكد من المجموعة المشتركة **`$(AppIdentifierPrefix)com.goroadik.app.sharing`** الموجودة في entitlements، مع بقاء مجموعة Runner الأصلية.
5. إنشاء ملفات التوقيع الملائمة، ثم بناء التطبيق وتثبيته على iPhone. فتح Roadik وتسجيل الدخول مرة واحدة لمزامنة جلسة المشاركة قبل تجربتها من Google Maps.

هذه خطوات توقيع وبناء iOS؛ لا يثبت فحص الملفات على Windows إتمامها.

## مواضع الكود

| الطبقة/السطح | الملفات |
|---|---|
| عقد رابط الموقع | `lib/features/chat/domain/entities/shared_map_link.dart` |
| عقد اختيار المحادثات | `lib/features/chat/domain/repositories/chat_sharing_repository.dart` |
| قراءة المحادثات | `lib/features/chat/data/repositories/chat_sharing_repository_impl.dart` و`lead_chat_api.dart` |
| واجهة المشاركة | `chat_location_actions.dart`, `chat_location_card.dart`, `location_recipient_screen.dart` |
| استقبال Android | `IncomingMapShareBridge.kt`, `MainActivity.kt`, `AndroidManifest.xml` |
| تنسيق الاستقبال والجلسة | `lib/core/sharing/data/` و`lib/core/sharing/presentation/` |
| مشاركة iOS | `ios/ShareExtension/`, `ios/Sharing/`, `ios/Runner/MapSharingChannel.swift` |
| الترجمات | `lib/core/localization/chat_location_strings.dart` بالعربية والإنجليزية |

قُسمت شاشة المحادثة الكبيرة إلى صفحة وState وView وHeader ومساعدات مستقلة، دون `part` أو `part of`. احتُفظ بمسار الديمو وقراءة الرسائل وتحديثاتها وإجراءات إنهاء المحادثة الموجودة.

## التحقق وحدوده

- نجح **23 اختبارًا** في التشغيل المجمع: 13 اختبارًا مخصصًا لرابط الموقع واختيار المحادثات وقراءة GPS ورفض الإذن والمسودة والإرسال النصي والمحادثة المغلقة واستقبال مشاركة تنتظر جاهزية التطبيق والاحتفاظ بالرابط عند انتهاء الجلسة، و7 اختبارات قائمة للمصادقة واستعادة الجلسة، و3 معاينات واجهة.
- نجحت **3 معاينات Flutter**: قائمة الخيارات بالعربية على 320×640، المحادثة الداكنة بالإنجليزية مع مساحة لوحة المفاتيح على 375×812، واختيار المحادثة بالعربية.
- التحليل الساكن النهائي للكود والاختبارات المرتبطة بالميزة: **No issues found**؛ السجل `.dart_tool/chat_location_analyze_verified.log`.
- فُحصت بنية مشروع Xcode كاملة، مراجع الملفات والهدف الجديد وتضمينه والإعدادات الثلاثة، وصحة plist وentitlements وAndroidManifest.
- نجح بناء **Android Debug لمعمارية arm64**: `BUILD SUCCESSFUL`، بإجمالي 454 مهمة Gradle. النسخة الحالية داخل `build/app/outputs/flutter-apk/app-debug.apk` و`build/app/outputs/apk/debug/app-debug.apk`. جرى التحقق من Manifest المدمج الذي يحتوي مستقبل المشاركة، ومن وجود `IncomingMapShareBridge` في DEX داخل APK، ووجود تطبيق Flutter ونسخة arm64 من المحرك. السجل `.dart_tool/chat_location_android_final.log`.
- مخرجات المعاينة المحلية داخل `build/qa/chat_location/`.
- سجل التشغيل المجمع: `.dart_tool/chat_location_verified.log`؛ الاختبارات محلية بواجهات API وخدمة موقع بديلة، وتشمل عدم إرسال الرابط قبل الضغط على إرسال.
- لا يوجد هاتف متصل وقت التنفيذ. لم يُجر اختبار GPS أو ظهور Roadik في قائمة مشاركة Google Maps على هاتف حقيقي، ولم يُجر إرسال رسالة حية إلى حساب مستخدم.
- بناء iOS والتوقيع وتجربة Extension على iPhone تتطلب Mac وXcode وإعداد الحساب المذكور أعلاه.

## مراجع التنفيذ

- [Google Maps URLs](https://developers.google.com/maps/documentation/urls/get-started)
- [مشاركة الموقع المباشر في Google Maps](https://support.google.com/maps/answer/15437054?co=GENIE.Platform%3DAndroid&hl=en)
- [استقبال المشاركة على Android](https://developer.android.com/training/sharing/receive)
- [Share Extensions على iOS](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/Share.html)
