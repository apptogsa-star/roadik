import 'package:roadik/core/utils/app_colors.dart';
import '../theme/app_theme.dart';

class MainAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? stackWidget;
  final Widget? mainWidget;
  final bool backBtn;
  final VoidCallback? onBack;
  final double? appBarHeight;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;
  final bool showBottomBorder;

  const MainAppbar({
    super.key,
    this.appBarHeight,
    this.backgroundColor,
    this.title,
    this.backBtn = true,
    this.onBack,
    this.mainWidget,
    this.bottom,
    this.stackWidget,
    this.actions,
    this.showBottomBorder = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(appBarHeight ?? 56);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;
    final effectiveBackground = backgroundColor ?? colors.surface;

    return AppBar(
      backgroundColor: effectiveBackground,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      bottom: bottom ??
          (showBottomBorder
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.border.withValues(alpha: 0.5),
                  ),
                )
              : null),
      leading: backBtn
          ? IconButton(
              splashRadius: 22,
              icon: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E222D)
                      : const Color(0xFFEFF1F4),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: colors.textPrimary,
                  size: 17,
                ),
              ),
              onPressed: onBack ??
                  () {
                    final nav = Navigator.of(context);
                    if (nav.canPop()) {
                      nav.pop();
                    }
                  },
            )
          : const SizedBox(),
      actions: actions,
      title: mainWidget ??
          (title != null
              ? Text(
                  title!,
                  style: (title!.length > 22
                          ? context.text.titleMedium
                          : context.text.titleLarge)
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                )
              : null),
    );
  }
}
