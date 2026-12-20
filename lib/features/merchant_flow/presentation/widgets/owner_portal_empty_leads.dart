import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class OwnerPortalEmptyLeads extends StatelessWidget {
  const OwnerPortalEmptyLeads({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: c.textMuted),
          const SizedBox(height: 12),
          Text(
            'لا توجد طلبات في هذه الحالة',
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ستظهر طلبات واستفسارات العملاء الجديدة فور وصولها',
            style: TextStyle(color: c.textSecondary, fontSize: 11.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
