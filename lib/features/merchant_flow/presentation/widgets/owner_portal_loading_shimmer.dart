import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../owner_portal_section.dart';
import 'owner_portal_leads_shimmer.dart';
import 'owner_portal_reels_shimmer.dart';
import 'owner_portal_reports_shimmer.dart';

class OwnerPortalLoadingShimmer extends StatelessWidget {
  const OwnerPortalLoadingShimmer({super.key, required this.section});

  final OwnerPortalSection section;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC),
      highlightColor: isDark
          ? const Color(0xFF262C3A)
          : const Color(0xFFF2F4F7),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          switch (section) {
            OwnerPortalSection.reels => const OwnerPortalReelsShimmer(),
            OwnerPortalSection.leads => const OwnerPortalLeadsShimmer(),
            OwnerPortalSection.reports => const OwnerPortalReportsShimmer(),
          },
        ],
      ),
    );
  }
}

class OwnerPortalPaginationShimmer extends StatelessWidget {
  const OwnerPortalPaginationShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Shimmer.fromColors(
        baseColor: isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC),
        highlightColor: isDark
            ? const Color(0xFF262C3A)
            : const Color(0xFFF2F4F7),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
