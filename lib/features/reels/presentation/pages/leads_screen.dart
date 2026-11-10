import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../widgets/roadik_top_header.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  String _selectedStatus = 'جميع الحالات';
  String _selectedSource = 'جميع المصادر';
  String _selectedChannel = 'جميع القنوات';
  String _selectedReel = 'جميع الريلات';

  final List<Map<String, dynamic>> _leadStats = [
    {
      'title': 'جميع العملاء المحتملون',
      'count': 0,
      'subtitle': '0 مفتوح',
    },
    {
      'title': 'جديد',
      'count': 0,
      'subtitle': null,
    },
    {
      'title': 'تم التواصل',
      'count': 0,
      'subtitle': null,
    },
    {
      'title': 'قيد التفاوض',
      'count': 0,
      'subtitle': null,
    },
    {
      'title': 'فائز',
      'count': 0,
      'subtitle': null,
    },
    {
      'title': 'خسارة',
      'count': 0,
      'subtitle': null,
    },
  ];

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
                  // Breadcrumb Navigation (Screenshot 3)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الملف الشخصي',
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
                          child: Icon(Icons.chevron_left_rounded, color: Colors.grey, size: 16.sp),
                        ),
                        Text(
                          'العملاء المحتملون',
                          style: TextStyle(color: Colors.white70, fontSize: 12.sp, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Title & Subtitle (Screenshot 3)
                  Text(
                    'العملاء المحتملون',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'الأشخاص الذين تواصلوا بشأن إعلانات الخدمات الخاصة بك أو ملفك الشخصي.',
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp, height: 1.35),
                  ),
                  SizedBox(height: 16.h),

                  // Stat Cards (Screenshot 3 & 4)
                  ..._leadStats.map((stat) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14171E),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat['title'],
                            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                          ),
                          SizedBox(height: 6.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${stat['count']}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (stat['subtitle'] != null)
                                Text(
                                  stat['subtitle'],
                                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  SizedBox(height: 10.h),

                  // Filters Section (Screenshot 4 & 5)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. الحالة
                        Text('الحالة', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                        SizedBox(height: 6.h),
                        _buildFilterDropdown(
                          value: _selectedStatus,
                          items: ['جميع الحالات', 'جديد', 'تم التواصل', 'قيد التفاوض', 'فائز', 'خسارة'],
                          onChanged: (val) => setState(() => _selectedStatus = val!),
                        ),
                        SizedBox(height: 14.h),

                        // 2. المصدر
                        Text('المصدر', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                        SizedBox(height: 6.h),
                        _buildFilterDropdown(
                          value: _selectedSource,
                          items: ['جميع المصادر', 'ريلز', 'الملف الشخصي', 'الخريطة', 'مباشر'],
                          onChanged: (val) => setState(() => _selectedSource = val!),
                        ),
                        SizedBox(height: 14.h),

                        // 3. القناة
                        Text('القناة', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                        SizedBox(height: 6.h),
                        _buildFilterDropdown(
                          value: _selectedChannel,
                          items: ['جميع القنوات', 'واتساب', 'اتصال هاتفي', 'رسائل التطبيق'],
                          onChanged: (val) => setState(() => _selectedChannel = val!),
                        ),
                        SizedBox(height: 14.h),

                        // 4. ريل
                        Text('ريل', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                        SizedBox(height: 6.h),
                        _buildFilterDropdown(
                          value: _selectedReel,
                          items: ['جميع الريلات', 'ريل 1', 'ريل 2'],
                          onChanged: (val) => setState(() => _selectedReel = val!),
                        ),
                        SizedBox(height: 16.h),

                        // Action Buttons: [إعادة تعيين] and [تطبيق الفلاتر] (Screenshot 5)
                        Row(
                          children: [
                            // Red Button: إعادة تعيين
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 42.h,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.roadikRed,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _selectedStatus = 'جميع الحالات';
                                      _selectedSource = 'جميع المصادر';
                                      _selectedChannel = 'جميع القنوات';
                                      _selectedReel = 'جميع الريلات';
                                    });
                                  },
                                  child: Text('إعادة تعيين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5.sp)),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),

                            // Yellow Button: تطبيق الفلاتر
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 42.h,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.roadikYellow,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                                    elevation: 0,
                                  ),
                                  onPressed: () {},
                                  child: Text('تطبيق الفلاتر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Empty State Card: ستظهر عملاؤك المحتملون هنا (Screenshot 5)
                  Container(
                    padding: EdgeInsets.all(22.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ستظهر عملاؤك المحتملون هنا',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'عندما يتواصل العملاء بشأن ريل أو ملف شخصي، يمكنك المتابعة من صندوق الوارد هذا.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp, height: 1.4),
                        ),
                        SizedBox(height: 16.h),
                        SizedBox(
                          height: 38.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                              elevation: 0,
                            ),
                            onPressed: () => Navigator.maybePop(context),
                            child: Text('عرض ريلاتي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5.sp)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String value,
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
          isExpanded: true,
          dropdownColor: const Color(0xFF1B202B),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
          style: TextStyle(color: Colors.white, fontSize: 13.sp),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
