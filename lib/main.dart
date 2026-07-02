import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'auth/firebase_auth/firebase_user_provider.dart';
import 'auth/firebase_auth/auth_util.dart';

import 'backend/firebase/firebase_config.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'flutter_flow/internationalization.dart';
import 'package:floating_bottom_navigation_bar/floating_bottom_navigation_bar.dart';
import 'index.dart';

import 'notifications/push_notifications_manager.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await initFirebase();
  appLog(
    '[Push] background message | id=${message.messageId} '
    'title=${message.notification?.title} '
    'body=${message.notification?.body} '
    'data=${message.data}',
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  await initFirebase();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await FFLocalizations.initialize();

  final appState = FFAppState(); // Initialize FFAppState
  await appState.initializePersistedState();

  runApp(ChangeNotifierProvider(
    create: (context) => appState,
    child: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  ThemeMode _themeMode = ThemeMode.system;

  late AppStateNotifier _appStateNotifier;
  late GoRouter _router;
  String getRoute([RouteMatch? routeMatch]) {
    final RouteMatch lastMatch =
        routeMatch ?? _router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : _router.routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }

  List<String> getRouteStack() =>
      _router.routerDelegate.currentConfiguration.matches
          .map((e) => getRoute(e))
          .toList();
  late Stream<BaseAuthUser> userStream;

  final authUserSub = authenticatedUserStream.listen((_) {});

  Future<void> _syncPersistedLanguageToUser() async {
    final userRef = currentUserReference;
    if (userRef == null) return;
    final localLanguage = FFAppState.normalizeLanguageCode(
      FFAppState().selectedLanguage,
    );
    try {
      final userSnap = await userRef.get();
      final userData = userSnap.data() as Map<String, dynamic>? ?? const {};
      final remoteLanguage = FFAppState.normalizeLanguageCode(
        (userData['selectedLanguage'] ??
                userData['language'] ??
                userData['locale'] ??
                '')
            .toString(),
      );
      if (remoteLanguage == localLanguage) return;
      await userRef.set({
        'selectedLanguage': localLanguage,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();

    _appStateNotifier = AppStateNotifier.instance;
    _router = createRouter(_appStateNotifier);
    unawaited(PushNotificationsManager.instance.initializeGlobalHandlers());
    final appState = FFAppState();
    userStream = meuBR3FirebaseUserStream()
      ..listen((user) async {
        _appStateNotifier.update(user);
        if (user.loggedIn && appState.selectedRegion.trim().isEmpty) {
          await appState.syncSelectedRegionFromUser();
        }
        if (user.loggedIn) {
          // Keep the device-selected language as the source of truth.
          // Only hydrate from Firestore when there is no local language yet.
          if (!appState.hasPersistedLanguageSelection) {
            final syncedLanguage =
                await appState.syncSelectedLanguageFromUser();
            if (syncedLanguage != null && syncedLanguage.trim().isNotEmpty) {
              safeSetState(() => _locale = createLocale(syncedLanguage));
            }
          } else if (_locale == null) {
            safeSetState(
              () => _locale = createLocale(appState.selectedLanguage),
            );
          }
          if (appState.hasPersistedLanguageSelection) {
            await _syncPersistedLanguageToUser();
          }
        }
        await PushNotificationsManager.instance
            .handleAuthStateChanged(user.loggedIn);
      });
    jwtTokenStream.listen((_) {});
    Future.delayed(
      Duration(milliseconds: 2000),
      () => _appStateNotifier.stopShowingSplashImage(),
    );
  }

  @override
  void dispose() {
    authUserSub.cancel();

    super.dispose();
  }

  void setLocale(String language) {
    final normalized = FFAppState.normalizeLanguageCode(language);
    unawaited(FFLocalizations.storeLocale(normalized));
    unawaited(FFAppState().setSelectedLanguage(normalized));
    safeSetState(() => _locale = createLocale(normalized));
  }

  void setThemeMode(ThemeMode mode) => safeSetState(() {
        _themeMode = mode;
      });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Descubra Serviços e Eventos Brasileiros ao seu redor',
      scrollBehavior: MyAppScrollBehavior(),
      localizationsDelegates: [
        FFLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationDelegate(),
        FallbackCupertinoLocalizationDelegate(),
      ],
      locale: _locale ?? createLocale(FFAppState().selectedLanguage),
      supportedLocales: const [
        Locale('pt'),
        Locale('en'),
      ],
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: false,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFCF6),
          elevation: 2.0,
          shadowColor: Color(0x33000000),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      themeMode: _themeMode,
      routerConfig: _router,
    );
  }
}

class NavBarPage extends StatefulWidget {
  NavBarPage({
    Key? key,
    this.initialPage,
    this.page,
    this.disableResizeToAvoidBottomInset = false,
  }) : super(key: key);

  final String? initialPage;
  final Widget? page;
  final bool disableResizeToAvoidBottomInset;

  @override
  _NavBarPageState createState() => _NavBarPageState();
}

/// This is the private State class that goes with NavBarPage.
class _NavBarPageState extends State<NavBarPage> {
  String _currentPageName = 'perfil';
  late Widget? _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPageName = widget.initialPage ?? _currentPageName;
    _currentPage = widget.page;
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final tabs = {
      'Primeirapag': PrimeirapagWidget(),
      'Categorias': CategoriasWidget(),
      'Welcomepage': SelecioneOpcaoWidget(),
      'eventoslist': EventoslistWidget(),
      'perfil': PerfilWidget(),
      'SelecioneOpcao': SelecioneOpcaoWidget(),
    };
    final navbarTabs = [
      'Primeirapag',
      'Categorias',
      'Welcomepage',
      'eventoslist',
    ];
    final resolvedIndex = navbarTabs.indexOf(_currentPageName);
    final currentIndex = resolvedIndex >= 0 ? resolvedIndex : 0;
    final myListingsAttention = FFAppState().myListingsAttentionCount < 0
        ? 0
        : FFAppState().myListingsAttentionCount;
    final favoritesAttention = FFAppState().favoritesAttentionCount < 0
        ? 0
        : FFAppState().favoritesAttentionCount;
    final profileAlertsCount = myListingsAttention + favoritesAttention;

    final MediaQueryData queryData = MediaQuery.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: !widget.disableResizeToAvoidBottomInset,
      body: Stack(
        children: [
          MediaQuery(
            data: queryData
                .removeViewInsets(removeBottom: true)
                .removeViewPadding(removeBottom: true),
            child:
                _currentPage ?? tabs[_currentPageName] ?? tabs['Primeirapag']!,
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0, right: 16.0),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    appLog('Perfil button tapped');
                    if (currentUserReference == null) {
                      appLog('Perfil button: user not logged, opening Login');
                      context.pushNamed(LoginWidget.routeName);
                      return;
                    }

                    appLog('Perfil button: opening PerfilWidget');
                    context.pushNamed(PerfilWidget.routeName);
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color:
                              FlutterFlowTheme.of(context).secondaryBackground,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 6,
                              color: Colors.black26,
                              offset: Offset(0, 2),
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.person,
                          color: FlutterFlowTheme.of(context).primary,
                        ),
                      ),
                      if (profileAlertsCount > 0)
                        Positioned(
                          right: -6,
                          bottom: -4,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE53935),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profileAlertsCount > 99
                                  ? '99+'
                                  : '$profileAlertsCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: FloatingNavbar(
        currentIndex: currentIndex,
        onTap: (i) => safeSetState(() {
          _currentPage = null;
          _currentPageName = navbarTabs[i];
        }),
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        selectedItemColor: FlutterFlowTheme.of(context).primaryBackground,
        unselectedItemColor: Color(0xFF959595),
        selectedBackgroundColor: FlutterFlowTheme.of(context).primary,
        borderRadius: 0.0,
        itemBorderRadius: 10.0,
        margin: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
        padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
        width: double.infinity,
        elevation: 4.0,
        items: [
          FloatingNavbarItem(
            customWidget: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home_outlined,
                  color: currentIndex == 0
                      ? FlutterFlowTheme.of(context).primaryBackground
                      : Color(0xFF959595),
                  size: 24.0,
                ),
                Text(
                  FFLocalizations.of(context).getVariableText(
                    ptText: 'Home',
                    enText: 'Home',
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: currentIndex == 0
                        ? FlutterFlowTheme.of(context).primaryBackground
                        : Color(0xFF959595),
                    fontSize: 11.0,
                  ),
                ),
              ],
            ),
          ),
          FloatingNavbarItem(
            customWidget: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.dashboard_rounded,
                  color: currentIndex == 1
                      ? FlutterFlowTheme.of(context).primaryBackground
                      : Color(0xFF959595),
                  size: 24.0,
                ),
                Text(
                  FFLocalizations.of(context).getVariableText(
                    ptText: 'Serviços',
                    enText: 'Services',
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: currentIndex == 1
                        ? FlutterFlowTheme.of(context).primaryBackground
                        : Color(0xFF959595),
                    fontSize: 11.0,
                  ),
                ),
              ],
            ),
          ),
          FloatingNavbarItem(
            customWidget: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_circle,
                  color: currentIndex == 2
                      ? FlutterFlowTheme.of(context).primaryBackground
                      : Color(0xFF959595),
                ),
                Text(
                  FFLocalizations.of(context).getVariableText(
                    ptText: 'Anuncie',
                    enText: 'Advertise',
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: currentIndex == 2
                        ? FlutterFlowTheme.of(context).primaryBackground
                        : Color(0xFF959595),
                    fontSize: 11.0,
                  ),
                ),
              ],
            ),
          ),
          FloatingNavbarItem(
            customWidget: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.event,
                  color: currentIndex == 3
                      ? FlutterFlowTheme.of(context).primaryBackground
                      : Color(0xFF959595),
                  size: 24.0,
                ),
                Text(
                  FFLocalizations.of(context).getVariableText(
                    ptText: 'Eventos',
                    enText: 'Events',
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: currentIndex == 3
                        ? FlutterFlowTheme.of(context).primaryBackground
                        : Color(0xFF959595),
                    fontSize: 11.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
