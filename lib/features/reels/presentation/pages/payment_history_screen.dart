import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../widgets/roadik_top_header.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> payments = [
      {
        'date': '2026-09-18',
        'time': '13:27',
        'title': 'Boost Post',
        'subtitle': AppStringsCatalog09.accountBoost.tr(context),
        'amount': '300.00',
        'status': 'Failed',
        'isFailed': true,
      },
      {
        'date': '2026-08-11',
        'time': '10:15',
        'title': AppStringsCatalog09.promotionalPackage.tr(context),
        'subtitle': AppStringsCatalog09.freeAdsIncluded.tr(context),
        'amount': '0.00',
        'status': 'Success',
        'isFailed': false,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header (Roadik Logo + Action Icons)
            const RoadikTopHeader(showBack: true),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  // Breadcrumb Back Link
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      onTap: () {
                        final nav = Navigator.of(context);
                        if (nav.canPop()) {
                          nav.pop();
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.grey,
                            size: 16.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            AppStringsCatalog07.back.tr(context),
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Screen Title & Subtitle
                  Text(
                    AppStringsCatalog07.paymentsHistory.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    AppStringsCatalog09.paymentHistorySubtitle.tr(context),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5.sp,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Table Container
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
                    ),
                    child: Column(
                      children: [
                        // Table Header Row
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  AppStringsCatalog09.statusLabel.tr(context),
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  AppStringsCatalog09.amountLabel.tr(context),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  AppStringsCatalog09.purchaseLabel.tr(context),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  AppStringsCatalog09.dateLabel.tr(context),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(color: Color(0xFF262C3A), height: 1),

                        // Table Rows
                        ...payments.map((p) {
                          final isFailed = p['isFailed'] as bool;
                          return Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                                child: Row(
                                  children: [
                                    // Status Badge
                                    Expanded(
                                      flex: 3,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                          decoration: BoxDecoration(
                                            color: isFailed
                                                ? const Color(0xFF381618)
                                                : const Color(0xFF143826),
                                            borderRadius: BorderRadius.circular(8.r),
                                            border: Border.all(
                                              color: isFailed
                                                  ? AppColors.roadikRed.withValues(alpha: 0.5)
                                                  : Colors.green.withValues(alpha: 0.5),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Text(
                                            p['status'],
                                            style: TextStyle(
                                              color: isFailed
                                                  ? const Color(0xFFF87171)
                                                  : const Color(0xFF4ADE80),
                                              fontSize: 11.5.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Amount
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        p['amount'],
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    // Purchase Title & Subtitle
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            p['title'],
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            p['subtitle'],
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 10.5.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Date & Time
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p['date'],
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            p['time'],
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 10.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(color: Color(0xFF1E232F), height: 1),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
