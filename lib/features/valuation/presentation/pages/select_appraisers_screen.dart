import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_appbar.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/appraiser_model.dart';
import '../cubit/valuation_cubit.dart';
import '../cubit/valuation_state.dart';
import '../widgets/appraiser_card.dart';

class SelectAppraisersScreen extends StatelessWidget {
  const SelectAppraisersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We instantiate the cubit locally for the scope of this feature flow,
    // or you can inject it via get_it in your routes file.
    return BlocProvider(
      create: (_) => ValuationCubit(),
      child: const _SelectAppraisersView(),
    );
  }
}

class _SelectAppraisersView extends StatefulWidget {
  const _SelectAppraisersView();

  @override
  State<_SelectAppraisersView> createState() => _SelectAppraisersViewState();
}

class _SelectAppraisersViewState extends State<_SelectAppraisersView> {
  final List<AppraiserModel> _appraisers = AppraiserModel.mockData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppbar(
        title: 'اختر المثمنين',
        backBtn: true,
      ),
      body: BlocConsumer<ValuationCubit, ValuationState>(
        listener: (context, state) {
          if (state is ValuationMaxLimitReached) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final selectedIds = context.read<ValuationCubit>().selectedAppraisers;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المثمنين المتاحين',
                      style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
                      ),
                      child: Text(
                        '${selectedIds.length} من 3 محددة',
                        style: context.text.labelMedium?.copyWith(
                          color: selectedIds.isNotEmpty ? context.theme.primaryColor : Theme.of(context).hintColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: _appraisers.length,
                  itemBuilder: (context, index) {
                    final appraiser = _appraisers[index];
                    final isSelected = selectedIds.contains(appraiser.id);

                    return AppraiserCard(
                      appraiser: appraiser,
                      isSelected: isSelected,
                      onSelect: () {
                        context.read<ValuationCubit>().toggleAppraiser(appraiser.id);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<ValuationCubit, ValuationState>(
        builder: (context, state) {
          final selectedIds = context.read<ValuationCubit>().selectedAppraisers;
          final bool isEnabled = selectedIds.isNotEmpty;

          return Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: CustomButton(
                text: 'متابعة',
                onPressed: isEnabled
                    ? () {
                        // TODO: Proceed with the selected appraisers.
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم المتابعة بنجاح!')),
                        );
                      }
                    : null,
                backgroundColor: isEnabled ? context.theme.primaryColor : Theme.of(context).disabledColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
