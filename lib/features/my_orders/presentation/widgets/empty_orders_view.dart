import 'package:flutter/material.dart';
import 'package:roadik/config/routes/app_routes.dart';

import '../../../../core/utils/app_strings.dart';

class EmptyOrdersView extends StatelessWidget {
  const EmptyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(AppStrings.noOrdersYet),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.main,
              );
            },
            child: const Text(AppStrings.orderNow),
          )
        ],
      ),
    );
  }
}
