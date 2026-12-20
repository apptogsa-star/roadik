import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import '../portal_lead_status.dart';

class OwnerPortalLeadCard extends StatelessWidget {
  const OwnerPortalLeadCard({
    super.key,
    required this.lead,
    required this.onTap,
  });

  final PortalLead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeCol = c.isDark ? AppColors.roadikYellow : c.primary;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final statusColor = portalLeadStatusColor(lead.status);
    final name = lead.customerName?.isNotEmpty == true
        ? lead.customerName!
        : (isArabic ? 'عميل روديك' : 'Roadik Customer');
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'ع';
    final hasManageActions = lead.terminalActions.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: activeCol.withValues(alpha: 0.15),
                    child: Text(
                      initial,
                      style: TextStyle(
                        color: activeCol,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (lead.contextLabel?.isNotEmpty == true) ...[
                          const SizedBox(height: 2),
                          Text(
                            lead.contextLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: activeCol,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (lead.createdAt != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      _timeAgo(lead.createdAt!, isArabic),
                      style: TextStyle(
                        color: c.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
              if (lead.message?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: c.isDark ? const Color(0xFF1B202B) : c.inputBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    lead.message!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _statusBadge(statusColor, portalLeadStatusText(lead.status)),
                  if (lead.isVerified) ...[
                    const SizedBox(width: 8),
                    _verifiedBadge(isArabic),
                  ],
                  const SizedBox(width: 8),
                  _channelBadge(lead.channel, isArabic, c),
                  const Spacer(),
                  if (hasManageActions)
                    Text(
                      isArabic ? 'إدارة' : 'Manage',
                      style: TextStyle(
                        color: activeCol,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: hasManageActions ? activeCol : c.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(Color color, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _verifiedBadge(bool isArabic) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
    decoration: BoxDecoration(
      color: const Color(0xFF10B981).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF10B981),
          size: 12,
        ),
        const SizedBox(width: 4),
        Text(
          isArabic ? 'تمت المصادقة' : 'Verified',
          style: const TextStyle(
            color: Color(0xFF10B981),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _channelBadge(String channel, bool isArabic, RoadikThemeColors c) {
    final icon = channel == 'phone'
        ? Icons.phone_in_talk_rounded
        : channel == 'whatsapp'
        ? Icons.phone_android_rounded
        : Icons.forum_outlined;
    final label = channel == 'phone'
        ? (isArabic ? 'اتصال' : 'Phone')
        : channel == 'whatsapp'
        ? (isArabic ? 'واتساب' : 'WhatsApp')
        : (isArabic ? 'المحادثة' : 'Chat');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: c.isDark ? const Color(0xFF262C3A) : c.chipBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime date, bool isArabic) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return isArabic ? 'منذ $months شهر' : '$months mo ago';
    } else if (diff.inDays >= 14) {
      return isArabic ? 'منذ أسبوعين' : '2w ago';
    } else if (diff.inDays >= 7) {
      return isArabic ? 'منذ أسبوع' : '1w ago';
    } else if (diff.inDays >= 2) {
      return isArabic ? 'منذ ${diff.inDays} أيام' : '${diff.inDays}d ago';
    } else if (diff.inDays == 1) {
      return isArabic ? 'أمس' : 'Yesterday';
    } else if (diff.inHours >= 1) {
      return isArabic ? 'منذ ${diff.inHours} ساعة' : '${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return isArabic
          ? 'منذ ${diff.inMinutes} دقيقة'
          : '${diff.inMinutes}m ago';
    }
    return isArabic ? 'الآن' : 'Just now';
  }
}
