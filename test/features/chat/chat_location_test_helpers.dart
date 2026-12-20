import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';

class LocationTestRepository implements DeviceLocationRepository {
  LocationRequest? requested;
  LocationAccess result = LocationAccess.available(
    DeviceLocation(latitude: 30.1, longitude: 31.2, measuredAt: DateTime.now()),
  );
  @override
  Future<LocationAccess> locate({
    LocationRequest request = LocationRequest.passive,
  }) async {
    requested = request;
    return result;
  }

  @override
  Future<LocationAccess> readCached() async => result;
  @override
  Future<bool> openAppSettings() async => false;
  @override
  Future<bool> openLocationSettings() async => false;
}

class SharingTestApi extends LeadChatApi {
  SharingTestApi() : super(apiClient: ApiClient(dio: Dio()));
  final sent = <String>[];
  bool open = true;
  @override
  Future<ChatMediaLimits?> getMediaLimits() async => null;
  @override
  Future<List<LeadChatSession>> getInbox({
    String role = 'buyer',
    int page = 1,
  }) async =>
      role == 'buyer' && page == 1 ? [(await getChat('chat-1')).chat!] : [];
  @override
  Future<LeadChatBundle> getChat(String reference) async => LeadChatBundle(
    chat: LeadChatSession.fromJson({
      'reference': reference,
      'is_open': open,
      'counterparty': {'name': 'Recipient'},
    }),
    messages: [],
  );
  @override
  Future<void> markRead(String reference) async {}
  @override
  Future<LeadChatBundle> sendMessage({
    required String reference,
    required String message,
    List<String> attachmentPaths = const [],
  }) async {
    sent.add(message);
    return LeadChatBundle(
      chat: null,
      messages: [
        LeadChatMessage(
          id: 'sent',
          sender: 'buyer',
          message: message,
          createdAt: DateTime.now(),
        ),
      ],
    );
  }
}

Widget chatLocationTestApp(
  Widget child, {
  GlobalKey<NavigatorState>? navigatorKey,
  TransitionBuilder? builder,
}) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
    navigatorKey: navigatorKey,
    builder: builder,
    locale: const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  ),
);
