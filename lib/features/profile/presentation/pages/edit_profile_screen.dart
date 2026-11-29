import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import '../../data/profile_edit_options.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/edit_profile_widgets.dart';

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
      if (city != null && ProfileEditOptions.egyptGovernorates.contains(city)) {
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

  Widget _buildPersonalSection(BuildContext context) {
    return Column(
      children: [
        EditProfileCard(
          title: AppStringsCatalog08.personalAccount.tr(context),
          icon: Icons.person_rounded,
          child: Column(
            children: [
              EditProfileTextField(
                controller: _name,
                label: AppStringsCatalog01.name.tr(context),
                icon: Icons.badge_outlined,
                validator: (val) => (val ?? '').trim().isEmpty
                    ? AppStringsCatalog01.requiredField.tr(context)
                    : null,
              ),
              SizedBox(height: 14.h),
              EditProfileTextField(
                controller: _phone,
                label: AppStringsCatalog08.phoneLabel.tr(context),
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 14.h),
              EditProfileTextField(
                controller: _email,
                label: AppStringsCatalog01.email.tr(context),
                icon: Icons.email_outlined,
                readOnly: true,
                suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildFeedPreferencesSection(
    BuildContext context,
    RoadikThemeColors c,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EditProfileCard(
          title: AppStringsCatalog11.feedPreferences.tr(context),
          icon: Icons.tune_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Governorate
              Text(
                AppStringsCatalog11.preferredGovernorate.tr(context),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              EditProfileDropdownContainer(
                child: DropdownButton<String>(
                  value: _selectedGovernorate,
                  hint: Text(
                    'اختر المحافظة المفضلة',
                    style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                  ),
                  isExpanded: true,
                  dropdownColor: c.surfaceSecondary,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.roadikYellow,
                  ),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                  items: ProfileEditOptions.egyptGovernorates.map((gov) {
                    return DropdownMenuItem<String>(
                      value: gov,
                      child: Text(gov),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedGovernorate = val),
                ),
              ),
              SizedBox(height: 14.h),

              // Preferred Vehicle Brand
              Text(
                AppStringsCatalog11.preferredCarBrand.tr(context),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              EditProfileDropdownContainer(
                child: DropdownButton<String>(
                  value:
                      _selectedMake != null &&
                          ProfileEditOptions.popularCarMakes.contains(
                            _selectedMake,
                          )
                      ? _selectedMake
                      : null,
                  hint: Text(
                    'اختر ماركة السيارة المفضلة',
                    style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                  ),
                  isExpanded: true,
                  dropdownColor: c.surfaceSecondary,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.roadikYellow,
                  ),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                  items: ProfileEditOptions.popularCarMakes.map((make) {
                    return DropdownMenuItem<String>(
                      value: make,
                      child: Text(make),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedMake = val;
                      if (val != null &&
                          ProfileEditOptions.popularCarModels[val] != null) {
                        if (!ProfileEditOptions.popularCarModels[val]!.contains(
                          _model.text,
                        )) {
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
                AppStringsCatalog11.preferredCarModel.tr(context),
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              if (_selectedMake != null &&
                  ProfileEditOptions.popularCarModels.containsKey(_selectedMake))
                EditProfileDropdownContainer(
                  child: DropdownButton<String>(
                    value:
                        _model.text.isNotEmpty &&
                            ProfileEditOptions.popularCarModels[_selectedMake]!
                                .contains(_model.text)
                        ? _model.text
                        : null,
                    hint: Text(
                      'اختر موديل السيارة (${_selectedMake!})',
                      style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                    ),
                    isExpanded: true,
                    dropdownColor: c.surfaceSecondary,
                    underline: const SizedBox.shrink(),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.roadikYellow,
                    ),
                    style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                    items: ProfileEditOptions.popularCarModels[_selectedMake]!
                        .map((modelName) {
                          return DropdownMenuItem<String>(
                            value: modelName,
                            child: Text(modelName),
                          );
                        })
                        .toList(),
                    onChanged: (val) => setState(() => _model.text = val ?? ''),
                  ),
                )
              else
                EditProfileTextField(
                  controller: _model,
                  label: AppStringsCatalog11.preferredCarModel.tr(context),
                  icon: Icons.directions_car_outlined,
                ),
              SizedBox(height: 16.h),

              // Automotive Interests Tags
              Text(
                AppStringsCatalog11.automotiveInterests.tr(context),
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
                children: ProfileEditOptions.allAutomotiveInterests.map((
                  interest,
                ) {
                  final isSelected = _selectedInterests.contains(interest);
                  return FilterChip(
                    label: Text(interest),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : c.textPrimary,
                      fontSize: 11.sp,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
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
      ],
    );
  }

  Widget _buildSaveSection(ProfileLoaded loaded) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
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
                    AppStringsCatalog02.saveChanges.tr(context),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = AppPreferences().isLoggedIn;
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: AppStringsCatalog01.editProfileTitle.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: !loggedIn
          ? RoadikGuestPlaceholder(
              icon: Icons.person_outline_rounded,
              title: AppStringsCatalog01.editProfileTitle.tr(context),
              message: AppStringsCatalog10.guestModeMessage.tr(context),
            )
          : BlocConsumer<ProfileCubit, ProfileState>(
              listener: (context, state) {
                if (state is ProfileError) {
                  AppToast.showError(context, state.message);
                } else if (state is ProfileUpdateSuccess) {
                  AppToast.showSuccess(
                    context,
                    AppStringsCatalog01.profileUpdatedSuccessfully.tr(context),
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
                  return EditProfileShimmer(c: c);
                }
                _hydrate(loaded);

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    children: [
                      EditProfileAvatarSection(
                        imageUrl: loaded.user.image,
                        isLoading: loaded.isImageUpdating,
                        onUploadTap: () =>
                            context.read<ProfileCubit>().uploadAvatar(),
                      ),
                      _buildPersonalSection(context),
                      _buildFeedPreferencesSection(context, c),
                      _buildSaveSection(loaded),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
