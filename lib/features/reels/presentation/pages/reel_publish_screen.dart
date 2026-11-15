import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';

class ReelPublishScreen extends StatefulWidget {
  const ReelPublishScreen({super.key});

  @override
  State<ReelPublishScreen> createState() => _ReelPublishScreenState();
}

class _ReelPublishScreenState extends State<ReelPublishScreen> {
  String _selectedTopic = AppStrings.generalReel;
  int _mediaMode = 0; // 0: فيديو, 1: الصور
  bool _hasMedia = false;
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _selectedBrand;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _topics = [
    {
      'title': AppStrings.generalReel,
      'image': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'title': AppStrings.exhibitions,
      'image': 'assets/images/reels/reel_new_cars.webp',
    },
    {
      'title': AppStrings.newCars,
      'image': 'assets/images/reels/reel_new_cars.webp',
    },
    {
      'title': AppStrings.usedCars,
      'image': 'assets/images/reels/reel_used_cars.webp',
    },
    {
      'title': AppStrings.carRental,
      'image': 'assets/images/reels/reel_used_cars.webp',
    },
  ];

  final List<String> _carBrands = [
    'مرسيدس بنز',
    'بي إم دبليو',
    'أودي',
    'تويوتا',
    'هيونداي',
    'كيا',
    'نيسان',
    'ميتسوبيشي',
    'شيفروليه',
    'فورد',
    'بورشه',
    'لاند روفر',
    'جيلي',
    'شيري',
    'إم جي',
    'سكودا',
    'فولكس فاجن',
  ];

  @override
  void dispose() {
    _captionController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _mileageController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    final publish = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF14171E),
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.publishReel.tr(context),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                AppStrings.demoDataNotice.tr(context),
                style: TextStyle(color: Colors.white60, fontSize: 12.sp),
              ),
              SizedBox(height: 12.h),
              ListTile(
                leading: const Icon(
                  Icons.send_rounded,
                  color: AppColors.roadikYellow,
                ),
                title: Text(
                  AppStrings.publishNow.tr(context),
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(sheetContext, true),
              ),
              ListTile(
                leading: const Icon(Icons.save_outlined, color: Colors.white70),
                title: Text(
                  AppStrings.saveAsDraft.tr(context),
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(sheetContext, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (publish == null || !mounted) return;
    if (_captionController.text.trim().isEmpty && !_hasMedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.addReelContent.tr(context))),
      );
      return;
    }
    setState(() => _isSaving = true);
    final firstCaptionLine = _captionController.text.trim().split('\n').first;
    final title =
        _selectedBrand == null || _selectedTopic == AppStrings.generalReel
        ? firstCaptionLine.trim()
        : '${_selectedBrand!} ${_modelController.text.trim()} ${_yearController.text.trim()}'
              .trim();
    await context.read<MerchantDemoCubit>().saveReel(
      title: title.isEmpty ? AppStrings.demoGeneralTitle : title,
      caption: _captionController.text.trim().isEmpty
          ? AppStrings.demoGeneralCaption
          : _captionController.text.trim(),
      topic: _selectedTopic,
      publish: publish,
      vehicleBrand: _selectedBrand ?? '',
      vehicleModel: _modelController.text,
      vehicleYear: _yearController.text,
      mileage: _mileageController.text,
      price: _priceController.text,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (publish
                  ? AppStrings.reelStatusPublished
                  : AppStrings.reelStatusDraft)
              .tr(context),
        ),
      ),
    );
    Navigator.pushNamed(context, AppRoutes.myReels);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
          children: [
            // Topic Selection Card: الموضوع (Screenshot 5)
            Container(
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
                    'الموضوع',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'اختياري. اتركه فارغًا لتحديث بسيط، أو اختر موضوعًا أدناه.',
                    style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                  ),
                  SizedBox(height: 14.h),

                  // Topics Horizontal Selector
                  SizedBox(
                    height: 82.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _topics.length,
                      separatorBuilder: (_, __) => SizedBox(width: 10.w),
                      itemBuilder: (context, index) {
                        final item = _topics[index];
                        final topic = item['title'] as String;
                        final isSelected = _selectedTopic == topic;

                        return GestureDetector(
                          onTap: () => setState(() => _selectedTopic = topic),
                          child: Container(
                            width: 80.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C212B),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.roadikYellow
                                    : Colors.white12,
                                width: isSelected ? 2.0 : 1.0,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(8.r),
                                    ),
                                    child: Image.asset(
                                      item['image'],
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey.shade900,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.w,
                                    vertical: 4.h,
                                  ),
                                  child: Text(
                                    topic.tr(context),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.roadikYellow
                                          : Colors.white,
                                      fontSize: 9.5.sp,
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
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppStrings.serviceTopicsLocked.tr(context),
                    style: TextStyle(color: Colors.white54, fontSize: 10.5.sp),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Media Card: وسائط الريل (Screenshot 4)
            Container(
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
                    'وسائط الريل',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'اختر فيديو واحد أو معرض صور. يتم رفع الوسائط قبل حفظ الريل.',
                    style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                  ),
                  SizedBox(height: 14.h),

                  // Switcher Tabs: [فيديو] | [الصور] (Screenshot 4)
                  Container(
                    padding: EdgeInsets.all(4.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C212B),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        // فيديو Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _mediaMode = 0),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 7.h),
                              decoration: BoxDecoration(
                                color: _mediaMode == 0
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'فيديو',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _mediaMode == 0
                                      ? Colors.black
                                      : Colors.white70,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // الصور Tab
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _mediaMode = 1),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 7.h),
                              decoration: BoxDecoration(
                                color: _mediaMode == 1
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                'الصور',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _mediaMode == 1
                                      ? Colors.black
                                      : Colors.white70,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Specs text (Screenshot 4)
                  Text(
                    _mediaMode == 0
                        ? 'فيديو واحد • يُفضّل 9:16 • مقاس 1080 × 1920 موصى به • الحد الأقصى 200 ميجابايت'
                        : 'معرض صور • يُفضّل 9:16 أو 1:1 • حتى 10 صور عالية الدقة',
                    style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
                  ),
                  SizedBox(height: 12.h),

                  // Dashed Video Upload Area (Screenshot 4)
                  GestureDetector(
                    onTap: () {
                      setState(() => _hasMedia = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.demoMediaSelected.tr(context),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 170.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B202B),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: _hasMedia
                              ? const Color(0xFF10B981)
                              : Colors.white24,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48.r,
                            height: 48.r,
                            decoration: BoxDecoration(
                              color: const Color(0xFF262D3D),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Icon(
                              _hasMedia
                                  ? Icons.check_circle_rounded
                                  : Icons.videocam_outlined,
                              color: _hasMedia
                                  ? const Color(0xFF10B981)
                                  : Colors.white70,
                              size: 26.sp,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            _hasMedia
                                ? AppStrings.demoMediaReady.tr(context)
                                : AppStrings.demoMediaPicker.tr(context),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            _hasMedia
                                ? AppStrings.demoMediaSampleName.tr(context)
                                : AppStrings.demoMediaFormats.tr(context),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    _hasMedia
                        ? AppStrings.demoDataNotice.tr(context)
                        : AppStrings.demoMediaNotSelected.tr(context),
                    style: TextStyle(color: Colors.grey, fontSize: 10.5.sp),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Description Card: الوصف (Screenshot 4 & 5)
            Container(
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
                    'الوصف',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'أخبر الناس عما يدور حوله هذا الريل.',
                    style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                  ),
                  SizedBox(height: 12.h),

                  // Text Area (Screenshot 4 & 5)
                  Container(
                    height: 110.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B202B),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFF2B3344)),
                    ),
                    child: TextField(
                      controller: _captionController,
                      maxLines: 4,
                      style: TextStyle(color: Colors.white, fontSize: 13.sp),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليقًا قصيرًا...',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 12.sp,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Vehicle fields appear only for a vehicle listing.
            if ([
              AppStrings.newCars,
              AppStrings.usedCars,
              AppStrings.carRental,
            ].contains(_selectedTopic))
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF14171E),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: const Color(0xFF262C3A),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'هل هذا المنشور يتعلق بمركبة؟',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'اختياري — املأ هذا فقط عندما تكون تفاصيل المركبة مهمة لإعلانك.',
                      style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                    ),
                    SizedBox(height: 16.h),

                    // Step circle 1 and Label: الماركة (Screenshot 5)
                    Row(
                      children: [
                        Container(
                          width: 22.r,
                          height: 22.r,
                          decoration: const BoxDecoration(
                            color: Color(0xFF262D3D),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '1',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'الماركة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    // Dropdown: اختر الماركة
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B202B),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: const Color(0xFF2B3344),
                          width: 1.0,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBrand,
                          hint: Text(
                            AppStrings.brand.tr(context),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                            ),
                          ),
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1B202B),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.grey,
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                          ),
                          items: _carBrands
                              .map(
                                (b) =>
                                    DropdownMenuItem(value: b, child: Text(b)),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedBrand = val),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _vehicleField(
                            _modelController,
                            AppStrings.model,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        SizedBox(
                          width: 100.w,
                          child: _vehicleField(
                            _yearController,
                            AppStrings.year,
                            numeric: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    _vehicleField(
                      _mileageController,
                      AppStrings.mileage,
                      numeric: true,
                    ),
                    if (_selectedTopic == AppStrings.usedCars) ...[
                      SizedBox(height: 10.h),
                      _vehicleField(
                        _priceController,
                        AppStrings.price,
                        numeric: true,
                      ),
                    ],
                  ],
                ),
              ),
            SizedBox(height: 20.h),

            // Bottom Action Buttons: [إلغاء] (Red) and [حفظ] (Yellow) (Screenshot 5)
            Row(
              children: [
                // Red Button: إلغاء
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
                      onPressed: () {
                        _captionController.clear();
                        _modelController.clear();
                        _yearController.clear();
                        _mileageController.clear();
                        _priceController.clear();
                        setState(() {
                          _hasMedia = false;
                          _selectedBrand = null;
                          _selectedTopic = AppStrings.generalReel;
                        });
                      },
                      child: Text(
                        'إلغاء',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14.w),

                // Yellow Button: حفظ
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
                      onPressed: _isSaving ? null : _onSave,
                      child: _isSaving
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'حفظ',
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
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _vehicleField(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) => TextField(
    controller: controller,
    keyboardType: numeric ? TextInputType.number : TextInputType.text,
    style: TextStyle(color: Colors.white, fontSize: 12.sp),
    decoration: InputDecoration(
      labelText: label.tr(context),
      labelStyle: TextStyle(color: Colors.white54, fontSize: 12.sp),
      filled: true,
      fillColor: const Color(0xFF1B202B),
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(color: Color(0xFF2B3344)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(color: Color(0xFF2B3344)),
      ),
    ),
  );
}
