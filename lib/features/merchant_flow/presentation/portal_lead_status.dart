import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

Color portalLeadStatusColor(String status) => switch (status) {
  'won' => const Color(0xFF10B981),
  'new' => AppColors.roadikYellow,
  'contacted' => Colors.lightBlueAccent,
  'negotiating' => Colors.orangeAccent,
  'lost' => AppColors.roadikRed,
  'spam' => const Color(0xFF94A3B8),
  _ => Colors.grey,
};

String portalLeadStatusText(String status) => switch (status) {
  'won' => 'تمت الصفقة',
  'new' => 'قيد الانتظار',
  'contacted' => 'تم الرد',
  'negotiating' => 'قيد النقاش',
  'lost' => 'لم تتم الصفقة',
  'spam' => 'بريد مزعج',
  _ => status,
};
