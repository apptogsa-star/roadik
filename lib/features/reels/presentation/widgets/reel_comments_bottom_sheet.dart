import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import '../../services/reel_cache_service.dart';
import 'package:roadik/injection_container.dart';

class ReelCommentsBottomSheet extends StatefulWidget {
  final ReelVideoItem reel;
  final VoidCallback? onCommentAdded;

  const ReelCommentsBottomSheet({
    super.key,
    required this.reel,
    this.onCommentAdded,
  });

  @override
  State<ReelCommentsBottomSheet> createState() =>
      _ReelCommentsBottomSheetState();
}

class _ReelCommentsBottomSheetState extends State<ReelCommentsBottomSheet> {
  final TextEditingController _commentCtrl = TextEditingController();
  final List<ReelCommentItem> _comments = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    final slug = widget.reel.backendReference ?? widget.reel.id;
    if (sl.isRegistered<FeedApi>()) {
      final fetched = await sl<FeedApi>().getComments(slug);
      if (mounted) {
        setState(() {
          _comments.clear();
          _comments.addAll(fetched);
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final currentUserName = AppPreferences().name?.trim().isNotEmpty == true
        ? AppPreferences().name!
        : (isArabic ? 'أنا' : 'Me');

    // 1. Create optimistic local comment immediately
    final tempId = -DateTime.now().millisecondsSinceEpoch;
    final optimisticComment = ReelCommentItem(
      id: tempId,
      body: text,
      userName: currentUserName,
      createdAt: DateTime.now(),
    );

    setState(() {
      _isSubmitting = true;
      _comments.insert(0, optimisticComment);
      _commentCtrl.clear();
    });

    // Update the count on the button immediately
    widget.onCommentAdded?.call();

    final slug = widget.reel.backendReference ?? widget.reel.id;
    try {
      if (sl.isRegistered<FeedApi>()) {
        await sl<FeedApi>().postComment(reelSlug: slug, body: text);
        // Refresh with real server comments so everything is accurate and synced
        if (mounted) {
          await _fetchComments();
        }
      }
    } catch (_) {
      // Definite failure: rollback the optimistic comment
      if (mounted) {
        setState(() => _comments.removeWhere((c) => c.id == tempId));
        AppToast.showError(
          context,
          isArabic
              ? 'تعذر إرسال التعليق. يرجى المحاولة مرة أخرى.'
              : 'Could not post comment. Please try again.',
        );
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          // Drag handle
          SizedBox(height: 8.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: c.borderLight,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 8.h),

          // Header with Close Button (Matching Web ui-bottom-sheet__header)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _comments.isEmpty
                      ? AppStringsCatalog07.comments.tr(context)
                      : '${AppStringsCatalog07.comments.tr(context)} (${_comments.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: c.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20.r,
                    color: c.textMuted,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Divider(height: 1, color: c.border),

          // Comments List or Empty State
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                : _comments.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 40.sp,
                            color: c.textMuted,
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            isArabic
                                ? 'لا توجد التعليقات حتى الآن.'
                                : 'No comments yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 13.sp,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(16.r),
                    itemCount: _comments.length,
                    separatorBuilder: (_, __) => SizedBox(height: 14.h),
                    itemBuilder: (context, index) {
                      final comment = _comments[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 15.r,
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(
                              alpha: 0.15,
                            ),
                            child: Text(
                              comment.userName.isNotEmpty
                                  ? comment.userName[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comment.userName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5.sp,
                                    color: c.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  comment.body,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    height: 1.35,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),

          // Bottom Action: Comment input or Login Prompt for guests
          if (!AppPreferences().isLoggedIn)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: c.inputBg,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 42.h,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    icon: const Icon(
                      Icons.login_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text(
                      isArabic
                          ? 'سجّل الدخول لإضافة تعليق'
                          : 'Sign in to add a comment',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: c.inputBg,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentCtrl,
                        style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: isArabic
                              ? 'أضِف تعليقًا...'
                              : 'Add a comment...',
                          hintStyle: TextStyle(
                            fontSize: 12.sp,
                            color: c.textMuted,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _addComment,
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 8.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        isArabic ? 'نشر' : 'Post',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
