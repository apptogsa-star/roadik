import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class InvoiceStepper extends StatelessWidget {
  final List<Milestone> milestones;

  const InvoiceStepper({super.key, required this.milestones});

  @override
  Widget build(BuildContext context) {
    if (milestones.isEmpty) return const SizedBox.shrink();

    final hasCancelled = milestones.any((m) => m.isCancelled);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: context.customColors.primaryLight ?? AppColors.primaryLight,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasCancelled ? Icons.cancel_outlined : Icons.local_shipping_outlined,
                size: 18.r,
                color: hasCancelled ? Colors.red : AppColors.primary,
              ),
              SizedBox(width: 8.w),
              Text(
                hasCancelled ? AppStrings.orderStatusCancelled.tr(context) : AppStrings.trackOrder.tr(context),
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: hasCancelled ? Colors.red : null,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            hasCancelled
                ? AppStrings.orderCancelledMessage.tr(context)
                : AppStrings.orderStepsMessage.tr(context),
            style: context.text.bodySmall?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
          SizedBox(height: 24.h),

          // ─── Horizontal Stepper ──────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List<Widget>.generate(milestones.length, (index) {
                  final milestone = milestones[index];
                  final isLast = index == milestones.length - 1;

                  final _StepState stepState = milestone.isCancelled
                      ? _StepState.cancelled
                      : milestone.done && milestone.isActive
                          ? _StepState.active
                          : milestone.done
                              ? _StepState.done
                              : _StepState.pending;

                  final nextIsDone = !isLast && milestones[index + 1].done;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StepNode(
                        index: index,
                        state: stepState,
                        label: milestone.labelKey.tr(context),
                        totalSteps: milestones.length,
                      ),
                      if (!isLast)
                        _StepConnector(isFilled: nextIsDone || milestone.done),
                    ],
                  );
                }),
              ),
          ),
        ],
      ),
    );
  }
}

// ── Step visual state ──────────────────────────────────────────────────────
enum _StepState { done, active, pending, cancelled }

// ── Single step circle + label ─────────────────────────────────────────────
class _StepNode extends StatelessWidget {
  final int index;
  final int totalSteps;
  final _StepState state;
  final String label;

  const _StepNode({
    required this.index,
    required this.totalSteps,
    required this.state,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleColor;
    final Color borderColor;
    final Widget circleChild;

    switch (state) {
      case _StepState.done:
        circleColor = AppColors.primary;
        borderColor = AppColors.primary;
        circleChild = Icon(Icons.check, size: 14.r, color: Colors.white);
        break;
      case _StepState.active:
        circleColor = AppColors.primary;
        borderColor = AppColors.primary;
        circleChild = Icon(Icons.circle, size: 10.r, color: Colors.white);
        break;
      case _StepState.cancelled:
        circleColor = Colors.red;
        borderColor = Colors.red;
        circleChild = Icon(Icons.close, size: 14.r, color: Colors.white);
        break;
      case _StepState.pending:
        circleColor = Colors.transparent;
        borderColor = Theme.of(context).dividerColor;
        circleChild = Text(
          '${index + 1}',
          style: context.text.labelSmall?.copyWith(
            color: Theme.of(context).hintColor,
            fontSize: 9.sp,
          ),
        );
        break;
    }

    final bool isHighlighted = state == _StepState.done ||
        state == _StepState.active ||
        state == _StepState.cancelled;

    return SizedBox(
      width: 70.w,
      child: Column(
        children: [
          // Circle indicator
          Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor,
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: isHighlighted
                  ? [
                      BoxShadow(
                        color: circleColor.withValues(alpha: 0.25),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Center(child: circleChild),
          ),
          SizedBox(height: 8.h),
          // Label
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(
              fontSize: 10.sp,
              color: isHighlighted
                  ? (state == _StepState.cancelled
                      ? Colors.red
                      : Theme.of(context).colorScheme.onSurface)
                  : Theme.of(context).hintColor,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Connector line between steps ───────────────────────────────────────────
class _StepConnector extends StatelessWidget {
  final bool isFilled;

  const _StepConnector({required this.isFilled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22.w,
      height: 2.h,
      margin: EdgeInsets.only(top: 14.h),
      decoration: BoxDecoration(
        color: isFilled ? AppColors.primary : Theme.of(context).dividerColor,
        borderRadius: BorderRadius.circular(1.r),
      ),
    );
  }
}
