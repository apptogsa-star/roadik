import 'package:flutter/material.dart';

class OwnerPortalEmptyLeads extends StatelessWidget {
  const OwnerPortalEmptyLeads({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262C3A)),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: Colors.white24),
          SizedBox(height: 12),
          Text(
            'لا توجد طلبات في هذه الحالة',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'ستظهر طلبات واستفسارات العملاء الجديدة فور وصولها',
            style: TextStyle(color: Colors.white38, fontSize: 11.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
