import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

class VerifiedBusinessItem {
  final String id;
  final String name;
  final String categoryName;
  final String categoryId;
  final String subCategory;
  final String city;
  final String rating;
  final String reviewsCount;
  final String logoText;
  final Color logoBg;

  const VerifiedBusinessItem({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.categoryId,
    required this.subCategory,
    required this.city,
    required this.rating,
    required this.reviewsCount,
    required this.logoText,
    required this.logoBg,
  });
}

class ExploreScreen extends StatefulWidget {
  final RoadikCategoryItem? initialCategory;
  final String initialFocus; // 'businesses', 'reels'
  final String? initialCategorySlug;
  final String? initialVehicleBrand;

  const ExploreScreen({
    super.key,
    this.initialCategory,
    this.initialFocus = 'reels',
    this.initialCategorySlug,
    this.initialVehicleBrand,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  RoadikCategoryItem? _selectedMainCategory;
  String _selectedSubcategory = 'all';
  String _selectedViewTab = 'الريلات';
  String _searchQuery = '';

  // Instagram-style Filter options
  String _sortOption = 'latest'; // 'latest', 'views', 'likes'
  String _filterCategory = 'all';
  bool _verifiedOnly = false;

  bool get _hasActiveFilters =>
      _sortOption != 'latest' || _filterCategory != 'all' || _verifiedOnly;

  static const List<Map<String, String>> _allQuickSubcategories = [
    {'id': 'all', 'nameAr': 'الكل'},
    {'id': 'towing', 'nameAr': 'ونش وإنقاذ'},
    {'id': 'mobile-battery', 'nameAr': 'بطارية متنقلة'},
    {'id': 'fuel-delivery', 'nameAr': 'توصيل وقود'},
    {'id': 'mechanics', 'nameAr': 'ميكانيكا'},
    {'id': 'electrical', 'nameAr': 'كهرباء'},
    {'id': 'car-wash', 'nameAr': 'غسيل وتلميع'},
    {'id': 'nano-ceramic', 'nameAr': 'نانو سيراميك'},
    {'id': 'ppf-wrap', 'nameAr': 'أفلام PPF'},
    {'id': 'tires', 'nameAr': 'إطارات وبطاريات'},
    {'id': 'buy-new-vehicle', 'nameAr': 'معارض وسيارات'},
    {'id': 'accessories', 'nameAr': 'كماليات وزيوت'},
  ];

  static final Map<String, RoadikCategoryItem> _categoryMap = {
    for (final c in RoadikCategoriesGrid.categories) c.id: c,
  };

  // Authentic Verified Businesses dataset matching Screenshots 3, 4, 5 Batch 1 & Screenshot 2 Batch 2
  static const List<VerifiedBusinessItem> _allBusinesses = [
    // Maintenance
    VerifiedBusinessItem(
      id: 'b1',
      name: 'ورشة القاهرة للسيارات',
      categoryName: 'ورشة ميكانيكا',
      categoryId: 'maintenance-repair',
      subCategory: 'mechanics',
      city: 'مدينة نصر',
      rating: '5.0',
      reviewsCount: '1',
      logoText: 'SILVER EDGE',
      logoBg: Color(0xFF2C3240),
    ),
    VerifiedBusinessItem(
      id: 'b2',
      name: 'كهرباء القاهرة للسيارات',
      categoryName: 'كهرباء سيارات',
      categoryId: 'maintenance-repair',
      subCategory: 'electrical',
      city: 'المعادي',
      rating: '',
      reviewsCount: '',
      logoText: 'WORKSHOP',
      logoBg: Colors.white,
    ),
    VerifiedBusinessItem(
      id: 'b3',
      name: 'مركز أكتوبر للعفشة',
      categoryName: 'ورشة عفشة',
      categoryId: 'maintenance-repair',
      subCategory: 'suspension',
      city: 'السادس من أكتوبر',
      rating: '',
      reviewsCount: '',
      logoText: 'SUPERIOR',
      logoBg: Color(0xFF1E2430),
    ),
    VerifiedBusinessItem(
      id: 'b4',
      name: 'صيانة نصر الشاملة',
      categoryName: 'ورشة ميكانيكا',
      categoryId: 'maintenance-repair',
      subCategory: 'mechanics',
      city: 'مدينة نصر',
      rating: '',
      reviewsCount: '',
      logoText: 'PRECISION',
      logoBg: Color(0xFF161922),
    ),

    // Roadside Assistance
    VerifiedBusinessItem(
      id: 'b5',
      name: 'إنقاذ القاهرة على الطريق',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'القاهرة الجديدة',
      rating: '',
      reviewsCount: '',
      logoText: 'BRAND NAME',
      logoBg: Color(0xFF262A34),
    ),
    VerifiedBusinessItem(
      id: 'b6',
      name: 'دلتا للسحب والنقل',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'الجيزة',
      rating: '5.0',
      reviewsCount: '5',
      logoText: 'AUTOGARAGE',
      logoBg: Color(0xFF1C2028),
    ),
    VerifiedBusinessItem(
      id: 'b7',
      name: 'ونش سريع الإسكندرية',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'العجمي',
      rating: '4.8',
      reviewsCount: '3',
      logoText: 'TOW TRUCK',
      logoBg: Color(0xFF1E2838),
    ),

    // Products
    VerifiedBusinessItem(
      id: 'b8',
      name: 'القاهرة لمستلزمات السيارات',
      categoryName: 'مركز زيوت وفلاتر',
      categoryId: 'products',
      subCategory: 'oils',
      city: 'مدينة نصر',
      rating: '',
      reviewsCount: '',
      logoText: 'BRAND',
      logoBg: Color(0xFF222632),
    ),
    VerifiedBusinessItem(
      id: 'b9',
      name: 'بطاريات القاهرة السريعة',
      categoryName: 'محل بطاريات',
      categoryId: 'products',
      subCategory: 'batteries',
      city: 'السادس من أكتوبر',
      rating: '',
      reviewsCount: '',
      logoText: 'MOTORZ',
      logoBg: Color(0xFF1B1F2A),
    ),

    // Vehicles
    VerifiedBusinessItem(
      id: 'b10',
      name: 'معرض أركان للسيارات الحديثة',
      categoryName: 'معرض سيارات',
      categoryId: 'vehicles',
      subCategory: 'buy-new-vehicle',
      city: 'أركان بلازا، الشيخ زايد',
      rating: '4.9',
      reviewsCount: '8',
      logoText: 'ARKAN',
      logoBg: Color(0xFF1C2434),
    ),
  ];

  // Instagram-style Reels Items
  final List<Map<String, dynamic>> _reelsItems = [
    {
      'id': '1',
      'title': 'Mercedes-Benz C-Class 2023 زيرو',
      'category': 'vehicles',
      'subCategory': 'buy-new-vehicle',
      'authorName': 'معارض أركان',
      'authorCategory': 'معارض وسيارات',
      'imagePath': 'assets/images/reels/reel_new_cars.webp',
      'views': '18.4K',
      'likes': 1240,
    },
    {
      'id': '2',
      'title': 'سحب آمن لسيارة برافعة هيدروليك دون خدش',
      'category': 'roadside-assistance',
      'subCategory': 'towing',
      'authorName': 'إنقاذ القاهرة على الطريق',
      'authorCategory': 'ونش وإنقاذ',
      'imagePath': 'assets/images/reels/reel_roadside.webp',
      'views': '29.1K',
      'likes': 2890,
    },
    {
      'id': '3',
      'title': 'فحص نيسان باترول 2020 على 120 نقطة فحص',
      'category': 'vehicles',
      'subCategory': 'buy-used-vehicle',
      'authorName': 'معرض الأهرام أوتو',
      'authorCategory': 'سيارات مستعملة',
      'imagePath': 'assets/images/reels/reel_used_cars.webp',
      'views': '14.2K',
      'likes': 980,
    },
    {
      'id': '4',
      'title': 'تغليف نانو سيراميك 9H وفيلم PPF',
      'category': 'detailing-protection',
      'subCategory': 'ppf-wrap',
      'authorName': 'سباركل كار ديتيلنج',
      'authorCategory': 'حماية وتلميع',
      'imagePath': 'assets/images/reels/reel_ppf.webp',
      'views': '41.8K',
      'likes': 4150,
    },
    {
      'id': '5',
      'title': 'برمجة كمبيوتر وحساسات وفحص شورت كهرباء',
      'category': 'maintenance-repair',
      'subCategory': 'electrical',
      'authorName': 'كهرباء القاهرة للسيارات',
      'authorCategory': 'كهرباء سيارات',
      'imagePath': 'assets/images/reels/reel_electrical.webp',
      'views': '9.6K',
      'likes': 620,
    },
    {
      'id': '6',
      'title': 'تركيب بطاريات فارتا وبوش الألمانية مع الضمان',
      'category': 'tires-batteries',
      'subCategory': 'batteries',
      'authorName': 'المركز الدولي للبطاريات',
      'authorCategory': 'إطارات وبطاريات',
      'imagePath': 'assets/images/reels/reel_batteries.webp',
      'views': '22.0K',
      'likes': 1530,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedMainCategory = widget.initialCategory;
    final categorySlug = widget.initialCategorySlug;
    if (_selectedMainCategory == null && categorySlug != null) {
      for (final category in RoadikCategoriesGrid.categories) {
        if (category.id == categorySlug) {
          _selectedMainCategory = category;
          break;
        }
      }
    }
    _selectedViewTab =
        widget.initialFocus == 'businesses' || _selectedMainCategory != null
        ? 'الأنشطة التجارية'
        : 'الريلات';
    if (_selectedMainCategory != null) {
      _filterCategory = _selectedMainCategory!.id;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VerifiedBusinessItem> get _filteredBusinesses {
    return _allBusinesses.where((b) {
      if (_selectedMainCategory != null &&
          b.categoryId != _selectedMainCategory!.id) {
        return false;
      }
      if (_selectedSubcategory != 'all' &&
          b.subCategory != _selectedSubcategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        if (!b.name.toLowerCase().contains(q) &&
            !b.categoryName.toLowerCase().contains(q) &&
            !b.city.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredReels {
    final list = _reelsItems.where((r) {
      if (_selectedMainCategory != null &&
          r['category'] != _selectedMainCategory!.id) {
        return false;
      }
      if (_selectedSubcategory != 'all' &&
          r['subCategory'] != _selectedSubcategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        if (!(r['title'] as String).toLowerCase().contains(q) &&
            !(r['authorName'] as String).toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    if (_sortOption == 'likes') {
      list.sort(
        (a, b) =>
            ((b['likes'] as int?) ?? 0).compareTo((a['likes'] as int?) ?? 0),
      );
    }
    return list;
  }

  void _openReelAt(int index) {
    if (_filteredReels.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد ريلز لهذه التصفية حالياً')),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final List<ReelVideoItem> reels = _filteredReels.map((item) {
      return ReelVideoItem(
        id: item['id'] as String,
        videoUrl: ReelDemoMedia.videoForPoster(item['imagePath'] as String),
        thumbnailUrl: item['imagePath'] as String,
        authorName: item['authorName'] as String,
        authorCategory: item['authorCategory'] as String,
        title: item['title'] as String,
        likesCount: item['likes'] as int? ?? 1200,
      );
    }).toList();

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, __, ___) => TikTokStyleReelPlayer(
          reels: reels,
          initialIndex: index.clamp(0, reels.length - 1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businesses = _filteredBusinesses;
    final reels = _filteredReels;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const RoadikDrawer(),
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Top Controls: Two Segment Tabs + Search & Filter Pop-up + TikTok Gateway + Quick Tabs
            SliverToBoxAdapter(child: _buildSearchAndFilterBlock()),

            // 2. Reels Grid (Default View: Opens directly on Reels!)
            if (_selectedViewTab == 'الريلات') ...[
              if (reels.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'لا توجد ريلز مطابقة. جرّب فئة أو كلمة بحث أخرى.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 5.w,
                    mainAxisSpacing: 5.h,
                    childAspectRatio: 0.62,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final reel = reels[index];
                    return _buildInstagramReelGridTile(reel, index);
                  }, childCount: reels.length),
                ),
              ),
            ],

            // 3. Businesses Section (When 'الأنشطة التجارية' is active)
            if (_selectedViewTab == 'الأنشطة التجارية') ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 3.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: AppColors.roadikYellow,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          'الأنشطة والتجار الموثوقون',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${businesses.length} أنشطة',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Businesses Cards List
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = businesses[index];
                    return _buildVerifiedBusinessCard(item);
                  }, childCount: businesses.length),
                ),
              ),
            ],

            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
          ],
        ),
      ),
    );
  }

  // Instagram-style Filter Sheet Pop-up
  void _showInstagramFilterSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFF141720),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Header: Title + Close Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          FaIcon(
                            FontAwesomeIcons.sliders,
                            size: 14.sp,
                            color: AppColors.roadikYellow,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'فلاتر التصفية والتصنيف',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: Colors.white70,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF262C3A), height: 20),

                  // Section 1: ترتيب حسب
                  Text(
                    'ترتيب الريلز والنتائج',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _buildFilterChoiceChip(
                        'الأحدث',
                        _sortOption == 'latest',
                        () {
                          setSheetState(() => _sortOption = 'latest');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'الأكثر مشاهدة',
                        _sortOption == 'views',
                        () {
                          setSheetState(() => _sortOption = 'views');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'الأكثر تفاعلاً',
                        _sortOption == 'likes',
                        () {
                          setSheetState(() => _sortOption = 'likes');
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Section 2: التصنيف
                  Text(
                    'تصنيف الخدمة أو النشاط',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _buildFilterChoiceChip(
                        'جميع الفئات',
                        _filterCategory == 'all',
                        () {
                          setSheetState(() => _filterCategory = 'all');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'معارض وسيارات',
                        _filterCategory == 'vehicles',
                        () {
                          setSheetState(() => _filterCategory = 'vehicles');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'مساعدة على الطريق',
                        _filterCategory == 'roadside-assistance',
                        () {
                          setSheetState(
                            () => _filterCategory = 'roadside-assistance',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'صيانة وإصلاح',
                        _filterCategory == 'maintenance-repair',
                        () {
                          setSheetState(
                            () => _filterCategory = 'maintenance-repair',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'حماية وتلميع',
                        _filterCategory == 'detailing-protection',
                        () {
                          setSheetState(
                            () => _filterCategory = 'detailing-protection',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'إطارات وبطاريات',
                        _filterCategory == 'tires-batteries',
                        () {
                          setSheetState(
                            () => _filterCategory = 'tires-batteries',
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Section 3: Verified Only Switch
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1E29),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF0284C7),
                                shape: BoxShape.circle,
                              ),
                              child: FaIcon(
                                FontAwesomeIcons.check,
                                size: 8.sp,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'الأنشطة والحسابات الموثقة فقط',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: _verifiedOnly,
                          activeThumbColor: AppColors.roadikYellow,
                          onChanged: (val) {
                            setSheetState(() => _verifiedOnly = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Action Buttons: Apply & Reset
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikYellow,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                if (_filterCategory == 'all') {
                                  _selectedMainCategory = null;
                                } else {
                                  _selectedMainCategory =
                                      _categoryMap[_filterCategory];
                                }
                              });
                            },
                            child: Text(
                              'تطبيق الفلاتر',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      SizedBox(
                        height: 40.h,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Color(0xFF262C3A)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: () {
                            setSheetState(() {
                              _sortOption = 'latest';
                              _filterCategory = 'all';
                              _verifiedOnly = false;
                            });
                            setState(() {
                              _selectedMainCategory = null;
                              _selectedSubcategory = 'all';
                              _sortOption = 'latest';
                              _filterCategory = 'all';
                              _verifiedOnly = false;
                            });
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            'إعادة ضبط',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChoiceChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.roadikYellow : const Color(0xFF1E222D),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? AppColors.roadikYellow : Colors.white12,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Search & Filter Block: Top 2 Tabs + Search & Instagram Pop-up + TikTok Gateway + Quick Subcategory Tabs
  Widget _buildSearchAndFilterBlock() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar + Filter Pop-up Button (FIRST, at the very top)
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38.h,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14171E),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.magnifyingGlass,
                        color: Colors.white38,
                        size: 13.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'البحث في الريلز، الفيديوهات، والخدمات...',
                            hintStyle: TextStyle(
                              fontSize: 11.5.sp,
                              color: Colors.white38,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),

              // Filter Pop-up Button
              GestureDetector(
                onTap: _showInstagramFilterSheet,
                child: Container(
                  width: 38.h,
                  height: 38.h,
                  decoration: BoxDecoration(
                    color: _hasActiveFilters
                        ? AppColors.roadikYellow
                        : const Color(0xFF14171E),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: _hasActiveFilters
                          ? AppColors.roadikYellow
                          : const Color(0xFF262C3A),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: FaIcon(
                      FontAwesomeIcons.sliders,
                      color: _hasActiveFilters ? Colors.black : Colors.white,
                      size: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // 2. Two Primary Toggle Tabs: [الريلات] vs [الأنشطة]
          Container(
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              color: const Color(0xFF14171E),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTopSegmentTab(
                    title: 'الريلات',
                    icon: FontAwesomeIcons.circlePlay,
                    isSelected: _selectedViewTab == 'الريلات',
                    onTap: () => setState(() => _selectedViewTab = 'الريلات'),
                  ),
                ),
                Expanded(
                  child: _buildTopSegmentTab(
                    title: 'الأنشطة',
                    icon: FontAwesomeIcons.shop,
                    isSelected: _selectedViewTab == 'الأنشطة التجارية',
                    onTap: () =>
                        setState(() => _selectedViewTab = 'الأنشطة التجارية'),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          // 4. Quick Subcategory Tabs (التابات السريعة الفرعية)
          Padding(
            padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
            child: SizedBox(
              height: 28.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _allQuickSubcategories.length,
                separatorBuilder: (_, __) => SizedBox(width: 6.w),
                itemBuilder: (context, idx) {
                  final item = _allQuickSubcategories[idx];
                  final isSelected = _selectedSubcategory == item['id'];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedSubcategory = item['id']!);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(
                        horizontal: 11.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.roadikYellow
                            : const Color(0xFF161922),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.roadikYellow
                              : const Color(0xFF262C3A),
                          width: 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          item['nameAr']!,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white70,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 10.5.sp,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSegmentTab({
    required String title,
    required FaIconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 13.sp,
              color: isSelected ? Colors.black : Colors.white60,
            ),
            SizedBox(width: 7.w),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Compact Verified Business Card
  Widget _buildVerifiedBusinessCard(VerifiedBusinessItem item) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Row(
        children: [
          // Business Info on Left/Center
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0284C7),
                        shape: BoxShape.circle,
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.check,
                        size: 8.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
                Text(
                  '${item.categoryName} · ${item.city}',
                  style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
                ),
                if (item.rating.isNotEmpty) ...[
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.solidStar,
                        size: 9.sp,
                        color: AppColors.roadikYellow,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${item.rating} (${item.reviewsCount})',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),

          // Compact Circular Logo on Right
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: item.logoBg,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: Center(
              child: Text(
                item.logoText,
                style: TextStyle(
                  color: item.logoBg == Colors.white
                      ? Colors.black
                      : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 7.sp,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. Instagram 3-in-a-Row Reel Tile
  Widget _buildInstagramReelGridTile(Map<String, dynamic> item, int index) {
    final imagePath = item['imagePath'] as String;

    return GestureDetector(
      onTap: () => _openReelAt(index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1E2430),
                child: const Center(
                  child: FaIcon(
                    FontAwesomeIcons.film,
                    color: Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 4.h,
              left: 4.w,
              right: 4.w,
              child: Text(
                item['title'] as String,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
