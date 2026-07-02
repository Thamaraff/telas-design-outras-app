import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/auth/base_auth_user_provider.dart';
import '/main.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';

import '/index.dart';

export 'package:go_router/go_router.dart';
export 'serialization_util.dart';

const kTransitionInfoKey = '__transition_info__';

GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class AppStateNotifier extends ChangeNotifier {
  AppStateNotifier._();

  static AppStateNotifier? _instance;
  static AppStateNotifier get instance => _instance ??= AppStateNotifier._();

  BaseAuthUser? initialUser;
  BaseAuthUser? user;
  bool showSplashImage = true;
  String? _redirectLocation;

  /// Determines whether the app will refresh and build again when a sign
  /// in or sign out happens. This is useful when the app is launched or
  /// on an unexpected logout. However, this must be turned off when we
  /// intend to sign in/out and then navigate or perform any actions after.
  /// Otherwise, this will trigger a refresh and interrupt the action(s).
  bool notifyOnAuthChange = true;

  bool get loading => user == null || showSplashImage;
  bool get loggedIn => user?.loggedIn ?? false;
  bool get initiallyLoggedIn => initialUser?.loggedIn ?? false;
  bool get shouldRedirect => loggedIn && _redirectLocation != null;

  String getRedirectLocation() => _redirectLocation!;
  bool hasRedirect() => _redirectLocation != null;
  void setRedirectLocationIfUnset(String loc) => _redirectLocation ??= loc;
  void clearRedirectLocation() => _redirectLocation = null;

  /// Mark as not needing to notify on a sign in / out when we intend
  /// to perform subsequent actions (such as navigation) afterwards.
  void updateNotifyOnAuthChange(bool notify) => notifyOnAuthChange = notify;

  void update(BaseAuthUser newUser) {
    final shouldUpdate =
        user?.uid == null || newUser.uid == null || user?.uid != newUser.uid;
    initialUser ??= newUser;
    user = newUser;
    // Refresh the app on auth change unless explicitly marked otherwise.
    // No need to update unless the user has changed.
    if (notifyOnAuthChange && shouldUpdate) {
      notifyListeners();
    }
    // Once again mark the notifier as needing to update on auth change
    // (in order to catch sign in / out events).
    updateNotifyOnAuthChange(true);
  }

  void stopShowingSplashImage() {
    showSplashImage = false;
    notifyListeners();
  }
}

GoRouter createRouter(AppStateNotifier appStateNotifier) => GoRouter(
      initialLocation: '/',
      debugLogDiagnostics: kDebugMode,
      refreshListenable: appStateNotifier,
      navigatorKey: appNavigatorKey,
      errorBuilder: (context, state) => NavBarPage(initialPage: 'Primeirapag'),
      routes: [
        FFRoute(
          name: '_initialize',
          path: '/',
          builder: (context, _) {
            final appState = FFAppState();
            if (!appState.hasCompletedInitialSelection) {
              return const EscolherRegiaoWidget(initialFlow: true);
            }
            return NavBarPage(initialPage: 'Primeirapag');
          },
        ),
        FFRoute(
          name: EscolherRegiaoWidget.routeName,
          path: EscolherRegiaoWidget.routePath,
          builder: (context, params) => const EscolherRegiaoWidget(),
        ),
        FFRoute(
            name: PrimeirapagWidget.routeName,
            path: PrimeirapagWidget.routePath,
            builder: (context, params) => params.isEmpty
                ? NavBarPage(initialPage: 'Primeirapag')
                : NavBarPage(
                    initialPage: 'Primeirapag',
                    page: PrimeirapagWidget(),
                  )),
        FFRoute(
          name: CategoriasWidget.routeName,
          path: CategoriasWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'Categorias')
              : CategoriasWidget(),
        ),
        FFRoute(
          name: ListaServicosCategoriaWidget.routeName,
          path: ListaServicosCategoriaWidget.routePath,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: ListaServicosCategoriaWidget(
              categoria: params.getParam(
                'categoria',
                ParamType.String,
              ),
            ),
          ),
        ),
        FFRoute(
            name: SobreWidget.routeName,
            path: SobreWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: SobreWidget(
                    profRef: params.getParam(
                      'profRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Profissionais'],
                    ),
                    publicView: params.getParam(
                          'publicView',
                          ParamType.bool,
                        ) ??
                        false,
                  ),
                )),
        FFRoute(
            name: ListaBemEstarWidget.routeName,
            path: ListaBemEstarWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ListaBemEstarWidget(),
                )),
        FFRoute(
          name: EventoslistWidget.routeName,
          path: EventoslistWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'eventoslist')
              : EventoslistWidget(),
        ),
        FFRoute(
            name: EventosDetalhesWidget.routeName,
            path: EventosDetalhesWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: EventosDetalhesWidget(
                    eventDetailsRef: params.getParam(
                      'eventDetailsRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Eventos'],
                    ),
                  ),
                )),
        FFRoute(
            name: EditarPerfilWidget.routeName,
            path: EditarPerfilWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: EditarPerfilWidget(),
                )),
        FFRoute(
          name: NotificacoesWidget.routeName,
          path: NotificacoesWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: NotificacoesWidget(),
          ),
        ),
        if (kDebugMode)
          FFRoute(
            name: PushDebugWidget.routeName,
            path: PushDebugWidget.routePath,
            requireAuth: true,
            builder: (context, params) => PushDebugWidget(),
          ),
        FFRoute(
          name: SearchBusinessWidget.routeName,
          path: SearchBusinessWidget.routePath,
          builder: (context, params) => SearchBusinessWidget(),
        ),
        FFRoute(
          name: TermosBusinessWidget.routeName,
          path: TermosBusinessWidget.routePath,
          builder: (context, params) => TermosBusinessWidget(),
        ),
        FFRoute(
          name: TermosEventoWidget.routeName,
          path: TermosEventoWidget.routePath,
          builder: (context, params) => TermosEventoWidget(),
        ),
        FFRoute(
            name: PoliticadeprivacidadeWidget.routeName,
            path: PoliticadeprivacidadeWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: PoliticadeprivacidadeWidget(),
                )),
        FFRoute(
          name: DuvidasSugestoesWidget.routeName,
          path: DuvidasSugestoesWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: DuvidasSugestoesWidget(),
          ),
        ),
        FFRoute(
          name: SupportRequestDetalhesWidget.routeName,
          path: SupportRequestDetalhesWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: SupportRequestDetalhesWidget(
              supportRequestRef: params.getParam(
                'supportRequestRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['support_requests'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: PerfilWidget.routeName,
          path: PerfilWidget.routePath,
          requireAuth: true,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'perfil')
              : PerfilWidget(),
        ),
        FFRoute(
          name: CadastrarEventoWidget.routeName,
          path: CadastrarEventoWidget.routePath,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: CadastrarEventoWidget(),
          ),
        ),
        FFRoute(
            name: MeusservicosWidget.routeName,
            path: MeusservicosWidget.routePath,
            requireAuth: true,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: MeusservicosWidget(),
                )),
        FFRoute(
            name: ListaBelezaWidget.routeName,
            path: ListaBelezaWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ListaBelezaWidget(),
                )),
        FFRoute(
            name: ListaComidaWidget.routeName,
            path: ListaComidaWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ListaComidaWidget(),
                )),
        FFRoute(
            name: ListaCursosWidget.routeName,
            path: ListaCursosWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ListaCursosWidget(),
                )),
        FFRoute(
            name: EditarEventWidget.routeName,
            path: EditarEventWidget.routePath,
            requireAuth: true,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: EditarEventWidget(
                    eventDetailsRef: params.getParam(
                      'eventDetailsRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Eventos'],
                    ),
                  ),
                )),
        FFRoute(
            name: EditarBusinessWidget.routeName,
            path: EditarBusinessWidget.routePath,
            requireAuth: true,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: EditarBusinessWidget(
                    businessRef: params.getParam(
                      'businessRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Profissionais'],
                    ),
                    reactivateFlow: params.getParam(
                          'reactivate',
                          ParamType.bool,
                        ) ??
                        false,
                  ),
                )),
        FFRoute(
          name: LoginWidget.routeName,
          path: LoginWidget.routePath,
          builder: (context, params) => LoginWidget(),
        ),
        FFRoute(
            name: ListaOutrosWidget.routeName,
            path: ListaOutrosWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ListaOutrosWidget(),
                )),
        FFRoute(
          name: SearchEventosWidget.routeName,
          path: SearchEventosWidget.routePath,
          builder: (context, params) => SearchEventosWidget(),
        ),
        FFRoute(
          name: FavoritosWidget.routeName,
          path: FavoritosWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: FavoritosWidget(),
          ),
        ),
        FFRoute(
            name: PausarAnuncioWidget.routeName,
            path: PausarAnuncioWidget.routePath,
            requireAuth: true,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: PausarAnuncioWidget(
                    businessRef: params.getParam(
                      'businessRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Profissionais'],
                    ),
                    eventRef: params.getParam(
                      'eventRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Eventos'],
                    ),
                    isCancel: params.getParam(
                          'isCancel',
                          ParamType.bool,
                        ) ??
                        false,
                  ),
                )),
        FFRoute(
            name: ReativarAnuncioWidget.routeName,
            path: ReativarAnuncioWidget.routePath,
            requireAuth: true,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ReativarAnuncioWidget(
                    businessRef: params.getParam(
                      'businessRef',
                      ParamType.DocumentReference,
                      isList: false,
                      collectionNamePath: ['Profissionais'],
                    ),
                  ),
                )),
        FFRoute(
          name: MinhasSolicitacoesWidget.routeName,
          path: MinhasSolicitacoesWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: MinhasSolicitacoesWidget(
              businessRef: params.getParam(
                'businessRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Profissionais'],
              ),
              eventRef: params.getParam(
                'eventRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Eventos'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: DetalhesSolicitacaoWidget.routeName,
          path: DetalhesSolicitacaoWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: DetalhesSolicitacaoWidget(
              requestRef: params.getParam(
                'requestRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['admin_requests'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: AdminDashboardWidget.routeName,
          path: AdminDashboardWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: AdminDashboardWidget(),
          ),
        ),
        FFRoute(
          name: AdminSolicitacaoDetalhesWidget.routeName,
          path: AdminSolicitacaoDetalhesWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: AdminSolicitacaoDetalhesWidget(
              requestRef: params.getParam(
                'requestRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['admin_requests'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: ImpulsionarAnuncioWidget.routeName,
          path: ImpulsionarAnuncioWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: ImpulsionarAnuncioWidget(
              businessRef: params.getParam(
                'businessRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Profissionais'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: ResumoImpulsionamentoWidget.routeName,
          path: ResumoImpulsionamentoWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: ResumoImpulsionamentoWidget(
              businessRef: params.getParam(
                'businessRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Profissionais'],
              ),
              homepageType: params.getParam(
                'homepageType',
                ParamType.String,
              ),
              homepageDays: params.getParam(
                'homepageDays',
                ParamType.int,
              ),
              uploadedPromoImage: params.getParam(
                'uploadedPromoImage',
                ParamType.String,
              ),
            ),
          ),
        ),
        FFRoute(
          name: ResumoImpulsionamentoEventoWidget.routeName,
          path: ResumoImpulsionamentoEventoWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: ResumoImpulsionamentoEventoWidget(
              eventRef: params.getParam(
                'eventRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Eventos'],
              ),
              homepageType: params.getParam(
                'homepageType',
                ParamType.String,
              ),
              homepageDays: params.getParam(
                'homepageDays',
                ParamType.int,
              ),
              uploadedPromoImage: params.getParam(
                'uploadedPromoImage',
                ParamType.String,
              ),
            ),
          ),
        ),
        FFRoute(
          name: GerenciarAnuncioBusinessWidget.routeName,
          path: GerenciarAnuncioBusinessWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: GerenciarAnuncioBusinessWidget(
              businessRef: params.getParam(
                'businessRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Profissionais'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: GerenciarAnuncioEventoWidget.routeName,
          path: GerenciarAnuncioEventoWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: GerenciarAnuncioEventoWidget(
              eventRef: params.getParam(
                'eventRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Eventos'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: ImpulsionarAnuncioEventoWidget.routeName,
          path: ImpulsionarAnuncioEventoWidget.routePath,
          requireAuth: true,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: ImpulsionarAnuncioEventoWidget(
              eventRef: params.getParam(
                'eventRef',
                ParamType.DocumentReference,
                isList: false,
                collectionNamePath: ['Eventos'],
              ),
            ),
          ),
        ),
        FFRoute(
          name: 'Welcomepage',
          path: '/welcomepage',
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'SelecioneOpcao')
              : SelecioneOpcaoWidget(),
        ),
        FFRoute(
          name: SelecioneOpcaoWidget.routeName,
          path: SelecioneOpcaoWidget.routePath,
          builder: (context, params) => params.isEmpty
              ? NavBarPage(initialPage: 'SelecioneOpcao')
              : SelecioneOpcaoWidget(),
        ),
        FFRoute(
          name: AnuncieBusinessWidget.routeName,
          path: AnuncieBusinessWidget.routePath,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: AnuncieBusinessWidget(),
          ),
        ),
        FFRoute(
          name: EscolhaPlanoBusinessWidget.routeName,
          path: EscolhaPlanoBusinessWidget.routePath,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: EscolhaPlanoBusinessWidget(),
          ),
        ),
        FFRoute(
          name: CadastrarBusinessWidget.routeName,
          path: CadastrarBusinessWidget.routePath,
          builder: (context, params) => NavBarPage(
            initialPage: '',
            page: CadastrarBusinessWidget(),
          ),
        ),
        FFRoute(
            name: ResumoPagamentoWidget.routeName,
            path: ResumoPagamentoWidget.routePath,
            builder: (context, params) => NavBarPage(
                  initialPage: '',
                  page: ResumoPagamentoWidget(),
                ))
      ].map((r) => r.toRoute(appStateNotifier)).toList(),
      observers: [routeObserver],
    );

extension NavParamExtensions on Map<String, String?> {
  Map<String, String> get withoutNulls => Map.fromEntries(
        entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
}

extension NavigationExtensions on BuildContext {
  void goNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : goNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void pushNamedAuth(
    String name,
    bool mounted, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    Object? extra,
    bool ignoreRedirect = false,
  }) =>
      !mounted || GoRouter.of(this).shouldRedirect(ignoreRedirect)
          ? null
          : pushNamed(
              name,
              pathParameters: pathParameters,
              queryParameters: queryParameters,
              extra: extra,
            );

  void safePop() {
    if (canPop()) {
      pop();
    } else {
      goNamed(PrimeirapagWidget.routeName);
    }
  }
}

extension GoRouterExtensions on GoRouter {
  AppStateNotifier get appState => AppStateNotifier.instance;
  void prepareAuthEvent([bool ignoreRedirect = false]) =>
      appState.hasRedirect() && !ignoreRedirect
          ? null
          : appState.updateNotifyOnAuthChange(false);
  bool shouldRedirect(bool ignoreRedirect) =>
      !ignoreRedirect && appState.hasRedirect();
  void clearRedirectLocation() => appState.clearRedirectLocation();
  void setRedirectLocationIfUnset(String location) =>
      appState.setRedirectLocationIfUnset(location);
}

extension _GoRouterStateExtensions on GoRouterState {
  Map<String, dynamic> get extraMap =>
      extra != null ? extra as Map<String, dynamic> : {};
  Map<String, dynamic> get allParams => <String, dynamic>{}
    ..addAll(pathParameters)
    ..addAll(uri.queryParameters)
    ..addAll(extraMap);
  TransitionInfo get transitionInfo => extraMap.containsKey(kTransitionInfoKey)
      ? extraMap[kTransitionInfoKey] as TransitionInfo
      : TransitionInfo.appDefault();
}

class FFParameters {
  FFParameters(this.state, [this.asyncParams = const {}]);

  final GoRouterState state;
  final Map<String, Future<dynamic> Function(String)> asyncParams;

  Map<String, dynamic> futureParamValues = {};

  // Parameters are empty if the params map is empty or if the only parameter
  // present is the special extra parameter reserved for the transition info.
  bool get isEmpty =>
      state.allParams.isEmpty ||
      (state.allParams.length == 1 &&
          state.extraMap.containsKey(kTransitionInfoKey));
  bool isAsyncParam(MapEntry<String, dynamic> param) =>
      asyncParams.containsKey(param.key) && param.value is String;
  bool get hasFutures => state.allParams.entries.any(isAsyncParam);
  Future<bool> completeFutures() => Future.wait(
        state.allParams.entries.where(isAsyncParam).map(
          (param) async {
            final doc = await asyncParams[param.key]!(param.value)
                .onError((_, __) => null);
            if (doc != null) {
              futureParamValues[param.key] = doc;
              return true;
            }
            return false;
          },
        ),
      ).onError((_, __) => [false]).then((v) => v.every((e) => e));

  dynamic getParam<T>(
    String paramName,
    ParamType type, {
    bool isList = false,
    List<String>? collectionNamePath,
  }) {
    if (futureParamValues.containsKey(paramName)) {
      return futureParamValues[paramName];
    }
    if (!state.allParams.containsKey(paramName)) {
      return null;
    }
    final param = state.allParams[paramName];
    // Got parameter from `extras`, so just directly return it.
    if (param is! String) {
      return param;
    }
    // Return serialized value.
    return deserializeParam<T>(
      param,
      type,
      isList,
      collectionNamePath: collectionNamePath,
    );
  }
}

class FFRoute {
  const FFRoute({
    required this.name,
    required this.path,
    required this.builder,
    this.requireAuth = false,
    this.asyncParams = const {},
    this.routes = const [],
  });

  final String name;
  final String path;
  final bool requireAuth;
  final Map<String, Future<dynamic> Function(String)> asyncParams;
  final Widget Function(BuildContext, FFParameters) builder;
  final List<GoRoute> routes;

  GoRoute toRoute(AppStateNotifier appStateNotifier) => GoRoute(
        name: name,
        path: path,
        redirect: (context, state) {
          if (appStateNotifier.shouldRedirect) {
            final redirectLocation = appStateNotifier.getRedirectLocation();
            appStateNotifier.clearRedirectLocation();
            return redirectLocation;
          }
          return null;
        },
        pageBuilder: (context, state) {
          fixStatusBarOniOS16AndBelow(context);
          final ffParams = FFParameters(state, asyncParams);
          final page = ffParams.hasFutures
              ? FutureBuilder(
                  future: ffParams.completeFutures(),
                  builder: (context, _) => builder(context, ffParams),
                )
              : builder(context, ffParams);
          final child = appStateNotifier.loading
              ? Container(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  child: Image.asset(
                    'assets/images/Arapey_(5).gif',
                    fit: BoxFit.contain,
                  ),
                )
              : page;

          final transitionInfo = state.transitionInfo;
          return transitionInfo.hasTransition
              ? CustomTransitionPage(
                  key: state.pageKey,
                  child: child,
                  transitionDuration: transitionInfo.duration,
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) =>
                          PageTransition(
                    type: transitionInfo.transitionType,
                    duration: transitionInfo.duration,
                    reverseDuration: transitionInfo.duration,
                    alignment: transitionInfo.alignment,
                    child: child,
                  ).buildTransitions(
                    context,
                    animation,
                    secondaryAnimation,
                    child,
                  ),
                )
              : MaterialPage(key: state.pageKey, child: child);
        },
        routes: routes,
      );
}

class TransitionInfo {
  const TransitionInfo({
    required this.hasTransition,
    this.transitionType = PageTransitionType.fade,
    this.duration = const Duration(milliseconds: 300),
    this.alignment,
  });

  final bool hasTransition;
  final PageTransitionType transitionType;
  final Duration duration;
  final Alignment? alignment;

  static TransitionInfo appDefault() => TransitionInfo(hasTransition: false);
}

class RootPageContext {
  const RootPageContext(this.isRootPage, [this.errorRoute]);
  final bool isRootPage;
  final String? errorRoute;

  static bool isInactiveRootPage(BuildContext context) {
    final rootPageContext = context.read<RootPageContext?>();
    final isRootPage = rootPageContext?.isRootPage ?? false;
    final location = GoRouterState.of(context).uri.toString();
    return isRootPage &&
        location != '/' &&
        location != rootPageContext?.errorRoute;
  }

  static Widget wrap(Widget child, {String? errorRoute}) => Provider.value(
        value: RootPageContext(true, errorRoute),
        child: child,
      );
}

extension GoRouterLocationExtension on GoRouter {
  String getCurrentLocation() {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}
