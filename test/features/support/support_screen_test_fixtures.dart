import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/support/domain/entities/support_ticket.dart';
import 'package:roadik/features/support/domain/repositories/support_repository.dart';

class FakeSupportApi implements SupportRepository {
  final List<SupportTicket> stubbedTickets;

  FakeSupportApi({this.stubbedTickets = const []});

  @override
  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String body,
  }) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: 'TKT-1001',
      category: category,
      subject: subject,
      body: body,
      status: 'open',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<SupportTicketList> getTickets({
    String? status,
    String? category,
    int perPage = 20,
  }) async {
    return SupportTicketList(tickets: stubbedTickets);
  }

  @override
  Future<List<String>> getCategories() async {
    return SupportTicketCategory.values.map((c) => c.value).toList();
  }

  @override
  Future<SupportTicket> getTicket(String reference) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: reference,
      category: 'billing',
      subject: 'مشكلة في الاشتراك',
      body: 'لقد قمت بدفع الاشتراك ولم يتم التفعيل.',
      status: 'awaiting_user',
      createdAt: DateTime(2026, 11, 24),
      messages: [
        SupportTicketMessage(
          id: 'msg-1',
          body: 'أهلاً بك، برجاء تزويدنا برقم الإيصال.',
          authorRole: 'admin',
          createdAt: DateTime(2026, 11, 24, 10, 0),
        ),
      ],
    );
  }

  @override
  Future<SupportTicket> replyToTicket({
    required String reference,
    required String body,
  }) async {
    return SupportTicket(
      id: 'test-ticket-id',
      reference: reference,
      category: 'billing',
      subject: 'مشكلة في الاشتراك',
      body: 'لقد قمت بدفع الاشتراك ولم يتم التفعيل.',
      status: 'awaiting_admin',
      createdAt: DateTime(2026, 11, 24),
      messages: [
        SupportTicketMessage(
          id: 'msg-1',
          body: 'أهلاً بك، برجاء تزويدنا برقم الإيصال.',
          authorRole: 'admin',
          createdAt: DateTime(2026, 11, 24, 10, 0),
        ),
        SupportTicketMessage(
          id: 'msg-2',
          body: body,
          authorRole: 'user',
          createdAt: DateTime(2026, 11, 24, 10, 30),
        ),
      ],
    );
  }
}

Widget buildSupportTestApp({required Widget child}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar'), Locale('en')],
        locale: const Locale('ar'),
        theme: ThemeData(
          useMaterial3: false,
          splashFactory: NoSplash.splashFactory,
        ),
        home: child,
      );
    },
  );
}
