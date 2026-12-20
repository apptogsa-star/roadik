import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';
import 'package:roadik/features/auth/domain/repositories/auth_repository.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/chat/presentation/utils/chat_contact_guard.dart';
import 'package:roadik/features/chat/presentation/widgets/lead_chat_composer.dart';
import 'chat_location_test_helpers.dart';

class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignedIn extends AuthCubit {
  _SignedIn()
    : super(
        authRepository: _UnusedAuthRepository(),
        fcmService: FcmService(apiClient: ApiClient(dio: Dio())),
      ) {
    emit(
      const Authenticated(
        UserModel(
          id: 12,
          publicId: 'own-public-id',
          name: 'Shared name',
          email: 'demo@example.test',
          phone: '',
          role: 'client',
        ),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
    await AppPreferences().setLoggedIn(true);
  });

  for (final own in [true, false]) {
    testWidgets('seller self guard uses public ID, own=$own', (tester) async {
      final cubit = _SignedIn();
      addTearDown(cubit.close);
      await tester.pumpWidget(
        chatLocationTestApp(
          BlocProvider<AuthCubit>.value(
            value: cubit,
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => LeadContactCoordinator.instance.startChat(
                  context: context,
                  isDemo: false,
                  targetType: LeadTargetType.seller,
                  targetReference: own ? 'own-public-id' : 'another-public-id',
                  counterpartyName: 'Shared name',
                  contextLabel: 'Shared name',
                ),
                child: const Text('Start'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(
        find.byType(LeadChatComposer),
        own ? findsNothing : findsOneWidget,
      );
      if (own) expect(find.textContaining('with yourself'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('ownership flag works without comparing incompatible IDs', (
    tester,
  ) async {
    await tester.pumpWidget(
      chatLocationTestApp(
        Builder(
          builder: (context) {
            expect(ChatContactGuard.isSelf(context, isOwnTarget: true), isTrue);
            expect(
              ChatContactGuard.isSelf(context, sellerPublicId: 'other'),
              isFalse,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('5xx is actionable; validation messages are preserved', (
    tester,
  ) async {
    await tester.pumpWidget(
      chatLocationTestApp(
        Builder(
          builder: (context) {
            final options = RequestOptions(path: '/chat');
            final message = ChatContactGuard.errorMessage(
              context,
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 500,
                  data: {'message': 'Server Error'},
                ),
              ),
            );
            expect(message, contains('Please try again later'));
            expect(message, isNot(contains('Server Error')));
            expect(
              ChatContactGuard.errorMessage(
                context,
                const ApiException(
                  statusCode: 422,
                  message: 'Chat is unavailable',
                ),
              ),
              'Chat is unavailable',
            );
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  });
}
