import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../domain/entities/map_branch.dart';

class MapSearchResults extends StatelessWidget {
  const MapSearchResults({
    super.key,
    required this.items,
    required this.onSelected,
    this.loading = false,
    this.failed = false,
    this.onRetry,
  });
  final List<MapBranch> items;
  final ValueChanged<MapBranch> onSelected;
  final bool loading;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final media = MediaQuery.of(context);
    final available =
        media.size.height - media.viewInsets.bottom - media.padding.vertical;
    final maxHeight = math.max(72.0, math.min(224.h, available * 0.35));
    Widget content;
    if (loading) {
      content = Padding(
        padding: EdgeInsets.all(12.r),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10.w),
            Expanded(child: Text(MapFilterStrings.searching.tr(context))),
          ],
        ),
      );
    } else if (failed || items.isEmpty) {
      content = Padding(
        padding: EdgeInsets.all(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              (failed
                      ? MapFilterStrings.searchFailed
                      : MapFilterStrings.searchEmpty)
                  .tr(context),
            ),
            if (failed && onRetry != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onRetry,
                  child: Text(MapFilterStrings.retrySearch.tr(context)),
                ),
              ),
          ],
        ),
      );
    } else {
      content = ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: items.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: c.border),
        itemBuilder: (context, index) {
          final branch = items[index];
          final title = branch.businessName.isNotEmpty
              ? branch.businessName
              : branch.name;
          final detail = [
            if (branch.name != title) branch.name,
            branch.city,
          ].where((s) => s.isNotEmpty).join(' · ');
          return ListTile(
            key: ValueKey('map-search-result-${branch.id}'),
            dense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
            leading: Icon(
              Icons.location_on_outlined,
              color: c.textSecondary,
              size: 22,
            ),
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: detail.isEmpty
                ? null
                : Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.sp, color: c.textSecondary),
                  ),
            onTap: () => onSelected(branch),
          );
        },
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: Material(
        key: const ValueKey('map-search-results'),
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: DefaultTextStyle(
          style: TextStyle(fontSize: 12.sp, color: c.textSecondary),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: loading || failed || items.isEmpty
                ? SingleChildScrollView(child: content)
                : content,
          ),
        ),
      ),
    );
  }
}
