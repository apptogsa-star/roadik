import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileCubit extends Cubit<ProfileState> implements ProfileCubit {
  _FakeProfileCubit() : super(ProfileInitial());

  @override
  Future<void> loadProfile() async {}

  @override
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildDrawerApp({required Widget child}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<ProfileCubit>(create: (_) => _FakeProfileCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<LocalizationCubit>(create: (_) => LocalizationCubit()),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          locale: const Locale('ar'),
          home: Scaffold(
            body: child,
          ),
        ),
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  setUp(() async {
    await AppPreferences().clearAuthSession();
  });

  testWidgets('RoadikDrawer renders official brand, dashboard item, and navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildDrawerApp(child: const RoadikDrawer()));
    await tester.pumpAndSettle();

    // Verify official brand logo asset
    expect(find.byType(Image), findsWidgets);

    // Verify newly added Dashboard item ('لوحة التحكم')
    expect(find.text('لوحة التحكم'), findsOneWidget);
    expect(find.byType(FaIcon), findsWidgets);

    // Verify other main sections
    expect(find.text('المساعدة على الطريق'), findsOneWidget);
    expect(find.text('عن المنصة والشراكات'), findsOneWidget);
    expect(find.text('شركاؤنا'), findsOneWidget);
  });
}
