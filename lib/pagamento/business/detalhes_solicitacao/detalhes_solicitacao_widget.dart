import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/pagamento/business/impulsionar_anuncio_online/impulsionar_anuncio_online_widget.dart';
import '/utils/business_plan_utils.dart';
import 'package:flutter/material.dart';

class DetalhesSolicitacaoWidget extends StatefulWidget {
  const DetalhesSolicitacaoWidget({
    super.key,
    required this.requestRef,
  });

  final DocumentReference? requestRef;

  static String routeName = 'DetalhesSolicitacao';
  static String routePath = '/detalhesSolicitacao';

  @override
  State<DetalhesSolicitacaoWidget> createState() =>
      _DetalhesSolicitacaoWidgetState();
}

class _DetalhesSolicitacaoWidgetState extends State<DetalhesSolicitacaoWidget> {
  bool _hasMarkedRequestAsSeen = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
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

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }
    return <String, dynamic>{};
  }

  Future<void> _openBusinessPromotion(
    DocumentReference businessRef,
    Map<String, dynamic> data,
  ) async {
    final planType = normalizeBusinessPlanType(
      (data['planType'] ?? '').toString(),
    );
    if (isOnlineBusinessPlan(planType)) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ImpulsionarAnuncioOnlineWidget(
            businessRef: businessRef,
          ),
        ),
      );
      return;
    }

    context.pushNamed(
      ImpulsionarAnuncioWidget.routeName,
      queryParameters: {
        'businessRef': serializeParam(
          businessRef,
          ParamType.DocumentReference,
        ),
      }.withoutNulls,
    );
  }

  String _fieldLabel(String key) {
    switch (key) {
      case 'nome':
        return _t('Nome', 'Name');
      case 'descricao':
        return _t('Descrição', 'Description');
      case 'data':
        return _t('Data', 'Date');
      case 'horario':
        return _t('Horário', 'Time');
      case 'local':
        return _t('Local', 'Location');
      case 'bairro':
        return _t('Bairro', 'Suburb');
      case 'enderecoCompleto':
        return _t('Endereço completo', 'Full address');
      case 'imagem':
        return _t('Imagem', 'Image');
      case 'site':
      case 'website':
        return _t('Website', 'Website');
      case 'preco':
        return _t('Preço', 'Price');
      case 'categoria':
        return _t('Categoria', 'Category');
      case 'palavraschave':
        return _t('Palavras-chave', 'Keywords');
      case 'telefone':
        return _t('Telefone', 'Phone');
      case 'instagram':
        return _t('Instagram ou Facebook', 'Instagram or Facebook');
      case 'online':
        return _t('Atendimento online', 'Online service');
      case 'locLatlng':
        return _t('Localização no mapa', 'Map location');
      default:
        return key;
    }
  }

  String _valueText(dynamic value) {
    if (value == null) return '-';
    if (value is bool) return value ? _t('Sim', 'Yes') : _t('Não', 'No');
    if (value is num) return value.toString();
    if (value is Timestamp) {
      return DateFormat('dd/MM/yyyy HH:mm').format(value.toDate());
    }
    if (value is DateTime) {
      return DateFormat('dd/MM/yyyy HH:mm').format(value);
    }
    if (value is DocumentReference) return value.path;
    if (value is LatLng) {
      return '${value.latitude.toStringAsFixed(6)}, ${value.longitude.toStringAsFixed(6)}';
    }
    if (value is List) return value.join(', ');
    if (value is Map) return value.toString();
    final text = value.toString().trim();
    return text.isEmpty ? '-' : text;
  }

  String _normalizedType(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase().trim();
    if (type == 'highlight_banner' || type == 'highlight_normal') return type;
    if (type == 'highlight_request') {
      final hType =
          (data['highlightType'] ?? '').toString().toLowerCase().trim();
      if (hType == 'banner') return 'highlight_banner';
      return 'highlight_normal';
    }
    return type;
  }

  String _normalizedStatus({
    required String type,
    required String status,
  }) {
    if ((type == 'highlight_banner' ||
            type == 'highlight_normal' ||
            type == 'highlight_request') &&
        status == 'approved') {
      return 'active';
    }
    return status;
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
    return _toDate(data['effectiveEndDateTime']) ??
        _toDate(data['cancelledAt']) ??
        _toDate(data['completedAt']) ??
        _toDate(data['endDateTime']) ??
        _toDate(data['endDate']);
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
      case 'highlight_banner':
        return _t(
          'Divulgação: Banner promocional na página principal',
          'Promotion: Home page banner',
        );
      case 'highlight_normal':
        return _t(
          'Divulgação na página principal',
          'Home page promotion',
        );
      case 'highlight_request':
        return _t(
          'Solicitação de divulgação na página principal',
          'Home page promotion request',
        );
      case 'pause_request':
        return _t('Solicitação de suspensão', 'Pause request');
      case 'cancel_request':
        return _t('Solicitação de cancelamento', 'Cancellation request');
      default:
        return type;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'scheduled':
        return _t('Agendado', 'Scheduled');
      case 'active':
        return _t('Ativo', 'Active');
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
      case 'pause_pending':
        return _t('Suspensão pendente', 'Pause pending');
      case 'cancel_pending':
        return _t('Cancelamento pendente', 'Cancellation pending');
      case 'cancel_scheduled':
        return _t('Encerramento agendado', 'End scheduled');
      case 'pending':
      default:
        return _t('Em análise', 'Under review');
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
      case 'approved_pending_activation':
      case 'approved':
      case 'completed':
        return const Color(0xFF1B8E3E);
      case 'rejected':
        return FlutterFlowTheme.of(context).error;
      case 'scheduled':
      case 'pause_pending':
      case 'cancel_pending':
      case 'awaiting_approval':
      case 'cancel_scheduled':
      case 'pending':
      default:
        return const Color(0xFFCC8A00);
    }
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

  Future<void> _markRequestAsSeen(DocumentReference requestRef) async {
    if (_hasMarkedRequestAsSeen) return;
    _hasMarkedRequestAsSeen = true;
    try {
      await requestRef.update({
        'seenByUser': true,
        'userSeenAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      _hasMarkedRequestAsSeen = false;
    }
  }

  String _nextStepText({
    required String normalizedType,
    required String status,
    required Map<String, dynamic> data,
  }) {
    if (normalizedType == 'highlight_banner' ||
        normalizedType == 'highlight_normal') {
      final startDate = _highlightStartDateTime(data);
      final endDate = _highlightEndDateTime(data);
      final label = normalizedType == 'highlight_banner'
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
            'Sua solicitação não foi aprovada no momento. Veja a mensagem do administrador para entender o que precisa ser ajustado antes do reenvio.',
            'Your request was not approved at the moment. Check the administrator message to see what needs adjustment before resubmitting.',
          );
        default:
          break;
      }
    }

    switch (status) {
      case 'scheduled':
        return _t('Sua solicitação já foi programada.',
            'Your request has been scheduled.');
      case 'active':
      case 'approved_pending_activation':
      case 'approved':
        return _t(
            'Sua solicitação foi aprovada.', 'Your request was approved.');
      case 'rejected':
        return _t(
          'Sua solicitação não foi aprovada no momento. Veja a mensagem do administrador para entender o que precisa ser ajustado antes do reenvio.',
          'Your request was not approved at the moment. Check the administrator message to see what needs adjustment before resubmitting.',
        );
      case 'completed':
        return _t(
            'Sua solicitação foi concluída.', 'Your request was completed.');
      case 'awaiting_approval':
        return _t(
          'Sua solicitação está aguardando aprovação. Nenhuma cobrança foi feita ainda.',
          'Your request is awaiting approval. No charge has been made yet.',
        );
      case 'pending':
      default:
        return _t('Nossa equipe está revisando sua solicitação.',
            'Our team is reviewing your request.');
    }
  }

  bool _isEditableForResubmission(String type) {
    return {
      'business_create',
      'event_create',
      'business_edit',
      'event_edit',
      'highlight_banner',
      'highlight_normal',
    }.contains(type);
  }

  Future<void> _openEditAndResubmit({
    required String normalizedType,
    required Map<String, dynamic> data,
  }) async {
    final businessRef = data['businessRef'] as DocumentReference?;
    final eventRef = data['eventRef'] as DocumentReference?;

    if ((normalizedType == 'business_create' ||
            normalizedType == 'business_edit') &&
        businessRef != null) {
      context.pushNamed(
        EditarBusinessWidget.routeName,
        queryParameters: {
          'businessRef': serializeParam(
            businessRef,
            ParamType.DocumentReference,
          ),
        }.withoutNulls,
      );
      return;
    }

    if ((normalizedType == 'event_create' || normalizedType == 'event_edit') &&
        eventRef != null) {
      context.pushNamed(
        EditarEventWidget.routeName,
        queryParameters: {
          'eventDetailsRef': serializeParam(
            eventRef,
            ParamType.DocumentReference,
          ),
        }.withoutNulls,
      );
      return;
    }

    if (normalizedType == 'highlight_banner' ||
        normalizedType == 'highlight_normal') {
      if (businessRef != null) {
        await _openBusinessPromotion(businessRef, data);
        return;
      }
      if (eventRef != null) {
        context.pushNamed(
          ImpulsionarAnuncioEventoWidget.routeName,
          queryParameters: {
            'eventRef': serializeParam(
              eventRef,
              ParamType.DocumentReference,
            ),
          }.withoutNulls,
        );
        return;
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _t(
            'Não foi possível abrir a tela de edição desta solicitação.',
            'Could not open the edit screen for this request.',
          ),
        ),
      ),
    );
  }

  double _highlightPrice({
    required String? planType,
    required String type,
    required int days,
  }) {
    return businessHighlightPriceAud(
      planType: planType,
      type: type == 'highlight_banner' ? 'banner' : 'normal',
      days: days,
    );
  }

  Widget _section({
    String? title,
    required Widget child,
  }) {
    final hasTitle = (title ?? '').trim().isNotEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: FlutterFlowTheme.of(context).alternate,
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6.0,
            color: Color(0x12000000),
            offset: Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle) ...[
            Text(
              title!,
              style: FlutterFlowTheme.of(context).titleMedium.override(
                    fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleMediumIsCustom,
                  ),
            ),
            const SizedBox(height: 10.0),
          ],
          child,
        ],
      ),
    );
  }

  Widget _changesSection(Map<String, dynamic> data) {
    final requestedChanges = _asMap(data['requestedChanges']);
    final previousValues = _asMap(data['previousValues']);
    if (requestedChanges.isEmpty) {
      return Text(
        'Nenhuma alteração detalhada foi enviada.',
        style: FlutterFlowTheme.of(context).bodyMedium,
      );
    }

    final keys = requestedChanges.keys.toList()..sort();
    return Column(
      children: keys.map((key) {
        final oldValue = previousValues[key];
        final newValue = requestedChanges[key];
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8.0),
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).primaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _fieldLabel(key),
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
              const SizedBox(height: 4.0),
              Text(
                'De: ${_valueText(oldValue)}',
                style: FlutterFlowTheme.of(context).bodySmall,
              ),
              const SizedBox(height: 10.0),
              Text(
                'Para: ${_valueText(newValue)}',
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: FlutterFlowTheme.of(context).alternate,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _highlightSection({
    required Map<String, dynamic> data,
    required String normalizedType,
    required String status,
  }) {
    final daysRaw = data['highlightDays'] ?? data['homepageDays'];
    final days =
        daysRaw is int ? daysRaw : int.tryParse(daysRaw?.toString() ?? '');
    final approvalAmountRaw = data['approvalAmountCents'];
    final approvalAmountCents = approvalAmountRaw is int
        ? approvalAmountRaw
        : approvalAmountRaw is num
            ? approvalAmountRaw.toInt()
            : int.tryParse(approvalAmountRaw?.toString() ?? '');
    final price = approvalAmountCents != null && approvalAmountCents > 0
        ? approvalAmountCents / 100.0
        : (days == null)
            ? 0.0
            : _highlightPrice(
                planType: (data['planType'] ?? '').toString(),
                type: normalizedType,
                days: days,
              );
    final paymentId = (data['paymentId'] ?? '').toString().trim();
    final startDate = _highlightStartDateTime(data);
    final endDate = _highlightEndDateTime(data);
    final label = normalizedType == 'highlight_banner' ? 'banner' : 'destaque';

    String scheduleText;
    if (status == 'pending' || status == 'awaiting_approval') {
      scheduleText = _t(
        'Seu pedido foi recebido e está aguardando aprovação. A data de início será confirmada em breve e nenhuma cobrança será feita antes disso.',
        'Your request was received and is awaiting approval. The start date will be confirmed soon and no charge will be made before that.',
      );
    } else if (status == 'scheduled') {
      scheduleText = _t(
        'Seu $label foi agendado para ${_formatFriendlyDateTime(startDate)} até ${_formatFriendlyDateTime(endDate)}.',
        'Your $label is scheduled from ${_formatFriendlyDateTime(startDate)} to ${_formatFriendlyDateTime(endDate)}.',
      );
    } else if (status == 'active') {
      scheduleText = _t(
        'Seu $label está ativo até ${_formatFriendlyDateTime(endDate)}.',
        'Your $label is active until ${_formatFriendlyDateTime(endDate)}.',
      );
    } else if (status == 'completed') {
      scheduleText = _t(
        'Seu período de $label foi encerrado em ${_formatFriendlyDateTime(endDate)}.',
        'Your $label period ended on ${_formatFriendlyDateTime(endDate)}.',
      );
    } else if (status == 'rejected') {
      scheduleText = _t(
        'Sua solicitação de $label não foi aprovada.',
        'Your $label request was not approved.',
      );
    } else {
      scheduleText = '${_t('Status', 'Status')}: ${_statusLabel(status)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${_t('Tipo', 'Type')}: ${_typeLabel(normalizedType)}'),
        if (days != null) ...[
          const SizedBox(height: 4.0),
          Text('${_t('Duração', 'Duration')}: $days ${_t('dias', 'days')}'),
        ],
        if (price > 0) ...[
          const SizedBox(height: 4.0),
          Text('${_t('Valor', 'Price')}: AUD \$${price.toStringAsFixed(2)}'),
        ],
        if (paymentId.isNotEmpty) ...[
          const SizedBox(height: 4.0),
          Text('Payment ID: $paymentId'),
        ],
        const SizedBox(height: 6.0),
        Text(scheduleText),
      ],
    );
  }

  Widget _pauseOrCancelSection({
    required Map<String, dynamic> data,
    required bool isCancel,
  }) {
    final reason = (data['reason'] ?? data['pauseReason'] ?? '-').toString();
    final activeUntil = _toDate(data['activeUntil']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${_t('Motivo', 'Reason')}: $reason'),
        if (activeUntil != null) ...[
          const SizedBox(height: 4.0),
          Text(
            '${_t('Ativo até', 'Active until')} ${DateFormat('dd MMM yy', 'en_US').format(activeUntil)}',
          ),
        ],
        if (isCancel) ...[
          const SizedBox(height: 8.0),
          Text(
            _t(
              'Aviso: o cancelamento pode resultar em encerramento definitivo do anúncio.',
              'Warning: cancellation may result in permanent closure of the ad.',
            ),
            style: FlutterFlowTheme.of(context).bodySmall.override(
                  fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                  color: FlutterFlowTheme.of(context).error,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodySmallIsCustom,
                ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.requestRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
            ),
            onPressed: () => context.safePop(),
          ),
          title: Text(_t('Resumo', 'Summary')),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
            _t('Solicitação inválida.', 'Invalid request.'),
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.requestRef!
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            appBar: AppBar(
              backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
                onPressed: () => context.safePop(),
              ),
              title: Text(_t('Resumo', 'Summary')),
              centerTitle: true,
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.data!.exists) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            appBar: AppBar(
              backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
                onPressed: () => context.safePop(),
              ),
              title: Text(_t('Resumo', 'Summary')),
              centerTitle: true,
            ),
            body: Center(
              child: Text(
                _t('Solicitação não encontrada.', 'Request not found.'),
                style: FlutterFlowTheme.of(context).bodyMedium,
              ),
            ),
          );
        }

        final data = snapshot.data!.data() ?? <String, dynamic>{};
        final normalizedType = _normalizedType(data);
        final rawStatus =
            (data['status'] ?? 'pending').toString().toLowerCase().trim();
        final status = _normalizedStatus(
          type: normalizedType,
          status: rawStatus,
        );
        final adminMessage = (data['adminMessage'] ?? '').toString().trim();
        final hasAdminMessage = adminMessage.isNotEmpty;
        final requiresResubmission = data['requiresResubmission'] == true;
        final createdAt = _toDate(data['createdAt']);
        final title = (data['title'] ?? '').toString().trim().isNotEmpty
            ? data['title'].toString().trim()
            : _typeLabel(normalizedType);

        if (_isActionableRejection(data)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final requestRef = widget.requestRef;
            if (requestRef == null) return;
            _markRequestAsSeen(requestRef);
          });
        }

        return Scaffold(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          appBar: AppBar(
            backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: FlutterFlowTheme.of(context).primary,
              ),
              onPressed: () => context.safePop(),
            ),
            title: Text(_t('Resumo', 'Summary')),
            centerTitle: true,
          ),
          body: SafeArea(
            top: true,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16.0,
                14.0,
                16.0,
                32.0 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                _section(
                  title: '',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 8.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999.0),
                          border: Border.all(
                            color: _statusColor(status),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          _statusLabel(status),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color: _statusColor(status),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        '${_t('Data de envio', 'Sent on')}: ${createdAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(createdAt) : '-'}',
                      ),
                    ],
                  ),
                ),
                if (normalizedType == 'business_edit' ||
                    normalizedType == 'event_edit')
                  _section(
                    title: _t('Alterações solicitadas', 'Requested changes'),
                    child: _changesSection(data),
                  ),
                if (normalizedType == 'highlight_banner' ||
                    normalizedType == 'highlight_normal')
                  _section(
                    title: _t('Impulsionamento', 'Promotion'),
                    child: _highlightSection(
                      data: data,
                      normalizedType: normalizedType,
                      status: status,
                    ),
                  ),
                if (normalizedType == 'pause_request')
                  _section(
                    title: _t('Suspensão', 'Pause'),
                    child: _pauseOrCancelSection(
                      data: data,
                      isCancel: false,
                    ),
                  ),
                if (normalizedType == 'cancel_request')
                  _section(
                    title: _t('Cancelamento', 'Cancellation'),
                    child: _pauseOrCancelSection(
                      data: data,
                      isCancel: true,
                    ),
                  ),
                _section(
                  title: _t('Próximos passos', 'Next steps'),
                  child: Text(
                    _nextStepText(
                      normalizedType: normalizedType,
                      status: status,
                      data: data,
                    ),
                    style: FlutterFlowTheme.of(context).bodyMedium,
                  ),
                ),
                if (hasAdminMessage)
                  _section(
                    title: _t(
                        'Mensagem do administrador', 'Administrator message'),
                    child: Text(
                      adminMessage,
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    ),
                  ),
                if (requiresResubmission &&
                    _isEditableForResubmission(normalizedType))
                  _section(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openEditAndResubmit(
                          normalizedType: normalizedType,
                          data: data,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar e reenviar'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46.0),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
