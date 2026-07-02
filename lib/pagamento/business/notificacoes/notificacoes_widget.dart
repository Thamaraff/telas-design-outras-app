import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/permissions_util.dart';
import '/notifications/push_notifications_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'notificacoes_model.dart';
export 'notificacoes_model.dart';

class NotificacoesWidget extends StatefulWidget {
  const NotificacoesWidget({super.key});

  static String routeName = 'Notificacoes';
  static String routePath = '/notificacoes';

  @override
  State<NotificacoesWidget> createState() => _NotificacoesWidgetState();
}

class _NotificacoesWidgetState extends State<NotificacoesWidget> {
  late NotificacoesModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  bool _appNotificationsEnabled = true;
  bool _systemNotificationsEnabled = true;

  bool _eventRemindersEnabled = true;
  bool _paymentAlertsEnabled = true;
  bool _requestUpdatesEnabled = true;
  bool _appNewsEnabled = true;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NotificacoesModel());
    _loadNotificationSettings();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  bool get _canUseInAppNotifications =>
      _systemNotificationsEnabled && _appNotificationsEnabled;

  BoxDecoration _notificationCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: FlutterFlowTheme.of(context).secondaryBackground,
      boxShadow: const [
        BoxShadow(
          blurRadius: 0.0,
          color: Color(0x567A7A7A),
          offset: Offset(0.0, 2.0),
        )
      ],
      border: Border.all(
        color: const Color(0xFFDFB23C),
        width: 0.2,
      ),
      borderRadius: BorderRadius.circular(10.0),
    );
  }

  Future<void> _loadNotificationSettings() async {
    final appEnabled =
        (currentUserDocument?.snapshotData['notificationsEnabled'] as bool?) ??
            true;
    final eventRemindersEnabled =
        (currentUserDocument?.snapshotData['eventRemindersEnabled'] as bool?) ??
            true;
    final paymentAlertsEnabled =
        (currentUserDocument?.snapshotData['paymentAlertsEnabled'] as bool?) ??
            true;
    final requestUpdatesEnabled =
        (currentUserDocument?.snapshotData['requestUpdatesEnabled'] as bool?) ??
            true;
    final appNewsEnabled =
        (currentUserDocument?.snapshotData['appNewsEnabled'] as bool?) ?? true;

    bool systemEnabled = true;
    try {
      systemEnabled = await getPermissionStatus(notificationsPermission);
    } catch (_) {
      systemEnabled = true;
    }

    var normalizedAppEnabled = appEnabled;
    if (!systemEnabled && normalizedAppEnabled) {
      normalizedAppEnabled = false;
      if (currentUserReference != null) {
        await currentUserReference!.set(
          {
            'notificationsEnabled': false,
            'notificationsUpdatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    }

    if (!mounted) return;
    safeSetState(() {
      _appNotificationsEnabled = normalizedAppEnabled;
      _systemNotificationsEnabled = systemEnabled;
      _eventRemindersEnabled = eventRemindersEnabled;
      _paymentAlertsEnabled = paymentAlertsEnabled;
      _requestUpdatesEnabled = requestUpdatesEnabled;
      _appNewsEnabled = appNewsEnabled;
      _isLoading = false;
    });
  }

  Future<void> _savePreferences(Map<String, dynamic> values) async {
    if (currentUserReference == null) return;
    await currentUserReference!.set(
      {
        ...values,
        'notificationsUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> _setAppNotificationsEnabled(bool value) async {
    safeSetState(() => _appNotificationsEnabled = value);
    await _savePreferences({'notificationsEnabled': value});
  }

  Future<void> _setCategoryToggle(String key, bool value) async {
    safeSetState(() {
      if (key == 'eventRemindersEnabled') _eventRemindersEnabled = value;
      if (key == 'paymentAlertsEnabled') _paymentAlertsEnabled = value;
      if (key == 'requestUpdatesEnabled') _requestUpdatesEnabled = value;
      if (key == 'appNewsEnabled') _appNewsEnabled = value;
    });
    await _savePreferences({key: value});
  }

  Future<void> _requestSystemPermission() async {
    await requestPermission(notificationsPermission);
    await PushNotificationsManager.instance.refreshAfterPermissionGranted();
    await _loadNotificationSettings();
  }

  Future<void> _openDeviceSettings() async {
    await openAppSettings();
  }

  Widget _categoryTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      dense: true,
      contentPadding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
      title: Text(
        title,
        style: FlutterFlowTheme.of(context).bodyMedium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = FFLocalizations.of(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 30.0,
            ),
            onPressed: () async {
              context.safePop();
            },
          ),
          title: Text(
            t.getVariableText(
              ptText: 'Notificações',
              enText: 'Notifications',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: _isLoading
              ? Center(
                  child: SizedBox(
                    width: 24.0,
                    height: 24.0,
                    child: CircularProgressIndicator(
                      color: FlutterFlowTheme.of(context).primary,
                      strokeWidth: 2.0,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(12.0, 16.0, 12.0, 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: _notificationCardDecoration(context),
                          child: SwitchListTile.adaptive(
                            value: _canUseInAppNotifications,
                            onChanged: _systemNotificationsEnabled
                                ? (value) async {
                                    await _setAppNotificationsEnabled(value);
                                  }
                                : null,
                            secondary: Icon(
                              Icons.notifications_active_outlined,
                              color: FlutterFlowTheme.of(context).primary,
                            ),
                            title: Text(
                              t.getVariableText(
                                ptText: 'Notificações do app',
                                enText: 'App notifications',
                              ),
                              style: FlutterFlowTheme.of(context).bodyLarge,
                            ),
                            subtitle: Text(
                              t.getVariableText(
                                ptText: 'Receba alertas e lembretes do app',
                                enText: 'Receive app alerts and reminders',
                              ),
                              style: FlutterFlowTheme.of(context).labelMedium,
                            ),
                            contentPadding: EdgeInsetsDirectional.fromSTEB(
                                8.0, 2.0, 8.0, 2.0),
                          ),
                        ),
                        if (!_systemNotificationsEnabled)
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 12.0, 0.0, 0.0),
                            child: Container(
                              width: double.infinity,
                              decoration: _notificationCardDecoration(context),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    14.0, 14.0, 14.0, 14.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: FlutterFlowTheme.of(context)
                                              .warning,
                                          size: 20.0,
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                                EdgeInsetsDirectional.fromSTEB(
                                                    8.0, 0.0, 0.0, 0.0),
                                            child: Text(
                                              t.getVariableText(
                                                ptText:
                                                    'Notificações bloqueadas no seu celular',
                                                enText:
                                                    'Notifications are blocked on your phone',
                                              ),
                                              style: FlutterFlowTheme.of(
                                                      context)
                                                  .bodyMedium
                                                  .override(
                                                    fontFamily:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMediumFamily,
                                                    letterSpacing: 0.0,
                                                    fontWeight: FontWeight.w600,
                                                    useGoogleFonts:
                                                        !FlutterFlowTheme.of(
                                                                context)
                                                            .bodyMediumIsCustom,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 8.0, 0.0, 0.0),
                                      child: Text(
                                        t.getVariableText(
                                          ptText:
                                              'Para receber alertas, você precisa permitir notificações nas configurações do seu dispositivo.',
                                          enText:
                                              'To receive alerts, allow notifications in your device settings.',
                                        ),
                                        style: FlutterFlowTheme.of(context)
                                            .labelMedium,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 12.0, 0.0, 0.0),
                                      child: Wrap(
                                        spacing: 8.0,
                                        runSpacing: 8.0,
                                        children: [
                                          FFButtonWidget(
                                            onPressed: _requestSystemPermission,
                                            text: t.getVariableText(
                                              ptText: 'Permitir agora',
                                              enText: 'Allow now',
                                            ),
                                            options: FFButtonOptions(
                                              height: 38.0,
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      14.0, 0.0, 14.0, 0.0),
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .primary,
                                              textStyle:
                                                  FlutterFlowTheme.of(context)
                                                      .labelLarge
                                                      .override(
                                                        fontFamily:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelLargeFamily,
                                                        color: Colors.white,
                                                        letterSpacing: 0.0,
                                                        useGoogleFonts:
                                                            !FlutterFlowTheme
                                                                    .of(context)
                                                                .labelLargeIsCustom,
                                                      ),
                                              elevation: 2.0,
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                          ),
                                          FFButtonWidget(
                                            onPressed: _openDeviceSettings,
                                            text: t.getVariableText(
                                              ptText: 'Abrir configurações',
                                              enText: 'Open settings',
                                            ),
                                            options: FFButtonOptions(
                                              height: 38.0,
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(
                                                      14.0, 0.0, 14.0, 0.0),
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .secondaryBackground,
                                              textStyle: FlutterFlowTheme.of(
                                                      context)
                                                  .labelLarge
                                                  .override(
                                                    fontFamily:
                                                        FlutterFlowTheme.of(
                                                                context)
                                                            .labelLargeFamily,
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                    letterSpacing: 0.0,
                                                    useGoogleFonts:
                                                        !FlutterFlowTheme.of(
                                                                context)
                                                            .labelLargeIsCustom,
                                                  ),
                                              elevation: 0.0,
                                              borderSide: BorderSide(
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .alternate,
                                                width: 1.0,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (_canUseInAppNotifications)
                          Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                                0.0, 12.0, 0.0, 0.0),
                            child: Container(
                              width: double.infinity,
                              decoration: _notificationCardDecoration(context),
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    14.0, 10.0, 14.0, 10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.getVariableText(
                                        ptText: 'Categorias de notificação',
                                        enText: 'Notification categories',
                                      ),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMediumFamily,
                                            letterSpacing: 0.0,
                                            fontWeight: FontWeight.w600,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .bodyMediumIsCustom,
                                          ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    _categoryTile(
                                      title: t.getVariableText(
                                        ptText: 'Lembretes de eventos',
                                        enText: 'Event reminders',
                                      ),
                                      value: _eventRemindersEnabled,
                                      onChanged: (value) async {
                                        await _setCategoryToggle(
                                          'eventRemindersEnabled',
                                          value,
                                        );
                                      },
                                    ),
                                    _categoryTile(
                                      title: t.getVariableText(
                                        ptText: 'Atualizações de pagamento',
                                        enText: 'Payment updates',
                                      ),
                                      value: _paymentAlertsEnabled,
                                      onChanged: (value) async {
                                        await _setCategoryToggle(
                                          'paymentAlertsEnabled',
                                          value,
                                        );
                                      },
                                    ),
                                    _categoryTile(
                                      title: t.getVariableText(
                                        ptText:
                                            'Atualizações de favoritos e solicitações',
                                        enText:
                                            'Favorite and request updates',
                                      ),
                                      value: _requestUpdatesEnabled,
                                      onChanged: (value) async {
                                        await _setCategoryToggle(
                                          'requestUpdatesEnabled',
                                          value,
                                        );
                                      },
                                    ),
                                    _categoryTile(
                                      title: t.getVariableText(
                                        ptText: 'Novidades do app',
                                        enText: 'App news',
                                      ),
                                      value: _appNewsEnabled,
                                      onChanged: (value) async {
                                        await _setCategoryToggle(
                                          'appNewsEnabled',
                                          value,
                                        );
                                      },
                                    ),
                                  ],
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
    );
  }
}
