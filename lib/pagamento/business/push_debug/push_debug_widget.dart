import 'dart:convert';

import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/notifications/push_notifications_manager.dart';
import 'package:flutter/material.dart';

class PushDebugWidget extends StatefulWidget {
  const PushDebugWidget({super.key});

  static String routeName = 'pushDebug';
  static String routePath = '/pushDebug';

  @override
  State<PushDebugWidget> createState() => _PushDebugWidgetState();
}

class _PushDebugWidgetState extends State<PushDebugWidget> {
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await PushNotificationsManager.instance.refreshDebugSnapshot();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  String _pretty(dynamic value) {
    if (value == null) return '-';
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    bool selectable = true,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: FlutterFlowTheme.of(context).alternate),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FlutterFlowTheme.of(context).titleSmall.override(
                  fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleSmallIsCustom,
                ),
          ),
          const SizedBox(height: 8.0),
          selectable
              ? SelectableText(
                  value,
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily: 'monospace',
                        letterSpacing: 0.0,
                        useGoogleFonts: false,
                      ),
                )
              : Text(
                  value,
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = FFLocalizations.of(context);
    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        elevation: 2.0,
        leading: FlutterFlowIconButton(
          borderColor: Colors.transparent,
          borderRadius: 20.0,
          borderWidth: 1.0,
          buttonSize: 44.0,
          icon: Icon(
            Icons.arrow_back_rounded,
            color: FlutterFlowTheme.of(context).primary,
            size: 28.0,
          ),
          onPressed: () async => context.safePop(),
        ),
        title: Text(
          t.getVariableText(
            ptText: 'Push Debug',
            enText: 'Push Debug',
          ),
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        actions: [
          IconButton(
            onPressed: _isRefreshing ? null : _refresh,
            icon: _isRefreshing
                ? SizedBox(
                    width: 18.0,
                    height: 18.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      color: FlutterFlowTheme.of(context).primary,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: true,
        child: ValueListenableBuilder<PushDebugSnapshot>(
          valueListenable: PushNotificationsManager.instance.debugSnapshotNotifier,
          builder: (context, snapshot, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(
                    title: t.getVariableText(
                      ptText: 'Status de autorização',
                      enText: 'Authorization status',
                    ),
                    value:
                        '${snapshot.authorizationStatus}\nalert: ${snapshot.alertSetting}\nsound: ${snapshot.soundSetting}\nbadge: ${snapshot.badgeSetting}',
                  ),
                  const SizedBox(height: 10.0),
                  _buildInfoCard(
                    title: 'FCM token',
                    value: snapshot.fcmToken ?? '-',
                  ),
                  const SizedBox(height: 10.0),
                  _buildInfoCard(
                    title: 'APNs token (iOS)',
                    value: snapshot.apnsToken ?? '-',
                  ),
                  const SizedBox(height: 10.0),
                  _buildInfoCard(
                    title: t.getVariableText(
                      ptText: 'Última payload em foreground',
                      enText: 'Last foreground payload',
                    ),
                    value: _pretty(snapshot.lastForegroundPayload),
                  ),
                  const SizedBox(height: 10.0),
                  _buildInfoCard(
                    title: t.getVariableText(
                      ptText: 'Última payload ao abrir app',
                      enText: 'Last opened-app payload',
                    ),
                    value: _pretty(snapshot.lastOpenedAppPayload),
                  ),
                  const SizedBox(height: 10.0),
                  _buildInfoCard(
                    title: t.getVariableText(
                      ptText: 'Última atualização',
                      enText: 'Last updated',
                    ),
                    value: snapshot.lastUpdatedAt?.toIso8601String() ?? '-',
                    selectable: false,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
