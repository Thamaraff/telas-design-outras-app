import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/pagamento/business/criar_atualizacao/criar_atualizacao_widget.dart';
import '/pagamento/business/gerenciar_atualizacoes/gerenciar_atualizacoes_widget.dart';
import '/utils/listing_attention_seen_store.dart';
import '/widgets/app_network_image.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class GerenciarAnuncioEventoWidget extends StatefulWidget {
  const GerenciarAnuncioEventoWidget({
    super.key,
    required this.eventRef,
  });

  final DocumentReference? eventRef;

  static String routeName = 'GerenciarAnuncioEvento';
  static String routePath = '/gerenciar-anuncio-evento';

  @override
  State<GerenciarAnuncioEventoWidget> createState() =>
      _GerenciarAnuncioEventoWidgetState();
}

class _GerenciarAnuncioEventoWidgetState
    extends State<GerenciarAnuncioEventoWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _statusAttentionMarkedSeen = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _statusRaw(EventosRecord event) =>
      ((event.snapshotData['status'] as String?) ?? '').toLowerCase().trim();

  String _statusLabel(EventosRecord event) {
    final status = _statusRaw(event);
    if (status == 'active') return _t('Ativo', 'Active');
    if (status == 'approved') return _t('Aprovado', 'Approved');
    if (status == 'pending') return _t('Em análise', 'Under review');
    if (status == 'rejected') return _t('Rejeitado', 'Rejected');
    if (status == 'cancel_scheduled' || status == 'pause_scheduled') {
      return _t('Encerrando', 'Ending');
    }
    if (status == 'paused') return _t('Pausado', 'Paused');
    if (status == 'expired') return _t('Expirado', 'Expired');
    if (status == 'archived') return _t('Arquivado', 'Archived');
    if (status == 'deleted') return _t('Excluído', 'Deleted');
    if (status == 'cancel_pending')
      return _t('Cancelamento pendente', 'Cancellation pending');
    return event.publico
        ? _t('Ativo', 'Active')
        : _t('Em análise', 'Under review');
  }

  Color _statusColor(BuildContext context, EventosRecord event) {
    final label = _statusLabel(event);
    if (label == _t('Ativo', 'Active')) return const Color(0xFF1B8E3E);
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

  DateTime? _periodEnd(EventosRecord event) {
    for (final key in const [
      'endDateTime',
      'activeUntil',
      'currentPeriodEnd',
      'periodEnd',
      'featuredUntil',
      'expiresAt',
      'expirationDate',
      'expiryDate',
      'Data',
    ]) {
      final parsed = _parseDate(event.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  DateTime? _lastUpdatedAt(EventosRecord event) {
    for (final key in const [
      'updatedAt',
      'modifiedAt',
      'editSubmittedAt',
      'pausedAt',
      'createdAt',
    ]) {
      final parsed = _parseDate(event.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  String _eventHeaderDate(EventosRecord event) {
    final raw = event.data.trim();
    if (raw.isEmpty) return '';
    final parsed = _parseDate(raw);
    if (parsed != null) {
      return DateFormat('dd-MM-yyyy').format(parsed);
    }

    final normalized = raw.split(RegExp(r'[T\s]')).first.trim();
    final yyyyMmDd = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
    final match = yyyyMmDd.firstMatch(normalized);
    if (match != null) {
      final yyyy = match.group(1)!;
      final mm = match.group(2)!;
      final dd = match.group(3)!;
      return '$dd-$mm-$yyyy';
    }
    return normalized;
  }

  String _activeUntilText(EventosRecord event) {
    final end = _periodEnd(event);
    if (end == null) return '';
    final formatted = DateFormat('dd MMM yy, HH:mm', 'en_US').format(end);
    final status = _statusRaw(event);
    if (status == 'active')
      return _t('Ativo até $formatted', 'Active until $formatted');
    if (status == 'expired') {
      return _t('Evento encerrado em $formatted', 'Event ended on $formatted');
    }
    if (status == 'archived') {
      return _t(
        'Evento arquivado em $formatted',
        'Event archived on $formatted',
      );
    }
    if (_statusRaw(event) == 'cancel_scheduled' ||
        _statusRaw(event) == 'pause_scheduled') {
      return _t('Ativo até $formatted', 'Active until $formatted');
    }
    return '';
  }

  String _formatTimeForPrefill(DateTime? value) {
    if (value == null) return '';
    final hour12 = ((value.hour + 11) % 12) + 1;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  bool _hasHighlightRequest(EventosRecord event) {
    final data = event.snapshotData;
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

  DateTime? _highlightStartDate(EventosRecord event) {
    for (final key in const [
      'homepageStartDate',
      'startDate',
      'highlightStartDate',
      'featuredFrom',
    ]) {
      final parsed = _parseDate(event.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  DateTime? _highlightEndDate(EventosRecord event) {
    for (final key in const [
      'homepageEndDate',
      'endDate',
      'highlightEndDate',
      'featuredUntil',
      'activeUntil',
    ]) {
      final parsed = _parseDate(event.snapshotData[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  String _highlightStatusLine(EventosRecord event) {
    if (!_hasHighlightRequest(event)) return '';
    final data = event.snapshotData;
    final rawStatus = ((data['homepageStatus'] as String?) ??
            (data['highlightStatus'] as String?) ??
            '')
        .toLowerCase()
        .trim();
    final status = rawStatus == 'approved' ? 'active' : rawStatus;
    final start = _highlightStartDate(event);
    final end = _highlightEndDate(event);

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
    final seenByUser = data['seenByUser'] == true;
    return status == 'rejected' &&
        adminMessage.isNotEmpty &&
        needsAction &&
        !seenByUser;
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

  Widget _rejectionCardForEvent(EventosRecord event) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('admin_requests')
          .where('eventRef', isEqualTo: event.reference)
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
                        EditarEventWidget.routeName,
                        queryParameters: {
                          'eventRef': serializeParam(
                            event.reference,
                            ParamType.DocumentReference,
                          ),
                        }.withoutNulls,
                      ),
                      child: Text(_t('Editar evento', 'Edit event')),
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

  bool _showReactivateButton(EventosRecord event) {
    final status = _statusRaw(event);
    return status == 'paused' ||
        status == 'cancel_scheduled' ||
        status == 'pause_scheduled';
  }

  bool _canRepublish(EventosRecord event) {
    final status = _statusRaw(event);
    return status == 'archived';
  }

  bool _isExpiredEvent(EventosRecord event) {
    return _statusRaw(event) == 'expired';
  }

  bool _hasListingStatusAttention(EventosRecord event) {
    final status = _statusRaw(event);
    return status == 'expired' || status == 'rejected';
  }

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

  String _statusAttentionSignature(EventosRecord event) {
    return _statusRaw(event);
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

  Future<void> _goToRepublishFlow(EventosRecord event) async {
    final endDate = _parseDate(event.snapshotData['endDateTime']);
    final endDataRaw =
        ((event.snapshotData['endData'] as String?) ?? '').trim();
    final isMultiDayEvent = event.snapshotData['isMultiDayEvent'] == true;
    final eventPricingMode =
        ((event.snapshotData['eventPricingMode'] as String?) ?? '')
            .toLowerCase()
            .trim();
    final isPaid = event.snapshotData['isPaid'] == true;
    final isFree = eventPricingMode == 'free' ? true : !isPaid;

    context.pushNamed(
      CadastrarEventoWidget.routeName,
      queryParameters: {
        'republish': 'true',
        'isFree': isFree.toString(),
        'nome': event.nome,
        'descricao': event.descricao,
        'data': event.data,
        'endData': endDataRaw,
        'horario': event.horario,
        'endHorario': _formatTimeForPrefill(endDate),
        'imagem': event.imagem,
        'site': event.site,
        'preco': event.preco.toString(),
        'local': event.local,
        'palavraschave': event.palavraschave,
        'online': event.online.toString(),
        'isMultiDayEvent': isMultiDayEvent.toString(),
      }.withoutNulls,
    );
  }

  Future<void> _confirmAndDeleteEventPermanently(EventosRecord event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Excluir evento', 'Delete event')),
        content: Text(
          _t(
            'Tem certeza de que deseja excluir este evento? Essa ação não poderá ser desfeita.',
            'Are you sure you want to delete this event? This action cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_t('Cancelar', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_t('Excluir evento', 'Delete event')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await event.reference.update({
        'status': 'deleted',
        'publico': false,
        'homepage': false,
        'frontpage': false,
        'isFeatured': false,
        'featuredRequested': false,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Evento excluído com sucesso.', 'Event deleted successfully.'),
          ),
        ),
      );
      context.safePop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Não foi possível excluir o evento agora. Tente novamente. ($e)',
              'Could not delete the event right now. Please try again. ($e)',
            ),
          ),
        ),
      );
    }
  }

  Widget _expiredEventActionsCard(EventosRecord event) {
    return Stack(
      children: [
        _sectionCard(
          context: context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('Evento encerrado', 'Event ended'),
                style: FlutterFlowTheme.of(context).titleSmall.override(
                      fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).titleSmallIsCustom,
                    ),
              ),
              const SizedBox(height: 6.0),
              Text(
                _t(
                  'Este evento já terminou e não está mais visível ao público.',
                  'This event has already ended and is no longer public.',
                ),
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
              const SizedBox(height: 12.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  SizedBox(
                    width: 160.0,
                    child: FFButtonWidget(
                      onPressed: () => _goToRepublishFlow(event),
                      text: _t('Republicar evento', 'Republish event'),
                      options: FFButtonOptions(
                        height: 40.0,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            14.0, 0.0, 14.0, 0.0),
                        color: const Color(0xFFDFB23C),
                        textStyle: FlutterFlowTheme.of(context)
                            .bodySmall
                            .override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodySmallFamily,
                              color: const Color(0xFFFFFFFF),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodySmallIsCustom,
                            ),
                        elevation: 2.0,
                        borderSide: const BorderSide(
                          color: Color(0xFFDFB23C),
                          width: 0.075,
                        ),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 160.0,
                    child: FFButtonWidget(
                      onPressed: () => _confirmAndDeleteEventPermanently(event),
                      text: _t('Excluir evento', 'Delete event'),
                      options: FFButtonOptions(
                        height: 40.0,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            14.0, 0.0, 14.0, 0.0),
                        color: const Color(0xFFBDBDBD),
                        textStyle: FlutterFlowTheme.of(context)
                            .bodySmall
                            .override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodySmallFamily,
                              color: const Color(0xFFFFFFFF),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodySmallIsCustom,
                            ),
                        elevation: 2.0,
                        borderSide: const BorderSide(
                          color: Color(0xFFDFB23C),
                          width: 0.075,
                        ),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
    if (widget.eventRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<EventosRecord>(
      stream: EventosRecord.getDocument(widget.eventRef!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final event = snapshot.data!;

        if (!_statusAttentionMarkedSeen && _hasListingStatusAttention(event)) {
          _statusAttentionMarkedSeen = true;
          final signature = _statusAttentionSignature(event);
          unawaited(
            ListingAttentionSeenStore.markSeen(
              userId: currentUserUid,
              targetPath: event.reference.path,
              kind: 'status',
              signature: signature,
            ),
          );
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
                              event.imagem,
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
                                event.nome,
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
                              if (event.data.trim().isNotEmpty ||
                                  event.horario.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  [
                                    if (event.data.trim().isNotEmpty)
                                      _eventHeaderDate(event),
                                    if (event.horario.trim().isNotEmpty)
                                      event.horario.trim(),
                                  ].join(' • '),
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
                                  color: _statusColor(context, event)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: _statusColor(context, event),
                                  ),
                                ),
                                child: Text(
                                  _statusLabel(event),
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodySmallFamily,
                                        color: _statusColor(context, event),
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
                    _t('Status do anúncio', 'Listing status'),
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
                            .where('eventRef', isEqualTo: event.reference)
                            .snapshots(),
                        builder: (context, rejectedSnapshot) {
                          final rejectedActionCount = rejectedSnapshot.hasData
                              ? _actionableCountByContext(
                                  rejectedSnapshot.data!.docs)
                              : 0;
                          final hasRejectedStatus =
                              _statusRaw(event) == 'rejected';
                          final forceRejected = rejectedActionCount > 0;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status atual: ${forceRejected ? _t('Rejeitado', 'Rejected') : _statusLabel(event)}',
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
                              if (_activeUntilText(event).isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(_activeUntilText(event)),
                              ],
                              if (_highlightStatusLine(event).isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(_highlightStatusLine(event)),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                _t(
                                  'Última atualização: ${_lastUpdatedAt(event) != null ? DateFormat('dd MMM yy, HH:mm', 'en_US').format(_lastUpdatedAt(event)!) : '-'}',
                                  'Last update: ${_lastUpdatedAt(event) != null ? DateFormat('dd MMM yy, HH:mm', 'en_US').format(_lastUpdatedAt(event)!) : '-'}',
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _rejectionCardForEvent(event),
                if (_isExpiredEvent(event)) ...[
                  const SizedBox(height: 12),
                  _expiredEventActionsCard(event),
                ],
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
                    EventosDetalhesWidget.routeName,
                    queryParameters: {
                      'eventDetailsRef': serializeParam(
                        event.reference,
                        ParamType.DocumentReference,
                      ),
                    }.withoutNulls,
                  ),
                ),
                _listItem(
                  context: context,
                  icon: Icons.edit_outlined,
                  label: _canRepublish(event)
                      ? _t('Republicar evento', 'Republish event')
                      : _t('Editar informações', 'Edit information'),
                  onTap: () {
                    if (_canRepublish(event)) {
                      _goToRepublishFlow(event);
                      return;
                    }

                    context.pushNamed(
                      EditarEventWidget.routeName,
                      queryParameters: {
                        'eventDetailsRef': serializeParam(
                          event.reference,
                          ParamType.DocumentReference,
                        ),
                      }.withoutNulls,
                    );
                  },
                ),
                if (_canRepublish(event))
                  _listItem(
                    context: context,
                    icon: Icons.delete_outline_rounded,
                    label: _t('Excluir evento', 'Delete event'),
                    onTap: () => _confirmAndDeleteEventPermanently(event),
                  ),
                _listItem(
                  context: context,
                  icon: Icons.campaign_outlined,
                  label: _t('Publicar atualização', 'Publish update'),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CriarAtualizacaoWidget(
                          eventRef: event.reference,
                          targetName: event.nome,
                          initialRegion: event.region,
                        ),
                      ),
                    );
                  },
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('updates')
                      .where('eventRef', isEqualTo: event.reference)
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
                              targetPath: event.reference.path,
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
                          label: _t('Gerenciar atualizações', 'Manage updates'),
                          showAttentionDot: showAttention,
                          onTap: () async {
                            if (hasAttention && signature.isNotEmpty) {
                              await ListingAttentionSeenStore.markSeen(
                                userId: currentUserUid,
                                targetPath: event.reference.path,
                                kind: 'updates',
                                signature: signature,
                              );
                            }
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GerenciarAtualizacoesWidget(
                                  eventRef: event.reference,
                                  targetName: event.nome,
                                  initialRegion: event.region,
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
                  onTap: () => context.pushNamed(
                    ImpulsionarAnuncioEventoWidget.routeName,
                    queryParameters: {
                      'eventRef': serializeParam(
                        event.reference,
                        ParamType.DocumentReference,
                      ),
                    }.withoutNulls,
                  ),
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
                  label: _showReactivateButton(event)
                      ? _t('Solicitar reativação', 'Request reactivation')
                      : _t('Solicitar suspensão', 'Request pause'),
                  onTap: () {
                    if (_showReactivateButton(event)) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReativarAnuncioWidget(
                            eventRef: event.reference,
                          ),
                        ),
                      );
                      return;
                    }
                    context.pushNamed(
                      PausarAnuncioWidget.routeName,
                      queryParameters: {
                        'eventRef': serializeParam(
                          event.reference,
                          ParamType.DocumentReference,
                        ),
                        'isCancel': serializeParam(false, ParamType.bool),
                      }.withoutNulls,
                    );
                  },
                ),
                _listItem(
                  context: context,
                  icon: Icons.cancel_outlined,
                  label: _t('Solicitar cancelamento', 'Request cancellation'),
                  onTap: () {
                    context.pushNamed(
                      PausarAnuncioWidget.routeName,
                      queryParameters: {
                        'eventRef': serializeParam(
                          event.reference,
                          ParamType.DocumentReference,
                        ),
                        'isCancel': serializeParam(true, ParamType.bool),
                      }.withoutNulls,
                    );
                  },
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('admin_requests')
                      .where('eventRef', isEqualTo: event.reference)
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
                              targetPath: event.reference.path,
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
                                targetPath: event.reference.path,
                                kind: 'requests',
                                signature: signature,
                              );
                            }
                            context.pushNamed(
                              MinhasSolicitacoesWidget.routeName,
                              queryParameters: {
                                'eventRef': serializeParam(
                                  event.reference,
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
