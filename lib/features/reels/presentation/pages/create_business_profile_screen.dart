import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../widgets/roadik_top_header.dart';
import 'business_verification_screen.dart';

class CreateBusinessProfileScreen extends StatefulWidget {
  const CreateBusinessProfileScreen({super.key});

  @override
  State<CreateBusinessProfileScreen> createState() =>
      _CreateBusinessProfileScreenState();
}

class _CreateBusinessProfileScreenState
    extends State<CreateBusinessProfileScreen> {
  int _currentStep = 1; // 1 to 4

  // Step 1: Selected Business Type
  String _selectedBusinessType = 'مركز تلميع وبوليش';

  // Step 2: Business Details
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _sloganController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();

  // Step 3: Location & Contact
  String? _selectedGov;
  String? _selectedArea;
  final TextEditingController _streetAddressController =
      TextEditingController();
  final TextEditingController _mapSearchController = TextEditingController();
  final TextEditingController _branchPhoneController = TextEditingController();
  final TextEditingController _branchWhatsappController =
      TextEditingController();

  bool _inAppNotifications = true;
  bool _emailNotifications = true;
  bool _whatsappNotifications = false;

  // Step 4: Branding & Images
  bool _agreedToTerms = false;

  final List<String> _governorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'القليوبية',
    'الشرقية',
    'الدقهلية',
    'بورسعيد',
    'السويس',
    'البحيرة',
    'الغربية',
    'المنوفية',
    'دمياط',
    'كفر الشيخ',
    'الفيوم',
    'بني سويف',
    'المنيا',
    'أسيوط',
    'سوهاج',
    'قنا',
    'الأقصر',
    'أسوان',
    'البحر الأحمر',
    'مطروح',
  ];

  final Map<String, List<String>> _areasByGov = {
    'القاهرة': [
      'المعادي',
      'مدينة نصر',
      'التجمع الخامس',
      'مصر الجديدة',
      'وسط البلد',
      'الشروق',
      'الرحاب',
      'المقطم',
      'حلوان',
    ],
    'الجيزة': [
      'الشيخ زايد',
      '6 أكتوبر',
      'الدقي',
      'المهندسين',
      'الهرم',
      'فيصل',
      'العجوزة',
      'حدائق الأهرام',
    ],
    'الإسكندرية': [
      'سموحة',
      'ستانلي',
      'ميامي',
      'المنشية',
      'العجمي',
      'سيدي جابر',
      'لوران',
      'محرم بك',
    ],
  };

  final List<Map<String, dynamic>> _businessCategories = [
    {
      'id': 'roadik',
      'title': 'Roadik',
      'image': 'assets/images/categories/cat_vehicles.webp',
      'isBrand': true,
    },
    {
      'id': 'wrapping',
      'title': 'رابينج',
      'image': 'assets/images/reels/reel_ppf.webp',
    },
    {
      'id': 'upholstery',
      'title': 'فرش وتنجيد',
      'image': 'assets/images/categories/cat_accessories.webp',
    },
    {
      'id': 'showroom',
      'title': 'معرض سيارات',
      'image': 'assets/images/reels/reel_new_cars.webp',
    },
    {
      'id': 'rental',
      'title': 'مكتب تأجير سيارات',
      'image': 'assets/images/reels/reel_used_cars.webp',
    },
    {
      'id': 'mechanic',
      'title': 'ورشة ميكانيكا',
      'image': 'assets/images/reels/reel_maintenance.webp',
    },
    {
      'id': 'electrical',
      'title': 'كهرباء سيارات',
      'image': 'assets/images/reels/reel_electrical.webp',
    },
    {
      'id': 'suspension',
      'title': 'ورشة عفشة',
      'image': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'winch',
      'title': 'ونش',
      'image': 'assets/images/reels/reel_roadside.webp',
    },
    {
      'id': 'mobile_battery',
      'title': 'بطارية متنقلة',
      'image': 'assets/images/reels/reel_batteries.webp',
    },
    {
      'id': 'fuel_delivery',
      'title': 'توصيل وقود',
      'image': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'mobile_tire',
      'title': 'بنشر متنقل',
      'image': 'assets/images/categories/cat_tires_batteries.webp',
    },
    {
      'id': 'car_wash',
      'title': 'مغسلة سيارات',
      'image': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'nano_ceramic',
      'title': 'مركز نانو سيراميك',
      'image': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'protection_film',
      'title': 'مركز أفلام حماية',
      'image': 'assets/images/reels/reel_ppf.webp',
    },
    {
      'id': 'polishing',
      'title': 'مركز تلميع وبوليش',
      'image': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'tinting',
      'title': 'مركز تظليل',
      'image': 'assets/images/reels/reel_ppf.webp',
    },
    {
      'id': 'tires_shop',
      'title': 'محل إطارات',
      'image': 'assets/images/categories/cat_tires_batteries.webp',
    },
    {
      'id': 'batteries_shop',
      'title': 'محل بطاريات',
      'image': 'assets/images/reels/reel_batteries.webp',
    },
    {
      'id': 'wheel_align',
      'title': 'مركز ضبط زوايا',
      'image': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'oil_filters',
      'title': 'مركز زيوت وفلاتر',
      'image': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'accessories_shop',
      'title': 'محل اكسسوارات',
      'image': 'assets/images/categories/cat_accessories.webp',
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _sloganController.dispose();
    _aboutController.dispose();
    _streetAddressController.dispose();
    _mapSearchController.dispose();
    _branchPhoneController.dispose();
    _branchWhatsappController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final validationMessage = switch (_currentStep) {
      2 =>
        _nameController.text.trim().isEmpty
            ? AppStrings.businessNameRequired
            : null,
      3 =>
        _selectedGov == null ||
                _selectedArea == null ||
                (_branchPhoneController.text.trim().isEmpty &&
                    _branchWhatsappController.text.trim().isEmpty)
            ? AppStrings.businessLocationContactRequired
            : null,
      4 => !_agreedToTerms ? AppStrings.businessTermsRequired : null,
      _ => null,
    };
    if (validationMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(validationMessage.tr(context))));
      return;
    }
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _submitForm();
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      Navigator.maybePop(context);
    }
  }

  void _submitForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusinessVerificationScreen(
          businessType: _selectedBusinessType,
          businessName: _nameController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            const RoadikTopHeader(showBack: true),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  // Breadcrumb Navigation (Screenshot 8)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'النشاط التجاري',
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.grey,
                            size: 16.sp,
                          ),
                        ),
                        Text(
                          'إنشاء الملف التجاري',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Screen Title & Subtitle
                  Text(
                    'إنشاء الملف التجاري',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'خطوات قليلة لإدراج نشاطك التجاري والوصول إلى العملاء.',
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 16.h),

                  // 4-Step Stepper Header Card (Screenshots 8 & 10)
                  _buildStepperCard(),
                  SizedBox(height: 16.h),

                  // Dynamic Step Content
                  if (_currentStep == 1)
                    _buildStep1Type()
                  else if (_currentStep == 2)
                    _buildStep2Details()
                  else if (_currentStep == 3)
                    _buildStep3Location()
                  else
                    _buildStep4Branding(),
                ],
              ),
            ),

            // Persistent Bottom Action Buttons (Screenshot 9, 10, etc.)
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  // 4-Step Stepper Widget
  Widget _buildStepperCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepCircle(1, 'النوع'),
              _buildStepDivider(1),
              _buildStepCircle(2, 'تفاصيل النشاط ...'),
              _buildStepDivider(2),
              _buildStepCircle(3, 'الموقع والاتصال'),
              _buildStepDivider(3),
              _buildStepCircle(4, 'العلامة التجارية...'),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'الخطوة $_currentStep من 4',
            style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, String label) {
    final isDone = _currentStep > step;
    final isCurrent = _currentStep == step;

    return Column(
      children: [
        Container(
          width: 32.r,
          height: 32.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone
                ? const Color(0xFF0F766E)
                : isCurrent
                ? Colors.white
                : const Color(0xFF1C212B),
            border: Border.all(
              color: isDone
                  ? const Color(0xFF14B8A6)
                  : isCurrent
                  ? Colors.white
                  : Colors.white24,
              width: 1.5,
            ),
          ),
          child: Center(
            child: isDone
                ? Icon(Icons.check_rounded, color: Colors.white, size: 18.sp)
                : Text(
                    '$step',
                    style: TextStyle(
                      color: isCurrent ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: TextStyle(
            color: isCurrent ? Colors.white : Colors.grey,
            fontSize: 10.sp,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider(int step) {
    final isCompleted = _currentStep > step;
    return Expanded(
      child: Container(
        height: 2.h,
        margin: EdgeInsets.only(bottom: 20.h, left: 4.w, right: 4.w),
        color: isCompleted ? const Color(0xFF14B8A6) : Colors.white12,
      ),
    );
  }

  // STEP 1: Type Selection Grid (Screenshot 8 & 9)
  Widget _buildStep1Type() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نوع نشاطك التجاري',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'اختر الفئة التي تصف عملك بشكل أفضل.',
            style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
          ),
          SizedBox(height: 16.h),

          Row(
            children: [
              Text(
                'نوع النشاط التجاري',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' *',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'اختر النشاط الأكثر توافقًا مع نشاطك التجاري.',
            style: TextStyle(color: Colors.grey, fontSize: 11.sp),
          ),
          SizedBox(height: 14.h),

          // 3-Column Grid of 22 items
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _businessCategories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final cat = _businessCategories[index];
              final isSelected = _selectedBusinessType == cat['title'];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedBusinessType = cat['title'];
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B202B),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.roadikYellow
                          : Colors.white12,
                      width: isSelected ? 2.5 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.roadikYellow.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      // Photo thumbnail / Brand box
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10.r),
                          ),
                          child: cat['isBrand'] == true
                              ? Container(
                                  color: const Color(0xFF1E232F),
                                  child: Center(
                                    child: Text(
                                      'R',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28.sp,
                                      ),
                                    ),
                                  ),
                                )
                              : Image.asset(
                                  cat['image'],
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey.shade900,
                                    child: const Icon(
                                      Icons.directions_car_rounded,
                                      color: Colors.white24,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      // Title Text
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 6.h,
                        ),
                        child: Text(
                          cat['title'],
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.roadikYellow
                                : Colors.white,
                            fontSize: 10.5.sp,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // STEP 2: Business Details (Screenshot 10)
  Widget _buildStep2Details() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'أخبر العملاء عن نشاطك التجاري',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'يظهر هذا في ملفك الشخصي العام وفي نتائج البحث.',
            style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
          ),
          SizedBox(height: 20.h),

          // 1. Business Name *
          Row(
            children: [
              Text(
                'اسم النشاط التجاري',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' *',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          _buildTextField(
            controller: _nameController,
            hint: 'مثال: مركز النخبة لتلميع وبوليش السيارات',
          ),
          SizedBox(height: 18.h),

          // 2. Slogan (Optional)
          Text(
            'الشعار النصي (اختياري)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildTextField(
            controller: _sloganController,
            hint: 'عبارة قصيرة تصف خدمتك',
          ),
          SizedBox(height: 18.h),

          // 3. About Business (Optional)
          Text(
            'عن نشاطك التجاري (اختياري)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildTextField(
            controller: _aboutController,
            hint:
                'أخبر العملاء بخبرتك، الخدمات المميزة، والضمانات التي تقدمها...',
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  // STEP 3: Location & Contact (Screenshots 1, 2, 3, 4)
  Widget _buildStep3Location() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (Screenshot 1)
          Text(
            'أين يمكن للعملاء العثور عليك والوصول إليك؟',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.5.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'يظهر فرعك الأول في ملفك الشخصي العام مع أزرار الاتصال الخاصة بك. بإمكانك إضافة المزيد من الفروع لاحقًا.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.5.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 20.h),

          // 1. Governorate Dropdown (Screenshot 1)
          Text(
            'المحافظة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildDropdown(
            value: _selectedGov,
            hint: 'اختر المحافظة',
            items: _governorates,
            onChanged: (val) {
              setState(() {
                _selectedGov = val;
                _selectedArea = null;
              });
            },
          ),
          SizedBox(height: 16.h),

          // 2. Area Dropdown * (Screenshot 1)
          Row(
            children: [
              Text(
                'المنطقة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' *',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          _buildDropdown(
            value: _selectedArea,
            hint: 'اختر المنطقة',
            items: _areasByGov[_selectedGov ?? 'القاهرة'] ?? ['كل المناطق'],
            onChanged: (val) => setState(() => _selectedArea = val),
          ),
          SizedBox(height: 16.h),

          // 3. Street Address (Optional) (Screenshot 1 & 2)
          Text(
            'عنوان الشارع (اختياري)',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildTextField(
            controller: _streetAddressController,
            hint: 'المبنى والشارع وأقرب معلم',
            maxLines: 3,
          ),
          SizedBox(height: 24.h),

          // 4. Map Location Section (Screenshot 2 & 3)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'موقع الخريطة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'اختر الحي، وأدخل عنوان الشارع، ثم اضبط الدبوس بدقة على الخريطة.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11.sp,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              // Dark Red Button: وضع دبوس من العنوان (Screenshot 2)
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'تم ضبط الدبوس تلقائيًا حسب العنوان المدخل',
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF381418),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: AppColors.roadikRed.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'وضع دبوس من العنوان',
                    style: TextStyle(
                      color: const Color(0xFFF87171),
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Search Field: ابحث عن مكان أو عنوان... (Screenshot 2)
          _buildTextField(
            controller: _mapSearchController,
            hint: 'ابحث عن مكان أو عنوان...',
          ),
          SizedBox(height: 10.h),

          // Action Buttons: [بحث] and [استخدم موقعي] (Screenshot 2)
          Row(
            children: [
              // Red Button: بحث
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 38.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roadikRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {},
                    child: Text(
                      'بحث',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Red Button: استخدم موقعي with Location Icon
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 38.h,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.roadikRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديد موقعك الحالي بنجاح'),
                        ),
                      );
                    },
                    icon: Icon(Icons.location_on_outlined, size: 16.sp),
                    label: Text(
                      'استخدم موقعي',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Map Preview Box (Screenshot 2 & 3)
          ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              height: 160.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2430),
                border: Border.all(color: Colors.white12),
              ),
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/categories/cat_vehicles.webp',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: const Color(0xFF232936)),
                  ),
                  Container(color: Colors.black.withValues(alpha: 0.35)),
                  // Center Location Pin
                  Center(
                    child: Icon(
                      Icons.location_pin,
                      color: AppColors.roadikRed,
                      size: 36.sp,
                    ),
                  ),
                  // Map Hint & Attribution (Screenshot 3)
                  Positioned(
                    top: 12.h,
                    left: 0,
                    right: 0,
                    child: Text(
                      'Use two fingers to move the map',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8.h,
                    left: 10.w,
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Colors.white70,
                          size: 14.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'mapbox',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),

          // 5. Branch Phone (Screenshot 3)
          Text(
            'هاتف الفرع',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildPhoneField(
            controller: _branchPhoneController,
            hint: 'أدخل رقم الهاتف',
          ),
          SizedBox(height: 4.h),
          Text(
            'يُعرض في ملفك الشخصي العام عندما يكون هذا الفرع رئيسيًا.',
            style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
          ),
          SizedBox(height: 16.h),

          // 6. Branch WhatsApp (Screenshot 3 & 4)
          Text(
            'واتساب الفرع',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          _buildPhoneField(
            controller: _branchWhatsappController,
            hint: 'أدخل رقم الهاتف',
          ),
          SizedBox(height: 4.h),
          Text(
            'يُستخدم لأزرار التواصل عبر واتساب من الريلات وملفك الشخصي.',
            style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
          ),
          SizedBox(height: 22.h),

          // 7. Lead Notifications Settings Card (Screenshot 4)
          Text(
            'تنبيهات العملاء المحتملين',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'عندما يتواصل شخص بشأن إعلان أو ملف شخصي.',
            style: TextStyle(color: Colors.grey, fontSize: 11.sp),
          ),
          SizedBox(height: 10.h),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFF1B202B),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFF283142)),
            ),
            child: Column(
              children: [
                // Item 1: تنبيهات داخل التطبيق
                _buildNotificationToggle(
                  title: 'تنبيهات داخل التطبيق',
                  subtitle: 'العرض في جرس الإشعارات وصندوق الوارد هذا.',
                  value: _inAppNotifications,
                  onChanged: (val) =>
                      setState(() => _inAppNotifications = val ?? false),
                ),
                const Divider(color: Color(0xFF283142), height: 1),

                // Item 2: نصوص البريد الإلكتروني
                _buildNotificationToggle(
                  title: 'نصوص البريد الإلكتروني',
                  subtitle:
                      'أرسل نسخة إلى aboyasser0102381@gmail.com عند حدوث شيء مهم.',
                  value: _emailNotifications,
                  onChanged: (val) =>
                      setState(() => _emailNotifications = val ?? false),
                ),
                const Divider(color: Color(0xFF283142), height: 1),

                // Item 3: تنبيهات واتساب
                _buildNotificationToggle(
                  title: 'تنبيهات واتساب',
                  subtitle: 'أضف رقم هاتف إلى حسابك لتفعيل تنبيهات واتساب.',
                  value: _whatsappNotifications,
                  onChanged: (val) =>
                      setState(() => _whatsappNotifications = val ?? false),
                ),
              ],
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'يمكنك تغيير هذه في أي وقت في إعدادات الإشعارات.',
            style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
          ),
        ],
      ),
    );
  }

  // STEP 4: Branding & Images (Screenshot 5)
  Widget _buildStep4Branding() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (Screenshot 5)
          Text(
            'أضف علامتك التجارية وتقييمك',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'ارفع الصور الآن أو تخطّ وأضفها لاحقًا من إعدادات ملفك الشخصي.',
            style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
          ),
          SizedBox(height: 20.h),

          Text(
            'صور العلامة التجارية',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),

          // Logo Uploader: 1:1 • أفلت أو انقر (Screenshot 5 & Screenshot 1)
          Text(
            'الشعار',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 120.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1B202B),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: const Color(0xFF2B3344), width: 1.2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.crop_original_rounded,
                    color: Colors.grey,
                    size: 36.sp,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    '1:1 • أفلت أو انقر',
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'شعار مربع يُعرض في البطاقات وملفك الشخصي العام.',
            style: TextStyle(color: Colors.white70, fontSize: 11.5.sp),
          ),
          SizedBox(height: 2.h),
          Text(
            'نسبة ثابتة 1:1 • الحد الأدنى 256×256 • المفضل 512 × 512 • الحد الأقصى 5 ميغابايت',
            style: TextStyle(color: Colors.grey, fontSize: 10.sp),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              onPressed: () {},
              child: Text(
                'رفع الشعار',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
              ),
            ),
          ),
          SizedBox(height: 24.h),

          // Cover Photo Uploader: 9:4 • أفلت أو انقر (Screenshot 1)
          Text(
            'صورة الغلاف',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () {},
            child: Container(
              height: 130.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1B202B),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: const Color(0xFF2B3344), width: 1.2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Colors.grey,
                    size: 36.sp,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    '9:4 • أفلت أو انقر',
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'بانر عريض في أعلى صفحة نشاطك التجاري العامة.',
            style: TextStyle(color: Colors.white70, fontSize: 11.5.sp),
          ),
          SizedBox(height: 2.h),
          Text(
            'نسبة ثابتة 9:4 • الحد الأدنى 450×200 • المفضل 900 × 400 • الحد الأقصى 8 ميغابايت',
            style: TextStyle(color: Colors.grey, fontSize: 10.sp),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              onPressed: () {},
              child: Text(
                'رفع الغلاف',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
              ),
            ),
          ),
          SizedBox(height: 24.h),

          // Card: المراجعة قبل الإنشاء (Screenshot 1 & 2)
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: const Color(0xFF1B202B),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFF2B3344), width: 1.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المراجعة قبل الإنشاء',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 14.h),

                // Business Type
                Text(
                  'نوع النشاط التجاري',
                  style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  _selectedBusinessType,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),

                // Business Name
                Text(
                  'اسم النشاط التجاري',
                  style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  _nameController.text.isNotEmpty ? _nameController.text : '—',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),

                // Phone
                Text(
                  'رقم الاتصال',
                  style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  _branchPhoneController.text.isNotEmpty
                      ? _branchPhoneController.text
                      : '—',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 14.h),

                // Profile Link Info
                Text(
                  'رابط الملف الشخصي',
                  style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                ),
                SizedBox(height: 3.h),
                Text(
                  'أُنشئ تلقائيًا من اسم نشاطك التجاري. يمكنك تخصيصه لاحقًا في إعدادات الملف الشخصي.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.sp,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Terms Checkbox
          Row(
            children: [
              Checkbox(
                value: _agreedToTerms,
                activeColor: AppColors.roadikYellow,
                checkColor: Colors.black,
                onChanged: (val) =>
                    setState(() => _agreedToTerms = val ?? false),
              ),
              Expanded(
                child: Text(
                  'أوافق على الشروط والأحكام الخاصة بالأعمال والأنشطة التجارية في شبكة روديك Roadik.',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5.sp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bottom Buttons Row (Screenshot 9, 10, etc.)
  Widget _buildBottomButtons() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: const BoxDecoration(
        color: Color(0xFF0C0E12),
        border: Border(top: BorderSide(color: Color(0xFF262C3A), width: 1)),
      ),
      child: Row(
        children: [
          // Left Action (Cancel / Back) -> Red Button
          Expanded(
            child: SizedBox(
              height: 44.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.roadikRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _prevStep,
                child: Text(
                  _currentStep == 1 ? 'إلغاء' : 'رجوع',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),

          // Right Action (Continue / Submit) -> Yellow Button
          Expanded(
            child: SizedBox(
              height: 44.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.roadikYellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  elevation: 0,
                ),
                onPressed: _nextStep,
                child: Text(
                  _currentStep == 4 ? 'إنشاء الملف التجاري' : 'متابعة',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B202B),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFF2B3344), width: 1.0),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(color: Colors.white, fontSize: 13.sp),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey, fontSize: 12.sp),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildPhoneField({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B202B),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFF2B3344), width: 1.0),
      ),
      child: Row(
        children: [
          // +20 Prefix Box (Screenshot 3)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: const BoxDecoration(
              color: Color(0xFF232A38),
              borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
            ),
            child: Text(
              '+20',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: Colors.grey, fontSize: 12.sp),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14.w,
                  vertical: 12.h,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1B202B),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFF2B3344), width: 1.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
          isExpanded: true,
          dropdownColor: const Color(0xFF1B202B),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.grey,
          ),
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildNotificationToggle({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            activeColor: const Color(0xFF3B82F6),
            checkColor: Colors.white,
            side: const BorderSide(color: Colors.grey, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
            onChanged: onChanged,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10.5.sp,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
