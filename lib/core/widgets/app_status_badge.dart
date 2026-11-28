import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class AppStatusBadge extends StatelessWidget {
  final String status;

  const AppStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final String text = _translateStatus(context, status);
    final Color color = _getStatusColor(context, status);
    final Color bgColor = _getStatusBgColor(context, status);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13.sp,
        ),
      ),
    );
  }

  String _translateStatus(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppStringsCatalog05.statusConfirmed.tr(context);
      case 'pending':
        return AppStringsCatalog05.statusPending.tr(context);
      case 'cancelled':
        return AppStringsCatalog05.statusCancelled.tr(context);
      case 'delivered':
        return AppStringsCatalog05.statusDelivered.tr(context);
      case 'shipped':
        return AppStringsCatalog05.statusShipped.tr(context);
      default:
        return AppStringsCatalog05.statusUnknown.tr(context);
    }
  }

  Color _getStatusColor(BuildContext context, String status) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFF2E7D32); // Green
      case 'pending':
        return isDark ? const Color(0xFFFFD54F) : const Color(0xFFBF8C1E); // Mustard
      case 'cancelled':
        return const Color(0xFFEB5757); // Red
      case 'delivered':
        return const Color(0xFF2D9CDB); // Blue
      case 'shipped':
        return AppColors.primary; // Primary
      default:
        return Theme.of(context).extension<AppColorsExtension>()?.darkGrey ?? Colors.grey;
    }
  }

  Color _getStatusBgColor(BuildContext context, String status) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      final Color baseColor = _getStatusColor(context, status);
      return baseColor.withValues(alpha: 0.2);
    }
    switch (status.toLowerCase()) {
      case 'confirmed':
        return const Color(0xFFE8F5E9);
      case 'pending':
        return const Color(0xFFFFF7E6);
      case 'cancelled':
        return const Color(0xFFFBEBEC);
      case 'delivered':
        return const Color(0xFFE3F2FD);
      case 'shipped':
        return const Color(0xFFF1E6E6);
      default:
        return Colors.grey.shade100;
    }
  }
}
