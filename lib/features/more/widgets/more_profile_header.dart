import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_sizes.dart';
import '../../../config/shared_preference/shared_preference.dart';
import '../../../config/routes/app_routes.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/localization/app_localizations.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../profile/presentation/cubit/profile_cubit.dart';
import '../../profile/presentation/cubit/profile_state.dart';

class MoreProfileHeader extends StatelessWidget {
  const MoreProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        String name = prefs.name ?? AppStrings.guestName.tr(context);
        String subTitle = prefs.isLoggedIn
            ? (prefs.email ?? prefs.phone ?? "")
            : AppStrings.loginToSeeEmail.tr(context);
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
