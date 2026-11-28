import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/presentation/pages/chat_screen.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';
import 'widgets/lead_chat_composer.dart';

enum LeadActionType { chat, phone }

enum LeadTargetType { reel, business, seller }

class PendingLeadAction {
  const PendingLeadAction({
    required this.type,
    required this.targetType,
    required this.targetReference,
    required this.phoneUrl,
    required this.counterpartyName,
    required this.contextLabel,
  });

  final LeadActionType type;
  final LeadTargetType targetType;
  final String? targetReference;
  final String? phoneUrl;
  final String counterpartyName;
  final String contextLabel;
}

class ChatComposerResult {
  const ChatComposerResult.api(this.bundle)
    : demoMessage = null,
      isDemo = false;
  const ChatComposerResult.demo(this.demoMessage)
    : bundle = null,
      isDemo = true;

  final LeadChatBundle? bundle;
  final String? demoMessage;
  final bool isDemo;
}

class LeadContactCoordinator {
  LeadContactCoordinator._();
  static final LeadContactCoordinator instance = LeadContactCoordinator._();

  PendingLeadAction? _pendingAction;

  bool get hasPendingAction => _pendingAction != null;

  Future<void> startChat({
    required BuildContext context,
    required bool isDemo,
    required LeadTargetType targetType,
    required String? targetReference,
    required String counterpartyName,
    required String contextLabel,
  }) async {
    if (!isDemo && !AppPreferences().isLoggedIn) {
      _requireLogin(
        context,
        PendingLeadAction(
          type: LeadActionType.chat,
          targetType: targetType,
          targetReference: targetReference,
          phoneUrl: null,
          counterpartyName: counterpartyName,
          contextLabel: contextLabel,
        ),
      );
      return;
    }
    if (!isDemo && (targetReference == null || targetReference.isEmpty)) {
      _showMessage(
        context,
        AppStringsCatalog07.contactInfoUnavailableForReel.tr(context),
      );
      return;
    }
    await _showComposer(
      context,
      PendingLeadAction(
        type: LeadActionType.chat,
        targetType: targetType,
        targetReference: targetReference,
        phoneUrl: null,
        counterpartyName: counterpartyName,
        contextLabel: contextLabel,
      ),
      isDemo: isDemo,
    );
  }

  Future<void> startPhoneContact({
    required BuildContext context,
    required bool isDemo,
    required LeadTargetType targetType,
    required String? targetReference,
    required String phoneUrl,
    required String counterpartyName,
    required String contextLabel,
  }) async {
    final action = PendingLeadAction(
      type: LeadActionType.phone,
      targetType: targetType,
      targetReference: targetReference,
      phoneUrl: phoneUrl,
      counterpartyName: counterpartyName,
      contextLabel: contextLabel,
    );
    if (!isDemo && !AppPreferences().isLoggedIn) {
      _requireLogin(context, action);
      return;
    }
    await _placePhoneCall(context, action, isDemo: isDemo);
  }

  void resumePendingActionAfterLogin() {
    final action = _pendingAction;
    final context = AppNavigator.navigatorKey.currentContext;
    if (action == null || context == null || !AppPreferences().isLoggedIn) {
      return;
    }
    _pendingAction = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      if (action.type == LeadActionType.chat) {
        _showComposer(context, action, isDemo: false);
      } else {
        _placePhoneCall(context, action, isDemo: false);
      }
    });
  }

  void _requireLogin(BuildContext context, PendingLeadAction action) {
    _pendingAction = action;
    Navigator.of(context).pushNamed(AppRoutes.login);
  }

  Future<void> _showComposer(
    BuildContext context,
    PendingLeadAction action, {
    required bool isDemo,
  }) async {
    final result = await showModalBottomSheet<ChatComposerResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LeadChatComposer(
        title: action.contextLabel,
        isDemo: isDemo,
        onSubmit: (message) async {
          final api = sl<LeadChatApi>();
          final reference = action.targetReference!;
          final bundle = switch (action.targetType) {
            LeadTargetType.reel => await api.startReelChat(
              reel: reference,
              message: message,
            ),
            LeadTargetType.business => await api.startBusinessChat(
              business: reference,
              message: message,
            ),
            LeadTargetType.seller => await api.startSellerChat(
              publicId: reference,
              message: message,
            ),
          };
          return ChatComposerResult.api(bundle);
        },
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.isDemo) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen.demo(
            counterpartyName: action.counterpartyName,
            contextLabel: action.contextLabel,
            initialMessage: result.demoMessage ?? '',
          ),
        ),
      );
      return;
    }
    final reference = result.bundle?.chat?.reference;
    if (reference == null || reference.isEmpty) {
      _showMessage(
        context,
        AppStringsCatalog07.serverDidNotReturnChatRef.tr(context),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChatScreen(reference: reference)),
    );
  }

  Future<void> _placePhoneCall(
    BuildContext context,
    PendingLeadAction action, {
    required bool isDemo,
  }) async {
    try {
      String? dialUrl = action.phoneUrl;
      if (!isDemo) {
        final reference = action.targetReference;
        if (reference == null || reference.isEmpty) {
          _showMessage(
            context,
            AppStringsCatalog07.contactInfoUnavailableForReel.tr(context),
          );
          return;
        }
        final api = sl<LeadChatApi>();
        final entrySurface = action.targetType == LeadTargetType.reel
            ? 'feed'
            : 'mobile';
        final result = switch (action.targetType) {
          LeadTargetType.reel => await api.contactReel(
            reel: reference,
            entrySurface: entrySurface,
          ),
          LeadTargetType.business => await api.contactBusiness(
            business: reference,
            entrySurface: entrySurface,
          ),
          LeadTargetType.seller => await api.contactSeller(
            publicId: reference,
            entrySurface: entrySurface,
          ),
        };
        if (!context.mounted) return;
        dialUrl = result.preferredPhoneUrl(action.phoneUrl);
      }
      final target = dialUrl;
      if (target == null || target.trim().isEmpty) {
        _showMessage(
          context,
          AppStringsCatalog07.phoneUnavailableForBusiness.tr(context),
        );
        return;
      }
      final uri = _phoneUri(target);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!context.mounted) return;
      if (!launched) {
        _showMessage(
          context,
          AppStringsCatalog07.couldNotOpenCallApp.tr(context),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      _showMessage(context, errorMessage(context, error));
    }
  }

  Uri _phoneUri(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('tel:')) return Uri.parse(trimmed);
    return Uri(scheme: 'tel', path: trimmed.replaceAll(RegExp(r'[^+0-9]'), ''));
  }

  String errorMessage(BuildContext context, Object error) {
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['message'] != null) {
        return body['message'].toString();
      }
      if (error.response?.statusCode == 429) {
        return AppStringsCatalog07.exceededContactAttempts.tr(context);
      }
      return AppStringsCatalog07.failedToRecordContact.tr(context);
    }
    return AppStringsCatalog07.failedToCompleteContact.tr(context);
  }

  void _showMessage(BuildContext context, String message) {
    AppToast.showInfo(context, message);
  }
}
