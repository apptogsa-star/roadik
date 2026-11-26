import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _model = TextEditingController();

  String? _selectedGovernorate;
  String? _selectedMake;
  final Set<String> _selectedInterests = {};
  bool _hydrated = false;

  static const List<String> _egyptGovernorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'الشرقية',
    'الدقهلية',
    'القليوبية',
    'المنوفية',
    'الغربية',
    'كفر الشيخ',
    'البحيرة',
    'دمياط',
    'بورسعيد',
    'الإسماعيلية',
    'السويس',
    'شمال سيناء',
    'جنوب سيناء',
    'بني سويف',
    'الفيوم',
    'المنيا',
    'أسيوط',
    'سوهاج',
    'قنا',
    'الأقصر',
    'أسوان',
    'البحر الأحمر',
    'الوادي الجديد',
    'مطروح',
  ];

  static const List<String> _popularCarMakes = [
    'تويوتا',
    'هيونداي',
    'كيا',
    'مرسيدس بنز',
    'بي إم دبليو',
    'نيسان',
    'إم جي',
    'شيري',
    'ميتسوبيشي',
    'سكودا',
    'فولكس فاجن',
    'أودي',
    'رينو',
    'شيفروليه',
    'بيجو',
    'فيات',
    'سوزوكي',
    'فورد',
    'هوندا',
    'سوبارو',
  ];

  static const Map<String, List<String>> _popularCarModels = {
    'تويوتا': ['كورولا', 'كامري', 'ياريس', 'لاند كروزر', 'فورتشنر', 'هايلكس', 'RAV4'],
    'هيونداي': ['إلنترا', 'توسان', 'أكسنت', 'كريتا', 'سوناتا', 'سانتافي', 'i10', 'i20'],
    'كيا': ['سيراتو', 'سبورتاج', 'بيكانتو', 'سيلتوس', 'سورينتو', 'كارنز', 'كيه 5'],
    'مرسيدس بنز': ['C-Class', 'E-Class', 'S-Class', 'GLC', 'GLE', 'A-Class', 'CLA'],
    'بي إم دبليو': ['الفئة 3', 'الفئة 5', 'الفئة 7', 'X3', 'X5', 'X6'],
    'نيسان': ['صني', 'قشقاي', 'سنترا', 'باترول', 'جوك', 'إكس تريل'],
    'إم جي': ['MG 5', 'MG 6', 'MG ZS', 'MG RX5', 'MG One', 'MG HS', 'MG 4'],
    'شيري': ['تيجو 7', 'تيجو 8', 'أريزو 5', 'تيجو 3', 'تيجو 4 برو'],
    'ميتسوبيشي': ['لانسر', 'إكليبس كروس', 'إكسباندر', 'باجيرو', 'أتراج'],
    'سكودا': ['أوكتافيا', 'كودياك', 'سوبرب', 'كاميك', 'كاروك'],
    'فولكس فاجن': ['تيجوان', 'جولف', 'باسات', 'بولو', 'طوارق'],
    'أودي': ['A4', 'A6', 'Q3', 'Q5', 'Q7', 'Q8'],
    'رينو': ['ميجان', 'داستر', 'كادجار', 'لوجان', 'ستيب واي'],
    'شيفروليه': ['أوبترا', 'أفيو', 'كابتيفا', 'ماليبو', 'كروز'],
    'بيجو': ['3008', '5008', '2008', '508', '301'],
    'فيات': ['تيبو', '500', 'بونتو'],
    'سوزوكي': ['سويفت', 'سياز', 'ديزاير', 'فيتارا', 'إرتيجا', 'بالينو'],
    'فورد': ['فوكس', 'فييستا', 'إيكوسبورت', 'كوجا'],
    'هوندا': ['سيفيك', 'أكورد', 'CR-V', 'HR-V'],
    'سوبارو': ['إمبريزا', 'XV', 'فورستر'],
  };

  static const List<String> _allAutomotiveInterests = [
    'سيارات جديدة',
    'سيارات مستعملة',
    'تأجير سيارات',
    'صيانة دورية',
    'ميكانيكا وعمرة',
    'كهرباء وإلكترونيات',
    'تكييف وتبريد',
    'عفشة ومساعدين',
    'ونش وإنقاذ طريق',
    'بطارية متنقلة وكهرباء',
    'غسيل متنقل ودليفري',
    'نانو سيراميك',
    'أفلام حماية PPF',
    'تلميع وبولش',
    'إطارات وضبط زوايا',
    'جنوط سبور',
    'زيوت وفلاتر',
    'سمكرة ودهان فرن',
    'فحص وتشخيص كمبيوتر',
    'قطع غيار أصلية',
    'قطع غيار استيراد',
    'كماليات وإكسسوارات',
    'تنجيد وفرش جلد',
    'زجاج وفيميه عازل',
    'صوتيات وشاشات',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<ProfileCubit>().state is! ProfileLoaded) {
        context.read<ProfileCubit>().loadProfile();
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _model.dispose();
    super.dispose();
  }

  void _hydrate(ProfileLoaded state) {
    if (_hydrated) return;
    _name.text = state.user.name;
    _email.text = state.user.email;
    _phone.text = state.user.phone;

    final prefs = state.user.preferences;
    if (prefs != null) {
      final city = prefs['city']?.toString();
      if (city != null && _egyptGovernorates.contains(city)) {
        _selectedGovernorate = city;
      }
      final make = prefs['vehicle_make']?.toString();
      if (make != null) {
        _selectedMake = make;
      }
      final model = prefs['vehicle_model']?.toString();
      if (model != null) {
        _model.text = model;
      }
      final rawInterests = prefs['interests'];
      if (rawInterests is List) {
        for (final item in rawInterests) {
          final str = item.toString().trim();
          if (str.isNotEmpty) _selectedInterests.add(str);
        }
      }
    }
    _hydrated = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final preferences = <String, dynamic>{
      if (_selectedGovernorate != null) 'city': _selectedGovernorate,
      if (_selectedMake != null) 'vehicle_make': _selectedMake,
      if (_model.text.trim().isNotEmpty) 'vehicle_model': _model.text.trim(),
      'interests': _selectedInterests.toList(),
    };

    await context.read<ProfileCubit>().updateProfile(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      preferences: preferences,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = AppPreferences().isLoggedIn;
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: AppStrings.editProfileTitle.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: !loggedIn
          ? RoadikGuestPlaceholder(
              icon: Icons.person_outline_rounded,
              title: AppStrings.editProfileTitle.tr(context),
              message: AppStrings.guestModeMessage.tr(context),
            )
          : BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {
                if (state is ProfileError) {
                  AppToast.showError(context, state.message);
                } else if (state is ProfileUpdateSuccess) {
                  AppToast.showSuccess(
                    context,
                    AppStrings.profileUpdatedSuccessfully.tr(context),
                  );
                }
              },
              builder: (context, state) {
                final loaded = switch (state) {
                  ProfileLoaded value => value,
                  ProfileUpdateSuccess value => ProfileLoaded(user: value.user),
                  ProfileError(:final lastUser?) => ProfileLoaded(
                    user: lastUser,
                  ),
                  _ => null,
                };
                if (loaded == null) {
                  return _buildEditProfileShimmer(context, c);
                }
                _hydrate(loaded);

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    children: [
                      // ─── AVATAR UPLOAD SECTION ──────────────────────────
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.roadikYellow,
                                  width: 2.0,
                                ),
                              ),
                              child: UserAvatar(
                                imageUrl: loaded.user.image,
                                radius: 46.r,
                                isLoading: loaded.isImageUpdating,
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: Material(
                                color: AppColors.roadikYellow,
                                shape: const CircleBorder(),
                                elevation: 2,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: loaded.isImageUpdating
                                      ? null
                                      : () => context.read<ProfileCubit>().uploadAvatar(),
                                  child: Padding(
                                    padding: EdgeInsets.all(8.r),
                                    child: Icon(
                                      Icons.camera_alt_rounded,
                                      size: 17.r,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // ─── CARD 1: PERSONAL INFORMATION ───────────────────
                      _buildCard(
                        context,
                        title: AppStrings.personalAccount.tr(context),
                        icon: Icons.person_rounded,
                        child: Column(
                          children: [
                            _buildTextField(
                              context,
                              controller: _name,
                              label: AppStrings.name.tr(context),
                              icon: Icons.badge_outlined,
                              validator: (val) => (val ?? '').trim().isEmpty
                                  ? AppStrings.requiredField.tr(context)
                                  : null,
                            ),
                            SizedBox(height: 14.h),
                            _buildTextField(
                              context,
                              controller: _phone,
                              label: AppStrings.phoneLabel.tr(context),
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                            SizedBox(height: 14.h),
                            // Read-only Email
                            _buildTextField(
                              context,
                              controller: _email,
                              label: AppStrings.email.tr(context),
                              icon: Icons.email_outlined,
                              readOnly: true,
                              suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // ─── CARD 2: FEED PREFERENCES ───────
                      _buildCard(
                        context,
                        title: AppStrings.feedPreferences.tr(context),
                        icon: Icons.tune_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Governorate
                            Text(
                              AppStrings.preferredGovernorate.tr(context),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            _buildDropdownContainer(
                              context,
                              child: DropdownButton<String>(
                                value: _selectedGovernorate,
                                hint: Text(
                                  'اختر المحافظة المفضلة',
                                  style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                                ),
                                isExpanded: true,
                                dropdownColor: c.surfaceSecondary,
                                underline: const SizedBox.shrink(),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.roadikYellow),
                                style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                                items: _egyptGovernorates.map((gov) {
                                  return DropdownMenuItem<String>(
                                    value: gov,
                                    child: Text(gov),
                                  );
                                }).toList(),
                                onChanged: (val) => setState(() => _selectedGovernorate = val),
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Preferred Vehicle Brand
                            Text(
                              AppStrings.preferredCarBrand.tr(context),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            _buildDropdownContainer(
                              context,
                              child: DropdownButton<String>(
                                value: _selectedMake != null && _popularCarMakes.contains(_selectedMake)
                                    ? _selectedMake
                                    : null,
                                hint: Text(
                                  'اختر ماركة السيارة المفضلة',
                                  style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                                ),
                                isExpanded: true,
                                dropdownColor: c.surfaceSecondary,
                                underline: const SizedBox.shrink(),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.roadikYellow),
                                style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                                items: _popularCarMakes.map((make) {
                                  return DropdownMenuItem<String>(
                                    value: make,
                                    child: Text(make),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedMake = val;
                                    if (val != null && _popularCarModels[val] != null) {
                                      if (!_popularCarModels[val]!.contains(_model.text)) {
                                        _model.clear();
                                      }
                                    }
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Preferred Vehicle Model
                            Text(
                              AppStrings.preferredCarModel.tr(context),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            if (_selectedMake != null && _popularCarModels.containsKey(_selectedMake))
                              _buildDropdownContainer(
                                context,
                                child: DropdownButton<String>(
                                  value: _model.text.isNotEmpty && _popularCarModels[_selectedMake]!.contains(_model.text)
                                      ? _model.text
                                      : null,
                                  hint: Text(
                                    'اختر موديل السيارة (${_selectedMake!})',
                                    style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                                  ),
                                  isExpanded: true,
                                  dropdownColor: c.surfaceSecondary,
                                  underline: const SizedBox.shrink(),
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.roadikYellow),
                                  style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                                  items: _popularCarModels[_selectedMake]!.map((modelName) {
                                    return DropdownMenuItem<String>(
                                      value: modelName,
                                      child: Text(modelName),
                                    );
                                  }).toList(),
                                  onChanged: (val) => setState(() => _model.text = val ?? ''),
                                ),
                              )
                            else
                              _buildTextField(
                                context,
                                controller: _model,
                                label: AppStrings.preferredCarModel.tr(context),
                                icon: Icons.directions_car_outlined,
                              ),
                            SizedBox(height: 16.h),

                            // 24 Automotive Interests Tags
                            Text(
                              AppStrings.automotiveInterests.tr(context),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: _allAutomotiveInterests.map((interest) {
                                final isSelected = _selectedInterests.contains(interest);
                                return FilterChip(
                                  label: Text(interest),
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.black : c.textPrimary,
                                    fontSize: 11.sp,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  ),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor: AppColors.roadikYellow,
                                  backgroundColor: c.surfaceSecondary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    side: BorderSide(
                                      color: isSelected ? AppColors.roadikYellow : c.border,
                                      width: 1.0,
                                    ),
                                  ),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedInterests.add(interest);
                                      } else {
                                        _selectedInterests.remove(interest);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // ─── ACTION BUTTON ──────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 48.h,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: loaded.isUpdating ? null : _save,
                          icon: loaded.isUpdating
                              ? const SizedBox.shrink()
                              : const Icon(Icons.check_circle_rounded, size: 18),
                          label: loaded.isUpdating
                              ? SizedBox(
                                  width: 22.r,
                                  height: 22.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.black,
                                  ),
                                )
                              : Text(
                                  AppStrings.saveChanges.tr(context),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    required IconData icon,
    required Widget child,
  }) {
    final c = AppColors.of(context);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(icon, color: AppColors.roadikYellow, size: 17.r),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle,
                        style: TextStyle(color: c.textMuted, fontSize: 10.5.sp),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    bool readOnly = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final c = AppColors.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: c.surfaceSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        style: TextStyle(
          color: readOnly ? c.textSecondary : c.textPrimary,
          fontSize: 13.sp,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: c.textSecondary, fontSize: 12.sp),
          hintText: hint,
          hintStyle: TextStyle(color: c.textMuted, fontSize: 11.5.sp),
          icon: Icon(icon, color: c.textSecondary, size: 18.sp),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownContainer(BuildContext context, {required Widget child}) {
    final c = AppColors.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: c.surfaceSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: child,
    );
  }

  Widget _buildEditProfileShimmer(BuildContext context, RoadikThemeColors c) {
    final isDark = c.isDark;
    final baseColor = isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor =
        isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Center(
            child: Container(
              width: 92.r,
              height: 92.r,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 140.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Container(
            width: double.infinity,
            height: 48.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ],
      ),
    );
  }
}
