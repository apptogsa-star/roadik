import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../widgets/privacy_policy_content.dart';
import '../cubit/privacy_cubit.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final PrivacyCubit? cubit;

  const PrivacyPolicyScreen({super.key, this.cubit});

  @override
  Widget build(BuildContext context) {
    PrivacyCubit? activeCubit = cubit;
    if (activeCubit == null) {
      try {
        activeCubit = context.read<PrivacyCubit>();
      } catch (_) {
        if (sl.isRegistered<PrivacyCubit>()) {
          activeCubit = sl<PrivacyCubit>()..getPrivacies();
        }
      }
    }

    if (activeCubit != null) {
      return BlocProvider.value(
        value: activeCubit,
        child: const _PrivacyPolicyBlocView(),
      );
    }
    return const _PrivacyPolicyStaticView();
  }
}

class _PrivacyPolicyBlocView extends StatelessWidget {
  const _PrivacyPolicyBlocView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStringsCatalog01.privacyPolicy.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: BlocBuilder<PrivacyCubit, PrivacyState>(
        builder: (context, state) {
          if (state is PrivacyLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final hasDynamic =
              state is PrivacyLoaded && state.policies.isNotEmpty;
          final displayPolicies = hasDynamic
              ? state.policies
                    .map(
                      (p) => {
                        'title': p.title,
                        'icon': Icons.privacy_tip_outlined,
                        'content': p.description,
                      },
                    )
                    .toList()
              : officialPrivacyPolicies;

          return buildPrivacyPolicyContent(context, displayPolicies);
        },
      ),
    );
  }
}

class _PrivacyPolicyStaticView extends StatelessWidget {
  const _PrivacyPolicyStaticView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStringsCatalog01.privacyPolicy.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: buildPrivacyPolicyContent(context, officialPrivacyPolicies),
    );
  }
}
