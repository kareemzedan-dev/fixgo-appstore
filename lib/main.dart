import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixgo/core/services/notification_services/fcm_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixgo/config/routes/routes_manager.dart';
import 'package:fixgo/config/theme/app_theme.dart';
import 'package:fixgo/config/theme/theme_cubit.dart';
import 'package:fixgo/core/di/di.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/features/chat/presentation/manager/chat_details_cubit/chat_details_cubit.dart';
import 'package:fixgo/features/chat/presentation/manager/chats_cubit/chats_cubit.dart';
import 'package:fixgo/features/favorite/presentation/manager/favorite_cubit/favorite_cubit.dart';
import 'package:fixgo/features/notifications/presentation/manager/notifications_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/add_service_cubit/add_service_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/offers_cubit/offers_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/provider_cubit/provider_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/search_cubit/search_cubit.dart';
import 'package:fixgo/features/offers/presentation/manager/update_offer_cubit/update_offer_cubit.dart';
import 'package:fixgo/features/stories/presentation/manager/stories_cubit/stories_cubit.dart';
import 'package:fixgo/features/support/presentation/manager/support_phone_cubit.dart';
import 'core/session/app_session_cubit.dart';
import 'core/session/app_session_state.dart';
import 'core/session/locale_cubit.dart';
import 'features/auth/presentation/manager/auth_cubit/auth_cubit.dart';
import 'firebase_options.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:fixgo/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _ignoreFirestoreTransactionCancelError();

  setUrlStrategy(const HashUrlStrategy());

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FcmService.initialize();
  }
  await FirebaseAppCheck.instance.activate(
    providerAndroid: AndroidPlayIntegrityProvider(),
    providerApple: AppleAppAttestProvider(),
  );
  configureDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppSessionCubit>()..loadUser()),

        BlocProvider(create: (_) => getIt<SearchCubit>()),

        BlocProvider(create: (_) => getIt<AuthCubit>()),

        BlocProvider(create: (_) => getIt<StoriesCubit>()),

        BlocProvider(create: (_) => getIt<UpdateOfferCubit>()),

        BlocProvider(create: (_) => getIt<FavoriteCubit>()..init()),

        BlocProvider(create: (_) => ThemeCubit()),

        BlocProvider(create: (_) => LocaleCubit()),

        BlocProvider(create: (_) => getIt<OffersCubit>()..init()),

        BlocProvider(create: (_) => getIt<AddServiceCubit>()),

        BlocProvider(create: (_) => getIt<ChatsCubit>()),

        BlocProvider(create: (_) => getIt<ChatDetailsCubit>()),

        BlocProvider(create: (_) => getIt<NotificationsCubit>()),

        BlocProvider(create: (_) => getIt<ProviderCubit>()),

        // Not lazy: start listening at launch so the number is ready on first use.
        BlocProvider(
          lazy: false,
          create: (_) => getIt<SupportPhoneCubit>()..listen(),
        ),
      ],

      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _isIosGuardReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FcmService.flushPendingRoute();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;

    if (state == AppLifecycleState.resumed) {
      _refreshIosLifecycleGuard();
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _isIosGuardReady = false;
    }
  }

  Future<void> _refreshIosLifecycleGuard() async {
    if (_isIosGuardReady) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await FirebaseMessaging.instance.requestPermission();
      _isIosGuardReady = true;
    } catch (error) {
      debugPrint('iOS lifecycle guard failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);

    return BlocListener<AppSessionCubit, AppSessionState>(
      listener: (context, state) {
        final chatsCubit = context.read<ChatsCubit>();

        if (state is AppSessionAuthenticated) {
          chatsCubit.getChats();
          FcmService.syncToken(
            languageCode: context.read<LocaleCubit>().state.languageCode,
          );
        } else if (state is AppSessionUnauthenticated) {
          chatsCubit.clearChats();
        }
      },
      child: BlocListener<LocaleCubit, Locale>(
        listener: (context, locale) {
          final session = context.read<AppSessionCubit>().state;
          if (session is AppSessionAuthenticated) {
            FcmService.syncToken(languageCode: locale.languageCode);
          }
        },
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  title: 'Fixgo',
                  locale: locale,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeMode,
                  routerConfig: AppRouter.router,
                  builder: (context, child) {
                    // Respect the system font size, but cap it so very large
                    // accessibility settings can't overflow fixed layouts.
                    final mediaQuery = MediaQuery.of(context);
                    return MediaQuery(
                      data: mediaQuery.copyWith(
                        textScaler: mediaQuery.textScaler.clamp(
                          minScaleFactor: 0.9,
                          maxScaleFactor: 1.2,
                        ),
                      ),
                      child: child ?? const SizedBox.shrink(),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// cloud_firestore bug: after every `runTransaction` finishes, the native side
/// already disposed the transaction channel, so Flutter's attempt to cancel it
/// throws a harmless MissingPluginException on
/// `plugins.flutter.io/firebase_firestore/transaction/<id>`. The transaction
/// itself succeeded. Drop only that specific error; everything else is still
/// reported as before.
void _ignoreFirestoreTransactionCancelError() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final exception = details.exception;
    if (exception is MissingPluginException &&
        (exception.message ?? '').contains(
          'plugins.flutter.io/firebase_firestore/transaction/',
        )) {
      return;
    }
    (previous ?? FlutterError.presentError)(details);
  };
}
