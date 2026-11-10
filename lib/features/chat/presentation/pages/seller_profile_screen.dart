import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';

class SellerProfileScreen extends StatelessWidget {
  const SellerProfileScreen({
    super.key,
    required this.publicId,
    this.sellerName,
  });

  final String publicId;
  final String? sellerName;

  @override
  Widget build(BuildContext context) {
    final name = sellerName?.trim().isNotEmpty == true
        ? sellerName!.trim()
        : 'بائع على Roadik';
    final hasSellerId = publicId.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('بروفايل البائع')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 38,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  if (sellerName == null && hasSellerId) ...[
                    const SizedBox(height: 6),
                    Text(
                      publicId,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'ابدأ المحادثة برسالتك الأولى، أو اطلب الاتصال بالبائع.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: !hasSellerId
                          ? null
                          : () => LeadContactCoordinator.instance.startChat(
                              context: context,
                              isDemo: false,
                              targetType: LeadTargetType.seller,
                              targetReference: publicId,
                              counterpartyName: name,
                              contextLabel: name,
                            ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: const Text('مراسلة البائع'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: !hasSellerId
                          ? null
                          : () => LeadContactCoordinator.instance
                                .startPhoneContact(
                                  context: context,
                                  isDemo: false,
                                  targetType: LeadTargetType.seller,
                                  targetReference: publicId,
                                  phoneUrl: '',
                                  counterpartyName: name,
                                  contextLabel: name,
                                ),
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('الاتصال بالبائع'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
