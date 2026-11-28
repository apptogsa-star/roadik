import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_sizes.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_container.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../cubit/faq_cubit.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FAQCubit>().getFaqs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppbar(
        title: AppStringsCatalog01.faqs.tr(context),
        backBtn: true,
      ),
      body: BlocBuilder<FAQCubit, FAQState>(
        builder: (context, state) {
          if (state is FAQLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FAQError) {
            return Center(child: Text(state.message));
          } else if (state is FAQLoaded) {
            if (state.faqs.isEmpty) {
              return Center(
                child: Text(AppStringsCatalog09.noFaqsAvailable.tr(context)),
              );
            }
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              itemCount: state.faqs.length,
              itemBuilder: (context, index) {
                final faq = state.faqs[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: CustomContainer(
                    backgroundColor: context.theme.cardColor,
                    borderRadius: 16.r,
                    child: Theme(
                      data: context.theme.copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        title: Text(
                          faq.question,
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        childrenPadding: EdgeInsets.fromLTRB(
                          16.w,
                          0,
                          16.w,
                          16.h,
                        ),
                        iconColor: context.theme.primaryColor,
                        collapsedIconColor: context.theme.hintColor,
                        children: [
                          Divider(
                            color: context.theme.dividerColor.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          AppSizes.h(8),
                          Text(
                            faq.answer,
                            style: context.text.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
