import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer_footer.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer_header.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer_navigation.dart';

class RoadikDrawer extends StatelessWidget {
  const RoadikDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Drawer(
      backgroundColor: c.bg,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            RoadikDrawerHeader(colors: c, darkMode: isDark, rightToLeft: isRtl),
            RoadikDrawerNavigation(isDark: isDark, isRtl: isRtl),
            RoadikDrawerFooter(colors: c),
          ],
        ),
      ),
    );
  }
}
