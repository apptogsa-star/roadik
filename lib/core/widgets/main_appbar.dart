import '../theme/app_theme.dart';

class MainAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? stackWidget;
  final Widget? mainWidget;
  final bool backBtn;
  final double? appBarHeight;
  final List<Padding>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;
  const MainAppbar({
    super.key,
    this.appBarHeight,
    this.backgroundColor,
    this.title,
    this.backBtn = true,
    this.mainWidget,
    this.bottom,
    this.stackWidget,  this.actions,
  });

  @override
  Size get preferredSize => Size.fromHeight(appBarHeight ?? 60);

  @override
  Widget build(BuildContext context) {
    final effectiveBackground = backgroundColor ?? context.theme.appBarTheme.backgroundColor ?? context.theme.scaffoldBackgroundColor;
    return  AppBar(
      backgroundColor: effectiveBackground,
      surfaceTintColor: Colors.transparent, // Prevents M3 scroll color tint
      scrolledUnderElevation: 0, // Removes shadow/elevation on scroll
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      bottom: bottom,
      leading: Padding(
        padding: const EdgeInsets.all(12),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),

          child: backBtn ? Container(
            decoration: BoxDecoration(
              color: context.theme.cardColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.theme.dividerColor,
                width: 1,
              ),
            ),
            child: Icon(
              Icons.arrow_back_sharp,
              color: context.theme.colorScheme.onSurface,
              size: 20,
            ),
          ) : const SizedBox(),
        ),
      ),
      actions: actions,
      title: Text(
        title ?? '',
        style:title!.length>20?context.text.titleMedium: context.text.titleLarge,
      ),

    );



  }
}
