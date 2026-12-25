import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/localization_cubit.dart';
import 'core/theme/theme_cubit.dart';
import 'core/utils/app_strings.dart';
import 'core/app_config/app_bootstrap_service.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/favorites/presentation/cubit/favorites_cubit.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';
import 'injection_container.dart' as di;
import 'config/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/constants/app_features.dart';
import 'core/navigation/app_navigator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:async';
import 'core/network/fcm_service.dart';
import 'core/sharing/presentation/incoming_map_share_host.dart';
import 'features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'features/reels/services/reel_thumbnail_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase initialization unavailable: $error');
  }

  await Future.wait([
    di.init(),
    AppPreferences.init(),
    initializeDateFormatting('ar', null),
  ]);
  await AppBootstrapService.instance.load(deferRemoteRefresh: true);
  if (!kIsWeb) {
    try {
      final googleSignInSettings =
          AppBootstrapService.instance.settings.integrations.googleSignIn;
      final isIos = defaultTargetPlatform == TargetPlatform.iOS;
      if (isIos) {
        if (googleSignInSettings.isIosConfigured) {
          await GoogleSignIn.instance.initialize(
            clientId: googleSignInSettings.iosClientId,
            serverClientId: googleSignInSettings.clientId,
          );
        }
      } else if (googleSignInSettings.clientId.isNotEmpty) {
        await GoogleSignIn.instance.initialize(
          serverClientId: googleSignInSettings.clientId,
        );
      }
    } catch (e) {
      debugPrint('Google Sign In initialization bypassed: $e');
    }
  }

  runApp(const MyApp());
  // Defer non-critical background startup work (bootstrap API refresh, reel
  // thumbnail cache indexing, and FCM/notification-channel setup) until after
  // the splash animation completes so the speedometer & headlights render at a
  // locked 60fps. SplashScreen triggers these immediately upon navigation; this
  // timer is a safety fallback if the app enters via a non-splash route.
  Future<void>.delayed(const Duration(milliseconds: 5000), () async {
    AppBootstrapService.instance.triggerRemoteRefresh();
    unawaited(ReelThumbnailService.instance.warmUp());
    if (Firebase.apps.isNotEmpty && di.sl.isRegistered<FcmService>()) {
      final fcm = di.sl<FcmService>();
      await fcm.initialize();
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<ThemeCubit>()),
        BlocProvider(create: (_) => di.sl<LocalizationCubit>()),
        BlocProvider(create: (_) => di.sl<AuthCubit>()),
        BlocProvider(create: (_) => di.sl<HomeCubit>()),
        if (AppFeatures.favorites)
          BlocProvider(create: (_) => di.sl<FavoritesCubit>()),
        BlocProvider(create: (_) => di.sl<ProfileCubit>()),
        BlocProvider(create: (_) => di.sl<MerchantDemoCubit>()..load()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return BlocBuilder<LocalizationCubit, Locale>(
                builder: (context, locale) {
                  return MaterialApp(
                    navigatorKey: AppNavigator.navigatorKey,
                    navigatorObservers: [AppNavigator.routeObserver],
                    title:
                        AppBootstrapService.instance.settings.appName.isNotEmpty
                        ? AppBootstrapService.instance.settings.appName
                        : AppStringsCatalog01.appName,
                    debugShowCheckedModeBanner: false,
                    themeMode: themeMode,
                    locale: locale,
                    supportedLocales:
                        AppBootstrapService.instance.languages.isNotEmpty
                        ? AppBootstrapService.instance.languages
                              .map((language) => Locale(language.code, ''))
                              .toList()
                        : const [Locale('ar', ''), Locale('en', '')],
                    localizationsDelegates: [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    theme: AppTheme.light,
                    darkTheme: AppTheme.dark,
                    onGenerateRoute: AppRoutes.onGenerateRoute,
                    initialRoute: AppRoutes.initial,
                    builder: (context, child) => IncomingMapShareHost(
                      child: child ?? const SizedBox.shrink(),
                    ),

                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
