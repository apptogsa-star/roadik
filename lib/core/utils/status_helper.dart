import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class StatusHelper {
  static Color getStatusColor(BuildContext context, String status) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'paid':
      case 'completed':
      case 'delivered':
        return const Color(0xFF2E7D32); // Green
      case 'pending':
      case 'processing':
      case 'preparing':
        return isDark ? const Color(0xFFFFD54F) : const Color(0xFFBF8C1E); // Mustard
      case 'cancelled':
      case 'failed':
      case 'refunded':
        return const Color(0xFFEB5757); // Red
      case 'shipped':
      case 'out_for_delivery':
      case 'ready_to_ship':
        return AppColors.primary;
      default:
        return Colors.grey;
    }
  }

  static Color getStatusBgColor(BuildContext context, String status) {
    final Color color = getStatusColor(context, status);
    return color.withValues(alpha: 0.12);
  }
}
