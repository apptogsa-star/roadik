import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

import 'billing_models_manual.dart';

class PickedReceiptImage {
  const PickedReceiptImage({
    required this.name,
    this.path,
    this.bytes,
    this.sizeBytes,
  });

  final String name;
  final String? path;
  final Uint8List? bytes;
  final int? sizeBytes;
}

IconData manualMethodIcon(String type) {
  final normalized = type.trim().toLowerCase();
  if (normalized.contains('bank')) return Icons.account_balance_outlined;
  if (normalized.contains('instapay')) return Icons.bolt_rounded;
  if (normalized.contains('cash') || normalized.contains('wallet')) {
    return Icons.account_balance_wallet_outlined;
  }
  return Icons.payments_outlined;
}

String manualMethodDisplayLabel(String type, bool isAr) {
  final normalized = type.trim().toLowerCase();
  if (normalized == 'vodafone_cash') {
    return isAr ? 'فودافون كاش' : 'Vodafone Cash';
  }
  if (normalized == 'instapay') {
    return isAr ? 'إنستاباي' : 'InstaPay';
  }
  if (normalized == 'bank_transfer') {
    return isAr ? 'تحويل بنكي' : 'Bank transfer';
  }
  if (normalized == 'etisalat_cash') {
    return isAr ? 'اتصالات كاش' : 'Etisalat Cash';
  }
  if (normalized == 'orange_cash') {
    return isAr ? 'أورنج كاش' : 'Orange Cash';
  }
  if (normalized == 'we_pay') {
    return isAr ? 'WE Pay' : 'WE Pay';
  }
  return type.replaceAll('_', ' ');
}

/// Compact always-visible order & step summary at the top of `billing_manual_pay`.
class ManualPaySummaryHeader extends StatelessWidget {
  const ManualPaySummaryHeader({
    super.key,
    required this.amountFormatted,
    required this.purchaseSummary,
    required this.activeStep,
    required this.isAr,
  });

  final String amountFormatted;
  final String purchaseSummary;
  final int activeStep; // 0 = Method, 1 = Pay, 2 = Review, 3 = Done
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;
    final amountColor = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    final steps = isAr
        ? const ['الطريقة', 'التحويل', 'المراجعة']
        : const ['Method', 'Transfer', 'Review'];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  purchaseSummary.isNotEmpty
                      ? purchaseSummary
                      : (isAr ? 'المبلغ المطلوب' : 'Amount due'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amountFormatted.isNotEmpty ? amountFormatted : '—',
                key: const ValueKey('manual-pay-amount'),
                style: TextStyle(
                  color: amountColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _StepChip(
                      index: i + 1,
                      label: steps[i],
                      done: activeStep > i,
                      active: activeStep == i,
                    ),
                  ),
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1.5,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: activeStep > i
                          ? const Color(0xFF22C55E)
                          : border,
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.index,
    required this.label,
    required this.done,
    required this.active,
  });

  final int index;
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final Color circleBg;
    final Color circleFg;
    if (done) {
      circleBg = const Color(0xFF22C55E);
      circleFg = Colors.white;
    } else if (active) {
      circleBg = AppColors.roadikRed;
      circleFg = Colors.white;
    } else {
      circleBg = c.isDark ? const Color(0xFF232836) : const Color(0xFFE5E7EB);
      circleFg = c.textSecondary;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
          child: done
              ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
              : Text(
                  '$index',
                  style: TextStyle(
                    color: circleFg,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: (active || done) ? c.textPrimary : c.textSecondary,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Stage 1: Select payment method & destination account.
class ManualPayMethodSelectionView extends StatelessWidget {
  const ManualPayMethodSelectionView({
    super.key,
    required this.methods,
    required this.expandedType,
    required this.submitting,
    required this.isAr,
    required this.onExpandType,
    required this.onSelectAccount,
    required this.onReloadMethods,
  });

  final List<ManualPaymentMethodGroup> methods;
  final String? expandedType;
  final bool submitting;
  final bool isAr;
  final ValueChanged<String> onExpandType;
  final ValueChanged<ManualPaymentAccount> onSelectAccount;
  final VoidCallback onReloadMethods;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;

    if (methods.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 32,
              color: c.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              isAr
                  ? 'لا توجد وسائل تحويل متاحة حاليًا'
                  : 'No transfer methods available right now',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: submitting ? null : onReloadMethods,
              child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isAr ? 'اختر طريقة التحويل' : 'Choose transfer method',
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final group in methods) ...[
          _MethodGroupTile(
            group: group,
            isExpanded:
                group.accounts.length > 1 && expandedType == group.type,
            submitting: submitting,
            isAr: isAr,
            onTapGroup: () {
              if (group.accounts.length == 1) {
                onSelectAccount(group.accounts.first);
              } else {
                onExpandType(group.type);
              }
            },
            onSelectAccount: onSelectAccount,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MethodGroupTile extends StatelessWidget {
  const _MethodGroupTile({
    required this.group,
    required this.isExpanded,
    required this.submitting,
    required this.isAr,
    required this.onTapGroup,
    required this.onSelectAccount,
  });

  final ManualPaymentMethodGroup group;
  final bool isExpanded;
  final bool submitting;
  final bool isAr;
  final VoidCallback onTapGroup;
  final ValueChanged<ManualPaymentAccount> onSelectAccount;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;
    final singleAccount = group.accounts.length == 1
        ? group.accounts.first
        : null;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded
              ? (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed)
              : border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            key: ValueKey('manual-method-${group.type}'),
            onTap: submitting ? null : onTapGroup,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.isDark
                          ? const Color(0xFF1E2433)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      manualMethodIcon(group.type),
                      size: 20,
                      color: c.isDark
                          ? AppColors.roadikYellow
                          : AppColors.roadikRed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.label,
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (singleAccount != null &&
                            singleAccount.displayName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            singleAccount.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ] else if (group.accounts.length > 1) ...[
                          const SizedBox(height: 2),
                          Text(
                            isAr
                                ? '${group.accounts.length} حسابات متاحة'
                                : '${group.accounts.length} accounts available',
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    group.accounts.length > 1
                        ? (isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded)
                        : Icons.chevron_right_rounded,
                    color: c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1, color: border),
            for (var i = 0; i < group.accounts.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 14, endIndent: 14, color: border),
              InkWell(
                key: ValueKey('manual-account-${group.accounts[i].id}'),
                onTap: submitting
                    ? null
                    : () => onSelectAccount(group.accounts[i]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.accounts[i].displayName,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (group.accounts[i].secondaryValue != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                group.accounts[i].secondaryValue!,
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        isAr ? 'اختيار' : 'Select',
                        style: TextStyle(
                          color: c.isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Stage 2: Transfer details (copyable rows) + receipt image upload.
class ManualPayTransferView extends StatelessWidget {
  const ManualPayTransferView({
    super.key,
    required this.status,
    required this.pickedReceipt,
    required this.copiedFieldKey,
    required this.submitting,
    required this.isAr,
    required this.onCopyValue,
    required this.onOpenDeepLink,
    required this.onChangeMethod,
    required this.onPickReceipt,
    required this.onSubmitReceipt,
    required this.onStartNewCheckout,
  });

  final ManualPaymentStatus status;
  final PickedReceiptImage? pickedReceipt;
  final String? copiedFieldKey;
  final bool submitting;
  final bool isAr;
  final void Function(String fieldKey, String value) onCopyValue;
  final ValueChanged<String> onOpenDeepLink;
  final VoidCallback onChangeMethod;
  final VoidCallback onPickReceipt;
  final VoidCallback onSubmitReceipt;
  final VoidCallback onStartNewCheckout;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;
    final account = status.account!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status.isRejected) ...[
          _RejectionBanner(
            reason: status.rejectReason,
            attemptsRemaining: status.receiptAttemptsRemaining,
            isAr: isAr,
          ),
          const SizedBox(height: 12),
        ],
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Row(
                  children: [
                    Icon(
                      manualMethodIcon(account.type),
                      size: 20,
                      color: c.isDark
                          ? AppColors.roadikYellow
                          : AppColors.roadikRed,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        account.displayName.isNotEmpty
                            ? account.displayName
                            : manualMethodDisplayLabel(account.type, isAr),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (status.canSelectAccount)
                      TextButton(
                        key: const ValueKey('manual-change-method'),
                        onPressed: submitting ? null : onChangeMethod,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          isAr ? 'تغيير' : 'Change',
                          style: TextStyle(
                            color: c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (account.primaryValue.isNotEmpty) ...[
                Divider(height: 1, color: border),
                _CopyableAccountRow(
                  rowKey: const ValueKey('manual-copy-primary'),
                  label: isAr ? 'بيانات التحويل' : 'Account / Number',
                  value: account.primaryValue,
                  copied: copiedFieldKey == 'primary',
                  isAr: isAr,
                  onCopy: () => onCopyValue('primary', account.primaryValue),
                ),
              ],
              if (account.secondaryValue != null &&
                  account.secondaryValue!.isNotEmpty) ...[
                Divider(height: 1, color: border),
                _CopyableAccountRow(
                  rowKey: const ValueKey('manual-copy-secondary'),
                  label: isAr ? 'تفاصيل إضافية' : 'Bank / Detail',
                  value: account.secondaryValue!,
                  copied: copiedFieldKey == 'secondary',
                  isAr: isAr,
                  onCopy: () =>
                      onCopyValue('secondary', account.secondaryValue!),
                ),
              ],
              if (account.instructions != null &&
                  account.instructions!.isNotEmpty) ...[
                Divider(height: 1, color: border),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    account.instructions!,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
              if (account.deepLink != null && account.deepLink!.isNotEmpty) ...[
                Divider(height: 1, color: border),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: OutlinedButton.icon(
                    key: const ValueKey('manual-open-payment-app'),
                    onPressed: () => onOpenDeepLink(account.deepLink!),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: Text(
                      isAr ? 'فتح تطبيق الدفع' : 'Open payment app',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (status.isAttemptsExhausted)
          _AttemptsExhaustedCard(
            isAr: isAr,
            onStartNewCheckout: onStartNewCheckout,
          )
        else if (status.canUploadReceipt)
          _ReceiptUploadSection(
            pickedReceipt: pickedReceipt,
            submitting: submitting,
            isAr: isAr,
            onPickReceipt: onPickReceipt,
            onSubmitReceipt: onSubmitReceipt,
          ),
      ],
    );
  }
}

class _RejectionBanner extends StatelessWidget {
  const _RejectionBanner({
    required this.reason,
    required this.attemptsRemaining,
    required this.isAr,
  });

  final String? reason;
  final int? attemptsRemaining;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bg = c.isDark
        ? AppColors.roadikRed.withValues(alpha: 0.14)
        : const Color(0xFFFEF2F2);
    final borderColor = AppColors.roadikRed.withValues(alpha: 0.45);
    final textColor = c.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);

    return Container(
      key: const ValueKey('manual-reject-banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: textColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reason != null && reason!.isNotEmpty
                      ? reason!
                      : (isAr
                            ? 'تعذر تأكيد الإيصال، يرجى رفع صورة واضحة'
                            : 'Receipt could not be confirmed. Please upload a clearer photo.'),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                if (attemptsRemaining != null &&
                    attemptsRemaining! > 0 &&
                    attemptsRemaining! <= 2) ...[
                  const SizedBox(height: 6),
                  Text(
                    isAr
                        ? 'المحاولات المتبقية: $attemptsRemaining'
                        : 'Attempts remaining: $attemptsRemaining',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableAccountRow extends StatelessWidget {
  const _CopyableAccountRow({
    required this.rowKey,
    required this.label,
    required this.value,
    required this.copied,
    required this.isAr,
    required this.onCopy,
  });

  final Key rowKey;
  final String label;
  final String value;
  final bool copied;
  final bool isAr;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: c.textSecondary, fontSize: 11.5),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            key: rowKey,
            onPressed: onCopy,
            icon: Icon(
              copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 16,
              color: copied
                  ? const Color(0xFF22C55E)
                  : (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed),
            ),
            label: Text(
              copied
                  ? (isAr ? 'تم النسخ' : 'Copied')
                  : (isAr ? 'نسخ' : 'Copy'),
              style: TextStyle(
                color: copied
                    ? const Color(0xFF22C55E)
                    : (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              backgroundColor:
                  (copied
                          ? const Color(0xFF22C55E)
                          : (c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed))
                      .withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptUploadSection extends StatelessWidget {
  const _ReceiptUploadSection({
    required this.pickedReceipt,
    required this.submitting,
    required this.isAr,
    required this.onPickReceipt,
    required this.onSubmitReceipt,
  });

  final PickedReceiptImage? pickedReceipt;
  final bool submitting;
  final bool isAr;
  final VoidCallback onPickReceipt;
  final VoidCallback onSubmitReceipt;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isAr ? 'صورة إيصال التحويل' : 'Transfer receipt image',
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          key: const ValueKey('manual-pick-receipt'),
          onTap: submitting ? null : onPickReceipt,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: pickedReceipt != null
                    ? const Color(0xFF22C55E).withValues(alpha: 0.6)
                    : border,
              ),
            ),
            child: pickedReceipt == null
                ? Column(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32,
                        color: c.isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isAr ? 'اختر صورة الإيصال' : 'Choose receipt image',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JPEG / PNG / WebP · ${isAr ? 'حتى 8 ميجا' : 'up to 8 MB'}',
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _ReceiptPreviewThumb(receipt: pickedReceipt!),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pickedReceipt!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isAr ? 'تغيير الصورة' : 'Change image',
                              style: TextStyle(
                                color: c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF22C55E),
                        size: 22,
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            key: const ValueKey('manual-submit-receipt'),
            onPressed: (pickedReceipt == null || submitting)
                ? null
                : onSubmitReceipt,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roadikRed,
              foregroundColor: Colors.white,
              disabledBackgroundColor: c.isDark
                  ? const Color(0xFF232836)
                  : const Color(0xFFE5E7EB),
              disabledForegroundColor: c.textSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isAr ? 'إرسال الإيصال للمراجعة' : 'Submit receipt',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptPreviewThumb extends StatelessWidget {
  const _ReceiptPreviewThumb({required this.receipt});

  final PickedReceiptImage receipt;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 56,
      height: 56,
      color: const Color(0xFF1E2433),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, color: Colors.white70, size: 22),
    );
    if (receipt.bytes != null) {
      return Image.memory(
        receipt.bytes!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    if (receipt.path != null && receipt.path!.isNotEmpty) {
      return Image.file(
        File(receipt.path!),
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return placeholder;
  }
}

class _AttemptsExhaustedCard extends StatelessWidget {
  const _AttemptsExhaustedCard({
    required this.isAr,
    required this.onStartNewCheckout,
  });

  final bool isAr;
  final VoidCallback onStartNewCheckout;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isAr
                ? 'انتهت محاولات رفع الإيصال لهذا الطلب'
                : 'Receipt upload attempts have been exhausted',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              key: const ValueKey('manual-new-checkout'),
              onPressed: onStartNewCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                isAr ? 'بدء طلب جديد' : 'Start new checkout',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stage 3: Waiting for admin review — strictly ONE loading indicator + 3-step tracker.
class ManualPayUnderReviewView extends StatelessWidget {
  const ManualPayUnderReviewView({
    super.key,
    required this.isAr,
    required this.onRefreshNow,
  });

  final bool isAr;
  final VoidCallback onRefreshNow;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;

    return Container(
      key: const ValueKey('manual-under-review'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              strokeWidth: 3.2,
              color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isAr ? 'جاري مراجعة الإيصال' : 'Reviewing your receipt',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          _ReviewMilestoneRow(
            label: isAr ? 'تم رفع الإيصال' : 'Receipt received',
            state: _MilestoneState.done,
          ),
          const SizedBox(height: 10),
          _ReviewMilestoneRow(
            label: isAr ? 'قيد المراجعة' : 'Under review',
            state: _MilestoneState.active,
          ),
          const SizedBox(height: 10),
          _ReviewMilestoneRow(
            label: isAr ? 'تفعيل الاشتراك' : 'Activation',
            state: _MilestoneState.pending,
          ),
          const SizedBox(height: 16),
          TextButton(
            key: const ValueKey('manual-refresh-status'),
            onPressed: onRefreshNow,
            child: Text(
              isAr ? 'تحديث الحالة' : 'Refresh status',
              style: TextStyle(
                color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _MilestoneState { done, active, pending }

class _ReviewMilestoneRow extends StatelessWidget {
  const _ReviewMilestoneRow({required this.label, required this.state});

  final String label;
  final _MilestoneState state;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final IconData icon;
    final Color color;
    switch (state) {
      case _MilestoneState.done:
        icon = Icons.check_circle_rounded;
        color = const Color(0xFF22C55E);
      case _MilestoneState.active:
        icon = Icons.schedule_rounded;
        color = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
      case _MilestoneState.pending:
        icon = Icons.radio_button_unchecked_rounded;
        color = c.textSecondary;
    }
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: state == _MilestoneState.pending
                ? c.textSecondary
                : c.textPrimary,
            fontSize: 13.5,
            fontWeight: state == _MilestoneState.active
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// Terminal state view for Approved or Failed/Expired payments.
class ManualPayOutcomeView extends StatelessWidget {
  const ManualPayOutcomeView({
    super.key,
    required this.isSuccess,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
  });

  final bool isSuccess;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final surface = c.isDark ? AppColors.roadikCardDark : Colors.white;
    final border = c.isDark ? const Color(0xFF262C3A) : c.border;
    final accent = isSuccess ? const Color(0xFF22C55E) : AppColors.roadikRed;

    return Container(
      key: ValueKey(isSuccess ? 'manual-outcome-success' : 'manual-outcome-failed'),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.cancel_outlined,
                color: accent,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              key: ValueKey(
                isSuccess ? 'manual-done-cta' : 'manual-expired-cta',
              ),
              onPressed: onCta,
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess
                    ? const Color(0xFF22C55E)
                    : AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                ctaLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
