import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/search/presentation/pages/search_filter_rows.dart';
import 'package:roadik/features/search/presentation/widgets/search_product_results.dart';
import 'package:roadik/features/search/presentation/widgets/search_sort_selector.dart';

class SearchPageContent extends StatelessWidget {
  const SearchPageContent({
    required this.searchController,
    required this.scrollController,
    required this.isSearching,
    required this.onSearchChanged,
    required this.onPop,
    super.key,
  });

  final TextEditingController searchController;
  final ScrollController scrollController;
  final bool isSearching;
  final VoidCallback onSearchChanged;
  final VoidCallback onPop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) onPop();
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          titleSpacing: 0,
          title: Padding(
            padding: EdgeInsets.only(right: 8.w, left: 16.w),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Hero(
                    tag: 'search_bar',
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        height: 36.h,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: TextField(
                          controller: searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => onSearchChanged(),
                          style: context.text.bodyMedium?.copyWith(
                            fontSize: 12.sp,
                          ),
                          decoration: InputDecoration(
                            hintText: AppStringsCatalog01.searchProducts.tr(
                              context,
                            ),
                            hintStyle: context.text.bodyMedium?.copyWith(
                              color: Colors.grey.shade400,
                              fontSize: 11.sp,
                            ),
                            prefixIcon: Icon(
                              CupertinoIcons.search,
                              color: Colors.grey.shade400,
                              size: 18.r,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: Colors.grey.shade400,
                                      size: 16.r,
                                    ),
                                    onPressed: () {
                                      searchController.clear();
                                      onSearchChanged();
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AppSizes.w(8),
                const SearchSortSelector(),
              ],
            ),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SearchFilterRows(),
            Expanded(
              child: SearchProductResults(
                scrollController: scrollController,
                isSearching: isSearching,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
