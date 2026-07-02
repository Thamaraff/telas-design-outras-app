import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MinhasSolicitacoesWidget extends StatefulWidget {
  const MinhasSolicitacoesWidget({
    super.key,
    this.businessRef,
    this.eventRef,
  });

  final DocumentReference? businessRef;
  final DocumentReference? eventRef;

  static String routeName = 'minhasSolicitacoes';
  static String routePath = '/minhasSolicitacoes';

  @override
  State<MinhasSolicitacoesWidget> createState() =>
      _MinhasSolicitacoesWidgetState();
}

class _MinhasSolicitacoesWidgetState extends State<MinhasSolicitacoesWidget> {
  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const Offset _cardShadowOffset = Offset(0.0, 2.0);

  static const _activeStatuses = {
    'pending',
    'awaiting_approval',
    'scheduled',
    'active',
    'rejected',
    'cancel_scheduled',
    'cancel_pending',
    'pause_pending',
    'edit_pending',
    'pause_scheduled',
  };
  static const _historyStatuses = {
    'approved',
    'approved_pending_activation',
    'completed',
    'cancelled',
    'expired',
  };

  bool _isMarkingSeen = false;
  Set<String> _lastSeenMarkedPaths = const <String>{};

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  BoxDecoration _globalCardDecoration(
    BuildContext context, {
    double radius = 12.0,
    Color? color,
  }) {
    return BoxDecoration(
      color: color ?? FlutterFlowTheme.of(context).secondaryBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: _cardBorderColor,
        width: _cardBorderWidth,
      ),
      boxShadow: const [
        BoxShadow(
          color: _cardShadowColor,
          offset: _cardShadowOffset,
          blurRadius: 2.0,
        ),
      ],
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'business_create':
        return _t('Criação de business', 'Business creation');
      case 'event_create':
        return _t('Criação de evento', 'Event creation');
      case 'business_edit':
        return _t('Edição de business', 'Business edit');
      case 'event_edit':
        return _t('Edição de evento', 'Event edit');
      case 'pause_request':
        return _t('Solicitação de suspensão', 'Pause request');
      case 'cancel_request':
        return _t('Solicitação de cancelamento', 'Cancellation request');
      case 'highlight_request':
        return _t(
          'Solicitação de divulgação na página principal',
          'Home page promotion request',
        );
      case 'highlight_banner':
        return _t(
          'Solicitação de banner promocional',
          'Home page banner promotion request',
        );
      case 'highlight_normal':
        return _t(
          'Solicitação de divulgação na página principal',
          'Home page promotion request',
        );
      default:
        return type;
    }
  }

  String _subtitleByType(String type) {
    switch (type) {
      case 'business_create':
        return _t(
          'Solicitação de criação enviada para análise.',
          'Creation request sent for review.',
        );
      case 'business_edit':
        return _t(
            'Alterações enviadas para revisão.', 'Changes sent for review.');
      case 'event_edit':
        return _t(
            'Alterações enviadas para revisão.', 'Changes sent for review.');
      case 'pause_request':
        return _t('Pedido de suspensão do anúncio.', 'Ad pause request.');
      case 'cancel_request':
        return _t(
            'Pedido de cancelamento do anúncio.', 'Ad cancellation request.');
      case 'highlight_request':
        return _t(
          'Pedido de divulgação adicional na página principal.',
          'Additional home page promotion request.',
        );
      case 'highlight_banner':
      case 'highlight_normal':
        return _t(
          'Pedido de divulgação adicional na página principal.',
          'Additional home page promotion request.',
        );
      default:
        return _t('Solicitação administrativa.', 'Administrative request.');
    }
  }

  bool _isHighlightType(String type) =>
      type == 'highlight_banner' ||
      type == 'highlight_normal' ||
      type == 'highlight_request';

  String _normalizedStatus({
    required String type,
    required String status,
  }) {
    if (_isHighlightType(type) && status == 'approved') {
      return 'active';
    }
    return status;
  }

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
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

  String _formatFriendlyDateTime(DateTime? date) {
    if (date == null)
      return _t('data/hora a confirmar', 'date/time to be confirmed');
    return DateFormat('dd MMM yy, HH:mm', 'en_US').format(date);
  }

  DateTime? _highlightStartDateTime(Map<String, dynamic> data) {
    return _toDate(data['startDateTime']) ?? _toDate(data['startDate']);
  }

  DateTime? _highlightEndDateTime(Map<String, dynamic> data) {
    return _toDate(data['endDateTime']) ?? _toDate(data['endDate']);
  }

  String? _highlightPeriodText({
    required String type,
    required String status,
    required Map<String, dynamic> data,
  }) {
    if (!_isHighlightType(type)) return null;

    final startDate = _highlightStartDateTime(data);
    final endDate = _highlightEndDateTime(data);
    final label = type == 'highlight_banner'
        ? _t('banner promocional', 'promotional banner')
        : _t('divulgação na página principal', 'home page promotion');

    switch (status) {
      case 'awaiting_approval':
        return _t(
          'Sua solicitação foi enviada e está aguardando aprovação. O cartão foi salvo, mas nenhuma cobrança foi feita ainda.',
          'Your request was submitted and is awaiting approval. Your card was saved, but no charge has been made yet.',
        );
      case 'pending':
        return _t(
          'Seu pedido foi recebido e está em análise. A data de início será confirmada em breve.',
          'Your request was received and is under review. The start date will be confirmed soon.',
        );
      case 'scheduled':
        return _t(
          'Seu $label foi agendado para ${_formatFriendlyDateTime(startDate)} até ${_formatFriendlyDateTime(endDate)}.',
          'Your $label is scheduled from ${_formatFriendlyDateTime(startDate)} to ${_formatFriendlyDateTime(endDate)}.',
        );
      case 'active':
        return _t(
          'Seu $label está ativo até ${_formatFriendlyDateTime(endDate)}.',
          'Your $label is active until ${_formatFriendlyDateTime(endDate)}.',
        );
      case 'completed':
        return _t(
          'Seu período de $label foi encerrado em ${_formatFriendlyDateTime(endDate)}.',
          'Your $label period ended on ${_formatFriendlyDateTime(endDate)}.',
        );
      case 'rejected':
        return _t(
          'Sua solicitação de $label não foi aprovada.',
          'Your $label request was not approved.',
        );
      default:
        return _subtitleByType(type);
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'resubmitted_pending':
        return _t('Reenviado para análise', 'Resubmitted for review');
      case 'scheduled':
        return _t('Agendado', 'Scheduled');
      case 'active':
        return _t('Ativo', 'Active');
      case 'cancel_scheduled':
        return _t('Encerramento agendado', 'End scheduled');
      case 'cancel_pending':
        return _t('Cancelamento pendente', 'Cancellation pending');
      case 'pause_pending':
        return _t('Pausa pendente', 'Pause pending');
      case 'edit_pending':
        return _t('Edição pendente', 'Edit pending');
      case 'awaiting_approval':
        return _t('Aguardando aprovação', 'Awaiting approval');
      case 'approved_pending_activation':
        return _t('Aprovado em ativação', 'Approved, activating');
      case 'approved':
        return _t('Aprovado', 'Approved');
      case 'rejected':
        return _t('Não aprovado', 'Not approved');
      case 'completed':
        return _t('Concluído', 'Completed');
      case 'cancelled':
        return _t('Cancelado', 'Cancelled');
      case 'expired':
        return _t('Expirado', 'Expired');
      case 'pending':
      default:
        return _t('Em análise', 'Under review');
    }
  }

  String _adminMessage(Map<String, dynamic> data) {
    return (data['adminMessage'] ?? '').toString().trim();
  }

  bool _isActionableRejection(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().toLowerCase().trim();
    final adminMessage = _adminMessage(data);
    final needsAction = data['requiresResubmission'] != false;
    final seenByUser = data['seenByUser'] == true;
    return status == 'rejected' &&
        adminMessage.isNotEmpty &&
        needsAction &&
        !seenByUser;
  }

  Future<void> _markRequestsAsSeen(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final actionableDocs =
        docs.where((doc) => _isActionableRejection(doc.data())).toList();
    final paths = actionableDocs.map((doc) => doc.reference.path).toSet();

    if (paths.isEmpty ||
        _isMarkingSeen ||
        setEquals(paths, _lastSeenMarkedPaths)) {
      return;
    }

    _isMarkingSeen = true;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in actionableDocs) {
        batch.update(doc.reference, {
          'seenByUser': true,
          'userSeenAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      _lastSeenMarkedPaths = paths;
    } catch (_) {
      // Não bloqueia a tela se falhar ao limpar o indicador visual.
    } finally {
      _isMarkingSeen = false;
    }
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'resubmitted_pending':
        return const Color(0xFFCC8A00);
      case 'active':
      case 'approved_pending_activation':
      case 'approved':
      case 'completed':
        return const Color(0xFF1B8E3E);
      case 'cancel_pending':
      case 'pause_pending':
      case 'edit_pending':
      case 'cancel_scheduled':
      case 'scheduled':
      case 'awaiting_approval':
        return const Color(0xFFCC8A00);
      case 'cancelled':
      case 'expired':
        return FlutterFlowTheme.of(context).secondaryText;
      case 'rejected':
        return FlutterFlowTheme.of(context).error;
      case 'pending':
        return const Color(0xFFCC8A00);
      default:
        return FlutterFlowTheme.of(context).primary;
    }
  }

  Widget _buildEmptyState({
    required BuildContext context,
    required String text,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: FlutterFlowTheme.of(context).bodyMedium,
        ),
      ),
    );
  }

  String _requestContextKey(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    final businessRef = data['businessRef'] as DocumentReference?;
    final eventRef = data['eventRef'] as DocumentReference?;
    final baseType = switch (type) {
      'business_create' => 'business_create',
      'event_create' => 'event_create',
      'business_edit' => 'business_edit',
      'event_edit' => 'event_edit',
      'highlight_request' => 'highlight_request',
      'highlight_banner' => 'highlight_banner',
      'highlight_normal' => 'highlight_normal',
      'pause_request' => 'pause_request',
      'cancel_request' => 'cancel_request',
      _ => type,
    };
    final target = businessRef?.path ?? eventRef?.path ?? '';
    return '$baseType|$target';
  }

  bool _hasPreviousRejectedForContext({
    required QueryDocumentSnapshot<Map<String, dynamic>> currentDoc,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> allDocs,
  }) {
    final currentData = currentDoc.data();
    final currentStatus =
        (currentData['status'] ?? '').toString().toLowerCase().trim();
    if (currentStatus != 'pending' && currentStatus != 'awaiting_approval') {
      return false;
    }
    final currentDate = _toDate(currentData['createdAt']);
    if (currentDate == null) return false;
    final currentKey = _requestContextKey(currentData);
    if (currentKey.endsWith('|')) return false;

    for (final doc in allDocs) {
      if (doc.reference.path == currentDoc.reference.path) continue;
      final data = doc.data();
      if (_requestContextKey(data) != currentKey) continue;
      final status = (data['status'] ?? '').toString().toLowerCase().trim();
      if (status != 'rejected') continue;
      final date = _toDate(data['createdAt']);
      if (date == null) continue;
      if (date.isBefore(currentDate)) return true;
    }
    return false;
  }

  Widget _buildList({
    required BuildContext context,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> allDocs,
    required String emptyText,
  }) {
    if (docs.isEmpty) {
      return _buildEmptyState(context: context, text: emptyText);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8.0, 12.0, 8.0, 24.0),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data();
        final type = (data['type'] ?? '').toString();
        final status =
            (data['status'] ?? 'pending').toString().toLowerCase().trim();
        final createdAtRaw = data['createdAt'];
        final createdAt = createdAtRaw is Timestamp
            ? createdAtRaw.toDate()
            : (createdAtRaw is DateTime ? createdAtRaw : null);
        final dateText = createdAt != null
            ? DateFormat('dd/MM/yyyy HH:mm').format(createdAt)
            : '-';
        final normalizedStatus = _normalizedStatus(type: type, status: status);
        final displayStatus = _hasPreviousRejectedForContext(
          currentDoc: docs[index],
          allDocs: allDocs,
        )
            ? 'resubmitted_pending'
            : normalizedStatus;
        final adminMessage = _adminMessage(data);
        final hasAdminMessage = adminMessage.isNotEmpty;
        final subtitle = _highlightPeriodText(
              type: type,
              status: displayStatus == 'resubmitted_pending'
                  ? 'pending'
                  : normalizedStatus,
              data: data,
            ) ??
            _subtitleByType(type);

        return InkWell(
          onTap: () => context.pushNamed(
            DetalhesSolicitacaoWidget.routeName,
            queryParameters: {
              'requestRef': serializeParam(
                docs[index].reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
          ),
          borderRadius: BorderRadius.circular(12.0),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12.0),
            decoration: _globalCardDecoration(context),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _typeLabel(type),
                          style: FlutterFlowTheme.of(context)
                              .bodyLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodyLargeFamily,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodyLargeIsCustom,
                              ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          normalizedStatus == 'rejected' && hasAdminMessage
                              ? _t(
                                  'Sua solicitação foi rejeitada.',
                                  'Your request was rejected.',
                                )
                              : subtitle,
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                        if (normalizedStatus == 'rejected' && hasAdminMessage)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              _t(
                                'Ver mensagem do administrador',
                                'View administrator message',
                              ),
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    color: FlutterFlowTheme.of(context).primary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodySmallIsCustom,
                                  ),
                            ),
                          ),
                        const SizedBox(height: 8.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 4.0,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(context, displayStatus)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999.0),
                            border: Border.all(
                              color: _statusColor(context, displayStatus),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            _statusLabel(displayStatus),
                            style: FlutterFlowTheme.of(context)
                                .bodySmall
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodySmallFamily,
                                  color: _statusColor(context, displayStatus),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodySmallIsCustom,
                                ),
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '${_t('Data', 'Date')}: $dateText',
                          style: FlutterFlowTheme.of(context).bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: _globalCardDecoration(
                      context,
                      radius: 40.0,
                      color: FlutterFlowTheme.of(context).primaryBackground,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.keyboard_arrow_right_rounded,
                        color: FlutterFlowTheme.of(context).primaryText,
                        size: 24.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserReference == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          title: Text(_t('Minhas solicitações', 'My requests')),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            _t(
              'Faça login para visualizar suas solicitações.',
              'Please log in to view your requests.',
            ),
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          leading: IconButton(
            onPressed: () => context.safePop(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
            ),
          ),
          title: Text(
            _t('Minhas solicitações', 'My requests'),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
          ),
          centerTitle: true,
          bottom: TabBar(
            labelColor: FlutterFlowTheme.of(context).primary,
            unselectedLabelColor: FlutterFlowTheme.of(context).secondaryText,
            labelStyle: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
            unselectedLabelStyle: FlutterFlowTheme.of(context)
                .titleMedium
                .override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  fontSize: 18.0,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
            indicatorColor: FlutterFlowTheme.of(context).primary,
            tabs: [
              Tab(text: _t('Ativas', 'Active')),
              Tab(text: _t('Histórico', 'History')),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('admin_requests')
              .where('userRef', isEqualTo: currentUserReference)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              if (kDebugMode) {
                appLog(
                  '[MinhasSolicitacoes] erro ao carregar admin_requests: ${snapshot.error}',
                );
              }
              return _buildEmptyState(
                context: context,
                text: _t(
                  'Não foi possível carregar suas solicitações agora. Tente novamente em instantes.',
                  'Could not load your requests right now. Please try again shortly.',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = [...snapshot.data!.docs];
            docs.sort((a, b) {
              final aDate = _toDate(a.data()['createdAt']);
              final bDate = _toDate(b.data()['createdAt']);
              if (aDate == null && bDate == null) return 0;
              if (aDate == null) return 1;
              if (bDate == null) return -1;
              return bDate.compareTo(aDate);
            });
            final filteredDocs = docs.where((doc) {
              final data = doc.data();
              final businessRef = data['businessRef'] as DocumentReference?;
              final eventRef = data['eventRef'] as DocumentReference?;
              if (widget.businessRef != null) {
                return businessRef?.path == widget.businessRef!.path;
              }
              if (widget.eventRef != null) {
                return eventRef?.path == widget.eventRef!.path;
              }
              return true;
            }).toList();

            WidgetsBinding.instance.addPostFrameCallback((_) {
              _markRequestsAsSeen(filteredDocs);
            });

            final latestDocPathByContext = <String, String>{};
            for (final doc in filteredDocs) {
              final key = _requestContextKey(doc.data());
              if (key.endsWith('|')) continue;
              latestDocPathByContext.putIfAbsent(key, () => doc.reference.path);
            }

            bool isLatestForContext(
                QueryDocumentSnapshot<Map<String, dynamic>> doc) {
              final key = _requestContextKey(doc.data());
              if (key.endsWith('|')) return true;
              return latestDocPathByContext[key] == doc.reference.path;
            }

            final activeDocs = filteredDocs.where((doc) {
              final data = doc.data();
              final type = (data['type'] ?? '').toString();
              final rawStatus =
                  (data['status'] ?? '').toString().toLowerCase().trim();
              final status = _normalizedStatus(type: type, status: rawStatus);
              if (_activeStatuses.contains(status)) {
                return isLatestForContext(doc);
              }
              if (_historyStatuses.contains(status)) return false;
              return isLatestForContext(doc);
            }).toList();

            final historyDocs = filteredDocs.where((doc) {
              final data = doc.data();
              final type = (data['type'] ?? '').toString();
              final rawStatus =
                  (data['status'] ?? '').toString().toLowerCase().trim();
              final status = _normalizedStatus(type: type, status: rawStatus);
              if (!isLatestForContext(doc)) return true;
              return _historyStatuses.contains(status);
            }).toList();

            if (kDebugMode) {
              appLog(
                '[MinhasSolicitacoes] totalUsuario=${docs.length} filtradas=${filteredDocs.length} businessRef=${widget.businessRef?.path ?? '-'} eventRef=${widget.eventRef?.path ?? '-'}',
              );
              for (final doc in filteredDocs) {
                final data = doc.data();
                final type = (data['type'] ?? '').toString();
                final rawStatus =
                    (data['status'] ?? '').toString().toLowerCase().trim();
                final status = _normalizedStatus(type: type, status: rawStatus);
                appLog('[MinhasSolicitacoes] id=${doc.id} status=$status');
                if (!_activeStatuses.contains(status) &&
                    !_historyStatuses.contains(status)) {
                  appLog(
                    '[MinhasSolicitacoes] status desconhecido enviado para Ativas: $status',
                  );
                }
              }
              appLog(
                '[MinhasSolicitacoes] ativas=${activeDocs.length} historico=${historyDocs.length}',
              );
            }

            return TabBarView(
              children: [
                _buildList(
                  context: context,
                  docs: activeDocs,
                  allDocs: filteredDocs,
                  emptyText: _t(
                      'Você não possui solicitações ativas no momento.',
                      'You have no active requests right now.'),
                ),
                _buildList(
                  context: context,
                  docs: historyDocs,
                  allDocs: filteredDocs,
                  emptyText: _t('Nenhuma solicitação anterior encontrada.',
                      'No previous requests found.'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
