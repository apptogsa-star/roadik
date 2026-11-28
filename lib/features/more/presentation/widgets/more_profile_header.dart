import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';

class MoreProfileHeader extends StatelessWidget {
  const MoreProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        String name = prefs.name ?? AppStringsCatalog05.guestName.tr(context);
        String subTitle = prefs.isLoggedIn
            ? (prefs.email ?? prefs.phone ?? "")
            : AppStringsCatalog05.loginToSeeEmail.tr(context);
        String? imageUrl = prefs.image;

        if (state is ProfileLoaded) {
          final user = state.user;
          name = user.name;
          subTitle = user.email.isNotEmpty ? user.email : user.phone;
          imageUrl = user.image;
        }

        return Row(
          children: [
            UserAvatar(imageUrl: imageUrl, radius: 27.5),
            AppSizes.w(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: context.text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subTitle.isNotEmpty)
                    Text(
                      subTitle,
                      style: context.text.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            AppSizes.w(8),
            IconButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.editProfile),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.edit, size: 20, color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }
}
