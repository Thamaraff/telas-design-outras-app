import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pagamento/business/criar_atualizacao/criar_atualizacao_widget.dart';
import '/pagamento/business/gerenciar_atualizacoes/gerenciar_atualizacoes_widget.dart';
import '/pagamento/business/impulsionar_anuncio_online/impulsionar_anuncio_online_widget.dart';
import '/utils/business_plan_utils.dart';
import '/utils/listing_attention_seen_store.dart';
import '/widgets/app_network_image.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class GerenciarAnuncioBusinessWidget extends StatefulWidget {
  const GerenciarAnuncioBusinessWidget({
    super.key,
    required this.businessRef,
  });

  final DocumentReference? businessRef;

  static String routeName = 'GerenciarAnuncioBusiness';
  static String routePath = '/gerenciar-anuncio-business';

  @override
  State<GerenciarAnuncioBusinessWidget> createState() =>
      _GerenciarAnuncioBusinessWidgetState();
}

class _GerenciarAnuncioBusinessWidgetState
    extends State<GerenciarAnuncioBusinessWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _portalNoticeShown = false;
  bool _autoSyncTriggered = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  DocumentReference? _businessRefFromUri(BuildContext context) {
    final rawParam =
        (GoRouterState.of(context).uri.queryParameters['businessRef'] ?? '')
            .trim();
    if (rawParam.isEmpty) return null;

    final decodedPath = Uri.decodeComponent(rawParam).trim();
    if (decodedPath.isEmpty) return null;

    try {
      return FirebaseFirestore.instance.doc(decodedPath);
    } catch (_) {
      return null;
    }
  }

  String _statusRawStored(ProfissionaisRecord prof) =>
      ((prof.snapshotData['status'] as String?) ?? '').toLowerCase().trim();

  String _statusRaw(ProfissionaisRecord prof) {
    final stored = _statusRawStored(prof);
    final subscriptionStatus = _subscriptionStatusRaw(prof);
    final attention = _paymentAttention(prof);

    // UI self-heal when payment already recovered but status field is stale.
    if (stored == 'paused_payment_issue' &&
        !attention &&
        (subscriptionStatus == 'active' || subscriptionStatus == 'trialing')) {
      return 'active';
    }
    return stored;
  }

  String _statusLabel(ProfissionaisRecord prof) {
    final status = _statusRaw(prof);
    if (status == 'active') return _t('Ativo', 'Active');
    if (status == 'paused_payment_issue')
      return _t('Pagamento pendente', 'Payment pending');
    if (status == 'pending') return _t('Em análise', 'Under review');
    if (status == 'rejected') return _t('Rejeitado', 'Rejected');
    if (status == 'cancel_scheduled' || status == 'pause_scheduled') {
      return _t('Encerrando', 'Ending');
    }
    if (status == 'paused') return _t('Pausado', 'Paused');
    if (status == 'expired') return _t('Expirado', 'Expired');
    if (status == 'cancel_pending')
      return _t('Cancelamento pendente', 'Cancellation pending');
    return prof.publico
        ? _t('Ativo', 'Active')
        : _t('Em análise', 'Under review');
  }

  Color _statusColor(BuildContext context, ProfissionaisRecord prof) {
    final label = _statusLabel(prof);
    if (label == _t('Ativo', 'Active')) return const Color(0xFF1B8E3E);
    if (label == _t('Pagamento pendente', 'Payment pending'))
      return FlutterFlowTheme.of(context).error;
    if (label == _t('Em análise', 'Under review'))
      return const Color(0xFFCC8A00);
    if (label == _t('Rejeitado', 'Rejected'))
      return FlutterFlowTheme.of(context).error;
    if (label == _t('Encerrando', 'Ending')) return const Color(0xFF6D6D6D);
    if (label == _t('Pausado', 'Paused'))
      return FlutterFlowTheme.of(context).secondaryText;
    return FlutterFlowTheme.of(context).error;
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is int) {
      if (value > 1000000000000)
        return DateTime.fromMillisecondsSinceEpoch(value);
      return DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    if (value is String && value.trim().isNotEmpty) {
      final asInt = int.tryParse(value.trim());
      if (asInt != null) {
        if (asInt > 1000000000000)
          return DateTime.fromMillisecondsSinceEpoch(asInt);
        return DateTime.fromMillisecondsSinceEpoch(asInt * 1000);
      }
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  DateTime? _periodEnd(ProfissionaisRecord prof) {
    for (final key in const [
      'nextBillingDate',
      'trialEndDate',
      'activeUntil',
      'currentPeriodEnd',
      'periodEnd',
      'subscriptionCurrentPeriodEnd',
      'billingPeriodEnd',
      'expiresAt',
      'expirationDate',
      'expiryDate',
    ]) {
      final parsed = _parseDate(prof.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  DateTime? _lastUpdatedAt(ProfissionaisRecord prof) {
    for (final key in const [
      'updatedAt',
      'modifiedAt',
      'editSubmittedAt',
      'reactivatedAt',
      'pausedAt',
      'createdAt',
    ]) {
      final parsed = _parseDate(prof.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  String _subscriptionStatusRaw(ProfissionaisRecord prof) {
    return ((prof.snapshotData['subscriptionStatus'] as String?) ?? '')
        .toLowerCase()
        .trim();
  }

  String _planLabel(ProfissionaisRecord prof) {
    final planType = normalizeBusinessPlanType(
      (prof.snapshotData['planType'] ?? '').toString(),
    );
    return businessPlanTitle(
      planType,
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
  }

  Future<void> _openAdditionalPromotion(ProfissionaisRecord prof) async {
    final planType = normalizeBusinessPlanType(
      (prof.snapshotData['planType'] ?? '').toString(),
    );
    if (isOnlineBusinessPlan(planType)) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ImpulsionarAnuncioOnlineWidget(
            businessRef: prof.reference,
          ),
        ),
      );
      return;
    }

    context.pushNamed(
      ImpulsionarAnuncioWidget.routeName,
      queryParameters: {
        'businessRef':
            serializeParam(prof.reference, ParamType.DocumentReference),
      }.withoutNulls,
    );
  }

  String _billingStatusLine(ProfissionaisRecord prof) {
    final end = _periodEnd(prof);
    if (end == null) return '-';
    final formatted = DateFormat('dd MMM yy', 'en_US').format(end);
    if (_statusRaw(prof) == 'cancel_scheduled' ||
        _statusRaw(prof) == 'pause_scheduled') {
      return _t('Ativo até: $formatted', 'Active until: $formatted');
    }
    final subStatus = _subscriptionStatusRaw(prof);
    if (subStatus == 'trialing') {
      return _t(
          'Primeira cobrança em: $formatted', 'First charge on: $formatted');
    }
    return _t('Próxima cobrança em: $formatted', 'Next charge on: $formatted');
  }

  bool _hasHighlightRequest(ProfissionaisRecord prof) {
    final data = prof.snapshotData;
    final homepageRequested = data['homepageRequested'] == true;
    final homepage = data['homepage'] == true;
    final homepageStatus =
        ((data['homepageStatus'] as String?) ?? '').toLowerCase().trim();
    final highlightStatus =
        ((data['highlightStatus'] as String?) ?? '').toLowerCase().trim();
    return homepageRequested ||
        homepage ||
        homepageStatus.isNotEmpty ||
        highlightStatus.isNotEmpty ||
        data['homepageType'] != null ||
        data['homepageDays'] != null;
  }

  DateTime? _highlightStartDate(ProfissionaisRecord prof) {
    for (final key in const [
      'homepageStartDate',
      'startDate',
      'highlightStartDate',
      'featuredFrom',
    ]) {
      final parsed = _parseDate(prof.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  DateTime? _highlightEndDate(ProfissionaisRecord prof) {
    for (final key in const [
      'homepageEndDate',
      'endDate',
      'highlightEndDate',
      'featuredUntil',
      'activeUntil',
    ]) {
      final parsed = _parseDate(prof.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  String _highlightStatusLine(ProfissionaisRecord prof) {
    if (!_hasHighlightRequest(prof)) return '';
    final data = prof.snapshotData;
    final rawStatus = ((data['homepageStatus'] as String?) ??
            (data['highlightStatus'] as String?) ??
            '')
        .toLowerCase()
        .trim();
    final status = rawStatus == 'approved' ? 'active' : rawStatus;
    final start = _highlightStartDate(prof);
    final end = _highlightEndDate(prof);

    final formatDate = (DateTime date) => DateFormat('dd/MM/yy').format(date);

    if (status == 'scheduled') {
      final startText = start != null ? formatDate(start) : 'a confirmar';
      return _t(
        'Divulgação na página principal: Ativa a partir de $startText',
        'Home page promotion: Active from $startText',
      );
    }
    if (status == 'active' || (status.isEmpty && data['homepage'] == true)) {
      if (start != null && end != null) {
        return _t(
          'Divulgação na página principal: Ativa • ${formatDate(start)} até ${formatDate(end)}',
          'Home page promotion: Active • ${formatDate(start)} to ${formatDate(end)}',
        );
      }
      if (end != null) {
        return _t(
          'Divulgação na página principal: Ativa até ${formatDate(end)}',
          'Home page promotion: Active until ${formatDate(end)}',
        );
      }
      return _t('Divulgação na página principal: Ativa',
          'Home page promotion: Active');
    }
    if (status == 'pending' || status == 'requested') {
      return _t(
        'Divulgação na página principal: Em análise',
        'Home page promotion: Under review',
      );
    }
    if (status == 'completed') {
      final endText = end != null ? formatDate(end) : '-';
      return _t(
        'Divulgação na página principal: Encerrada em $endText',
        'Home page promotion: Ended on $endText',
      );
    }
    return _t(
      'Divulgação na página principal: Em análise',
      'Home page promotion: Under review',
    );
  }

  DateTime? _requestSortDate(Map<String, dynamic> data) {
    return _parseDate(data['reviewedAt']) ??
        _parseDate(data['updatedAt']) ??
        _parseDate(data['createdAt']);
  }

  bool _isActionableRejection(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final adminMessage = (data['adminMessage'] ?? '').toString().trim();
    final needsAction = data['requiresResubmission'] != false;
    return status == 'rejected' && adminMessage.isNotEmpty && needsAction;
  }

  QueryDocumentSnapshot<Map<String, dynamic>>? _latestActionableDoc(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return null;
    final sorted = [...docs];
    sorted.sort((a, b) {
      final ad = _requestSortDate(a.data());
      final bd = _requestSortDate(b.data());
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });
    final latest = sorted.first;
    if (_isActionableRejection(latest.data())) {
      return latest;
    }
    return null;
  }

  int _actionableCountByContext(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    return _latestActionableDoc(docs) == null ? 0 : 1;
  }

  Widget _rejectionCardForBusiness(ProfissionaisRecord prof) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('admin_requests')
          .where('businessRef', isEqualTo: prof.reference)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final latest = _latestActionableDoc(snapshot.data!.docs);
        if (latest == null) return const SizedBox.shrink();
        final data = latest.data();
        final adminMessage = (data['adminMessage'] ?? '').toString().trim();
        if (adminMessage.isEmpty) return const SizedBox.shrink();

        return _sectionCard(
          context: context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('Solicitação rejeitada', 'Request rejected'),
                style: FlutterFlowTheme.of(context).titleSmall.override(
                      fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                      color: FlutterFlowTheme.of(context).error,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleSmallIsCustom,
                    ),
              ),
              const SizedBox(height: 6.0),
              Text(
                _t('Sua solicitação não foi aprovada no momento.',
                    'Your request was not approved at this time.'),
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
              const SizedBox(height: 8.0),
              Text(
                'Resposta do administrador:',
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
              const SizedBox(height: 4.0),
              Text(
                adminMessage,
                style: FlutterFlowTheme.of(context).bodyMedium,
              ),
              const SizedBox(height: 10.0),
              Text(
                _t(
                  'Atualize as informações e reenvie seu anúncio para nova análise.',
                  'Update your information and resubmit your listing for a new review.',
                ),
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
              const SizedBox(height: 10.0),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    OutlinedButton(
                      onPressed: () => context.pushNamed(
                        EditarBusinessWidget.routeName,
                        queryParameters: {
                          'businessRef': serializeParam(
                            prof.reference,
                            ParamType.DocumentReference,
                          ),
                        }.withoutNulls,
                      ),
                      child: Text(_t('Editar business', 'Edit business')),
                    ),
                    TextButton(
                      onPressed: () => context.pushNamed(
                        DetalhesSolicitacaoWidget.routeName,
                        queryParameters: {
                          'requestRef': serializeParam(
                            latest.reference,
                            ParamType.DocumentReference,
                          ),
                        }.withoutNulls,
                      ),
                      child: const Text('Ver mensagem completa'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _paymentAttention(ProfissionaisRecord prof) =>
      prof.snapshotData['paymentAttention'] == true;

  bool _hasUpdatesAttention(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    for (final doc in docs) {
      if (_isActionableExpiredUpdate(doc.data())) {
        return true;
      }
    }
    return false;
  }

  bool _hasRequestUpdatesAttention(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return false;
    for (final doc in docs) {
      final data = doc.data();
      final seenByUser = data['seenByUser'] == true;
      final reviewedAt = _parseDate(data['reviewedAt']);
      final adminMessage = (data['adminMessage'] ?? '').toString().trim();
      if (!seenByUser && (reviewedAt != null || adminMessage.isNotEmpty)) {
        return true;
      }
    }
    return false;
  }

  String _updatesAttentionSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final expired = docs
        .where((doc) => _isActionableExpiredUpdate(doc.data()))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return expired.map((doc) => doc.reference.path).join('||');
  }

  bool _isActionableExpiredUpdate(Map<String, dynamic> data) {
    final expiresAt = _parseDate(data['expiresAt']);
    if (expiresAt == null || !expiresAt.isBefore(DateTime.now())) {
      return false;
    }
    final isActive = data['isActive'];
    if (isActive is bool) {
      return isActive;
    }
    return true;
  }

  String _requestUpdatesSignature(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final relevant = docs.where((doc) {
      final data = doc.data();
      final seenByUser = data['seenByUser'] == true;
      final reviewedAt = _parseDate(data['reviewedAt']);
      final adminMessage = (data['adminMessage'] ?? '').toString().trim();
      return !seenByUser && (reviewedAt != null || adminMessage.isNotEmpty);
    }).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return relevant.map((doc) => doc.reference.path).join('||');
  }

  String _paymentIssueMessage(ProfissionaisRecord prof) {
    final raw =
        (prof.snapshotData['paymentIssueMessage'] ?? '').toString().trim();
    if (raw.isNotEmpty) return raw;
    return _t(
      'Seu business foi pausado devido a uma falha de pagamento. Atualize sua forma de pagamento para reativar o anúncio e retomar a cobrança recorrente.',
      'Your business was paused due to a payment failure. Update your payment method to reactivate the listing and resume recurring billing.',
    );
  }

  bool _showReactivateButton(ProfissionaisRecord prof) {
    final status = _statusRaw(prof);
    return status == 'paused' ||
        status == 'cancel_scheduled' ||
        status == 'pause_scheduled';
  }

  Future<void> _openUpdatePaymentPortal(ProfissionaisRecord prof) async {
    try {
      final encodedRef = Uri.encodeComponent(prof.reference.path);
      final response = await makeCloudCall(
        'createCustomerPortalSessionForBusiness',
        {
          'businessRefPath': prof.reference.path,
          'isProd': stripeIsProdMode(),
          'returnUrl':
              'meubr3://meubr3.com${GerenciarAnuncioBusinessWidget.routePath}?businessRef=$encodedRef&fromPortal=1',
        },
      );

      final success = response['success'] == true;
      final url = (response['url'] ?? '').toString().trim();
      final backendMessage =
          (response['error'] ?? response['message'] ?? '').toString().trim();

      if (!success || url.isEmpty) {
        throw Exception(
          backendMessage.isNotEmpty
              ? backendMessage
              : _t(
                  'Não foi possível abrir o portal de pagamento agora.',
                  'Could not open the payment portal right now.',
                ),
        );
      }

      await launchURL(url);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Não foi possível abrir a atualização de pagamento. Tente novamente em instantes. ($e)',
              'Could not open payment update. Please try again shortly. ($e)',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _runAutoSyncIfNeeded(DocumentReference businessRef) async {
    try {
      await makeCloudCall(
        'syncBusinessSubscriptionAfterPortal',
        {
          'businessRefPath': businessRef.path,
          'isProd': stripeIsProdMode(),
        },
      );
    } catch (_) {}
  }

  Future<void> _requestPause(ProfissionaisRecord prof) async {
    context.pushNamed(
      PausarAnuncioWidget.routeName,
      queryParameters: {
        'businessRef':
            serializeParam(prof.reference, ParamType.DocumentReference),
        'isCancel': serializeParam(false, ParamType.bool),
      }.withoutNulls,
    );
  }

  Future<void> _requestCancel(ProfissionaisRecord prof) async {
    context.pushNamed(
      PausarAnuncioWidget.routeName,
      queryParameters: {
        'businessRef':
            serializeParam(prof.reference, ParamType.DocumentReference),
        'isCancel': serializeParam(true, ParamType.bool),
      }.withoutNulls,
    );
  }

  Widget _sectionCard({
    required BuildContext context,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: const Color(0xFFDFB23C),
          width: 0.075,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 5.0,
            color: Color(0x567A7A7A),
            offset: Offset(0.0, 2.0),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _listItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int? badgeCount,
    bool showAttentionDot = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 60.0,
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: const Color(0xFFDFB23C),
              width: 0.075,
            ),
            boxShadow: const [
              BoxShadow(
                blurRadius: 5.0,
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Icon(icon,
                    color: FlutterFlowTheme.of(context).primary, size: 24.0),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        12.0, 0.0, 0.0, 0.0),
                    child: Text(
                      label,
                      style: FlutterFlowTheme.of(context).bodyLarge.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodyLargeFamily,
                            letterSpacing: 0.0,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodyLargeIsCustom,
                          ),
                    ),
                  ),
                ),
                if ((badgeCount ?? 0) > 0)
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 8.0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 3.0,
                    ),
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).error,
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                    child: Text(
                      (badgeCount ?? 0) > 99 ? '99+' : '${badgeCount ?? 0}',
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.0,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                          ),
                    ),
                  )
                else if (showAttentionDot)
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 10.0),
                    width: 10.0,
                    height: 10.0,
                    decoration: BoxDecoration(
                      color: FlutterFlowTheme.of(context).error,
                      shape: BoxShape.circle,
                    ),
                  ),
                Card(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  elevation: 3.0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      Icons.keyboard_arrow_right_rounded,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      size: 24.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fromPortal =
        GoRouterState.of(context).uri.queryParameters['fromPortal'];
    final effectiveBusinessRef =
        widget.businessRef ?? _businessRefFromUri(context);

    if (!_portalNoticeShown &&
        fromPortal == '1' &&
        effectiveBusinessRef != null) {
      _portalNoticeShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        try {
          final response = await makeCloudCall(
            'syncBusinessSubscriptionAfterPortal',
            {
              'businessRefPath': effectiveBusinessRef.path,
              'isProd': stripeIsProdMode(),
            },
          );

          final stillPending = response['paymentAttention'] == true;
          final message = stillPending
              ? _t(
                  'Estamos verificando sua atualização de pagamento. Se a cobrança for regularizada, seu anúncio será reativado automaticamente.',
                  'We are checking your payment update. If billing is regularized, your listing will be reactivated automatically.',
                )
              : _t(
                  'Pagamento atualizado com sucesso. Seu anúncio foi regularizado.',
                  'Payment updated successfully. Your listing is now in good standing.',
                );

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _t(
                  'Estamos verificando sua atualização de pagamento. Se a cobrança for regularizada, seu anúncio será reativado automaticamente.',
                  'We are checking your payment update. If billing is regularized, your listing will be reactivated automatically.',
                ),
              ),
            ),
          );
        }
      });
    }

    if (effectiveBusinessRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 40.0,
                    color: Color(0xFFCC2D4A),
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    _t('Não foi possível abrir este anúncio.',
                        'Could not open this listing.'),
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).titleMedium,
                  ),
                  const SizedBox(height: 14.0),
                  ElevatedButton(
                    onPressed: () =>
                        context.goNamed(PrimeirapagWidget.routeName),
                    child: const Text('Voltar para a Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return StreamBuilder<ProfissionaisRecord>(
      stream: ProfissionaisRecord.getDocument(effectiveBusinessRef),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final prof = snapshot.data!;

        final shouldTryAutoSync =
            _statusRawStored(prof) == 'paused_payment_issue' ||
                _paymentAttention(prof);
        if (!_autoSyncTriggered && shouldTryAutoSync) {
          _autoSyncTriggered = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _runAutoSyncIfNeeded(effectiveBusinessRef);
          });
        }

        return Scaffold(
          key: scaffoldKey,
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          appBar: AppBar(
            backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: FlutterFlowTheme.of(context).primary),
              onPressed: () => context.safePop(),
            ),
            title: Text(_t('Detalhes', 'Details'),
                style: FlutterFlowTheme.of(context).titleLarge),
            centerTitle: true,
          ),
          body: SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                8,
                12,
                8,
                140 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(
                      color: const Color(0xFFDFB23C),
                      width: 0.075,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 5.0,
                        color: Color(0x567A7A7A),
                        offset: Offset(0.0, 2.0),
                      )
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          width: 120.0,
                          height: 120.0,
                          decoration: BoxDecoration(
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).alternate,
                              width: 1.0,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: AppNetworkImage(
                            imageUrl: valueOrDefault<String>(
                              prof.imagem,
                              'https://picsum.photos/600',
                            ),
                            width: 120.0,
                            height: 120.0,
                            fit: BoxFit.cover,
                            errorIconColor:
                                FlutterFlowTheme.of(context).secondaryText,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prof.nome,
                                style: FlutterFlowTheme.of(context)
                                    .headlineSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .headlineSmallFamily,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .headlineSmallIsCustom,
                                    ),
                              ),
                              if (prof.categoria.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  prof.categoria,
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusColor(context, prof)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _statusColor(context, prof),
                                  ),
                                ),
                                child: Text(
                                  _statusLabel(prof),
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodySmallFamily,
                                        color: _statusColor(context, prof),
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodySmallIsCustom,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding:
                      const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 8.0),
                  child: Text(
                    _t('Status e cobrança', 'Status and billing'),
                    style: FlutterFlowTheme.of(context).labelLarge.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).labelLargeFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).labelLargeIsCustom,
                        ),
                  ),
                ),
                Stack(
                  children: [
                    _sectionCard(
                      context: context,
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('admin_requests')
                            .where('businessRef', isEqualTo: prof.reference)
                            .snapshots(),
                        builder: (context, rejectedSnapshot) {
                          final rejectedActionCount = rejectedSnapshot.hasData
                              ? _actionableCountByContext(
                                  rejectedSnapshot.data!.docs)
                              : 0;
                          final hasRejectedStatus =
                              _statusRaw(prof) == 'rejected';
                          final forceRejected = rejectedActionCount > 0;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status atual: ${forceRejected ? _t('Rejeitado', 'Rejected') : _statusLabel(prof)}',
                              ),
                              if (forceRejected) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _t(
                                    "Clique em 'Acompanhar solicitações' para ver a mensagem do administrador e corrigir seu anúncio.",
                                    "Tap 'Track requests' to view the admin message and fix your listing.",
                                  ),
                                  style: FlutterFlowTheme.of(context).bodySmall,
                                ),
                              ] else if (hasRejectedStatus) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _t(
                                    'Seu anúncio foi rejeitado. Aguardando retorno detalhado do administrador para você corrigir e reenviar.',
                                    'Your listing was rejected. Waiting for detailed admin feedback so you can fix and resubmit.',
                                  ),
                                  style: FlutterFlowTheme.of(context).bodySmall,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text('Plano atual: ${_planLabel(prof)}'),
                              const SizedBox(height: 6),
                              Text(_billingStatusLine(prof)),
                              if (_highlightStatusLine(prof).isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(_highlightStatusLine(prof)),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                _t(
                                  'Última atualização: ${_lastUpdatedAt(prof) != null ? DateFormat('dd MMM yy, HH:mm', 'en_US').format(_lastUpdatedAt(prof)!) : '-'}',
                                  'Last update: ${_lastUpdatedAt(prof) != null ? DateFormat('dd MMM yy, HH:mm', 'en_US').format(_lastUpdatedAt(prof)!) : '-'}',
                                ),
                              ),
                              if (_paymentAttention(prof)) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12.0),
                                  decoration: BoxDecoration(
                                    color: FlutterFlowTheme.of(context)
                                        .error
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(
                                      color: FlutterFlowTheme.of(context).error,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pagamento Pendente',
                                        style: FlutterFlowTheme.of(context)
                                            .titleSmall
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .titleSmallFamily,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .error,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.0,
                                              useGoogleFonts:
                                                  !FlutterFlowTheme.of(context)
                                                      .titleSmallIsCustom,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _paymentIssueMessage(prof),
                                        style: FlutterFlowTheme.of(context)
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        width: 210.0,
                                        height: 42.0,
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              _openUpdatePaymentPortal(prof),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFCB2B4A),
                                            foregroundColor: Colors.white,
                                            elevation: 4.0,
                                            shadowColor:
                                                const Color(0x55CB2B4A),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                            ),
                                          ),
                                          child: Text(
                                            _t('Atualizar pagamento',
                                                'Update payment'),
                                            style: FlutterFlowTheme.of(context)
                                                .labelMedium
                                                .override(
                                                  fontFamily:
                                                      FlutterFlowTheme.of(
                                                              context)
                                                          .labelMediumFamily,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.0,
                                                  useGoogleFonts:
                                                      !FlutterFlowTheme.of(
                                                              context)
                                                          .labelMediumIsCustom,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                    FutureBuilder<bool>(
                      future: _paymentAttention(prof)
                          ? Future.value(true)
                          : Future.value(false),
                      builder: (context, seenSnapshot) {
                        final showDot = _paymentAttention(prof);
                        if (!showDot) return const SizedBox.shrink();
                        return Positioned(
                          top: 10.0,
                          right: 10.0,
                          child: Container(
                            width: 10.0,
                            height: 10.0,
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context).error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _rejectionCardForBusiness(prof),
                const SizedBox(height: 16),
                Padding(
                  padding:
                      const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 8.0),
                  child: Text(
                    _t('Gerenciar anúncio', 'Manage listing'),
                    style: FlutterFlowTheme.of(context).labelLarge.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).labelLargeFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).labelLargeIsCustom,
                        ),
                  ),
                ),
                _listItem(
                  context: context,
                  icon: Icons.visibility_outlined,
                  label: _t('Visualizar anúncio', 'View listing'),
                  onTap: () => context.pushNamed(
                    SobreWidget.routeName,
                    queryParameters: {
                      'profRef': serializeParam(
                          prof.reference, ParamType.DocumentReference),
                      'publicView': serializeParam(true, ParamType.bool),
                    }.withoutNulls,
                  ),
                ),
                _listItem(
                  context: context,
                  icon: Icons.edit_outlined,
                  label: _t('Editar informações', 'Edit information'),
                  onTap: () => context.pushNamed(
                    EditarBusinessWidget.routeName,
                    queryParameters: {
                      'businessRef': serializeParam(
                          prof.reference, ParamType.DocumentReference),
                    }.withoutNulls,
                  ),
                ),
                _listItem(
                  context: context,
                  icon: Icons.campaign_outlined,
                  label: _t('Publicar novidade', 'Publish news'),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CriarAtualizacaoWidget(
                          businessRef: prof.reference,
                          targetName: prof.nome,
                          initialRegion: prof.region,
                        ),
                      ),
                    );
                  },
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('updates')
                      .where('businessRef', isEqualTo: prof.reference)
                      .snapshots(),
                  builder: (context, updatesSnapshot) {
                    final hasAttention = updatesSnapshot.hasData
                        ? _hasUpdatesAttention(updatesSnapshot.data!.docs)
                        : false;
                    final signature = updatesSnapshot.hasData
                        ? _updatesAttentionSignature(updatesSnapshot.data!.docs)
                        : '';
                    return FutureBuilder<bool>(
                      future: hasAttention
                          ? ListingAttentionSeenStore.isSeen(
                              userId: currentUserUid,
                              targetPath: prof.reference.path,
                              kind: 'updates',
                              signature: signature,
                            )
                          : Future.value(false),
                      builder: (context, seenSnapshot) {
                        final showAttention =
                            hasAttention && !(seenSnapshot.data ?? false);
                        return _listItem(
                          context: context,
                          icon: Icons.view_list_outlined,
                          label: _t('Gerenciar novidades', 'Manage updates'),
                          showAttentionDot: showAttention,
                          onTap: () async {
                            if (hasAttention && signature.isNotEmpty) {
                              await ListingAttentionSeenStore.markSeen(
                                userId: currentUserUid,
                                targetPath: prof.reference.path,
                                kind: 'updates',
                                signature: signature,
                              );
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GerenciarAtualizacoesWidget(
                                  businessRef: prof.reference,
                                  targetName: prof.nome,
                                  initialRegion: prof.region,
                                ),
                              ),
                            );
                            if (mounted) safeSetState(() {});
                          },
                        );
                      },
                    );
                  },
                ),
                _listItem(
                  context: context,
                  icon: Icons.rocket_launch_outlined,
                  label: _t('Divulgação adicional', 'Additional promotion'),
                  onTap: () => _openAdditionalPromotion(prof),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding:
                      const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 8.0),
                  child: Text(
                    _t('Assinatura', 'Subscription'),
                    style: FlutterFlowTheme.of(context).labelLarge.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).labelLargeFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).labelLargeIsCustom,
                        ),
                  ),
                ),
                _listItem(
                  context: context,
                  icon: Icons.pause_circle_outline_rounded,
                  label: _showReactivateButton(prof)
                      ? _t('Solicitar reativação', 'Request reactivation')
                      : _t('Solicitar suspensão', 'Request pause'),
                  onTap: () async {
                    if (_showReactivateButton(prof)) {
                      context.pushNamed(
                        ReativarAnuncioWidget.routeName,
                        queryParameters: {
                          'businessRef': serializeParam(
                              prof.reference, ParamType.DocumentReference),
                        }.withoutNulls,
                      );
                      return;
                    }
                    await _requestPause(prof);
                  },
                ),
                _listItem(
                  context: context,
                  icon: Icons.cancel_outlined,
                  label: _t('Solicitar cancelamento', 'Request cancellation'),
                  onTap: () => _requestCancel(prof),
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('admin_requests')
                      .where('businessRef', isEqualTo: prof.reference)
                      .snapshots(),
                  builder: (context, rejectedSnapshot) {
                    final hasAttention = rejectedSnapshot.hasData
                        ? _hasRequestUpdatesAttention(
                            rejectedSnapshot.data!.docs,
                          )
                        : false;
                    final signature = rejectedSnapshot.hasData
                        ? _requestUpdatesSignature(rejectedSnapshot.data!.docs)
                        : '';
                    return FutureBuilder<bool>(
                      future: hasAttention
                          ? ListingAttentionSeenStore.isSeen(
                              userId: currentUserUid,
                              targetPath: prof.reference.path,
                              kind: 'requests',
                              signature: signature,
                            )
                          : Future.value(false),
                      builder: (context, seenSnapshot) {
                        final showAttention =
                            hasAttention && !(seenSnapshot.data ?? false);
                        return _listItem(
                          context: context,
                          icon: Icons.history_rounded,
                          label:
                              _t('Acompanhar solicitações', 'Track requests'),
                          showAttentionDot: showAttention,
                          onTap: () async {
                            if (hasAttention && signature.isNotEmpty) {
                              await ListingAttentionSeenStore.markSeen(
                                userId: currentUserUid,
                                targetPath: prof.reference.path,
                                kind: 'requests',
                                signature: signature,
                              );
                            }
                            context.pushNamed(
                              MinhasSolicitacoesWidget.routeName,
                              queryParameters: {
                                'businessRef': serializeParam(
                                  prof.reference,
                                  ParamType.DocumentReference,
                                ),
                              }.withoutNulls,
                            );
                            if (mounted) safeSetState(() {});
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
