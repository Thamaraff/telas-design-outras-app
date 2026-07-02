import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class AtualizacaoDetalhesWidget extends StatelessWidget {
  const AtualizacaoDetalhesWidget({
    super.key,
    required this.updateRef,
  });

  final DocumentReference updateRef;

  bool _isPt(BuildContext context) =>
      FFLocalizations.of(context).languageCode.toLowerCase().startsWith('pt');

  String _t(BuildContext context, String pt, String en) {
    return _isPt(context) ? pt : en;
  }

  String _typeLabel(BuildContext context, String rawType) {
    final isPt = _isPt(context);
    switch (rawType.trim().toLowerCase()) {
      case 'promotion':
        return isPt ? 'Promoção' : 'Promotion';
      case 'announcement':
        return isPt ? 'Novidade' : 'Update';
      case 'new_batch':
        return isPt ? 'Novo lote' : 'New ticket release';
      case 'price_change':
        return isPt ? 'Mudança de valor' : 'Price update';
      case 'last_tickets':
        return isPt ? 'Últimos ingressos' : 'Last tickets';
      default:
        return isPt ? 'Atualização' : 'Update';
    }
  }

  String _typeSubtext(BuildContext context, String rawType, bool isEvent) {
    final isPt = _isPt(context);
    final type = rawType.trim().toLowerCase();
    if (isPt) {
      if (!isEvent) {
        if (type == 'promotion') return 'Oferta especial disponível agora';
        return 'Nova atualização deste business';
      }
      if (type == 'new_batch')
        return 'Um novo lote de ingressos está disponível';
      if (type == 'price_change')
        return 'Os preços dos ingressos foram atualizados';
      if (type == 'last_tickets') return 'Os ingressos estão quase esgotados';
      return 'Nova atualização sobre este evento';
    }

    if (!isEvent) {
      if (type == 'promotion') return 'Special offer available now';
      return 'New update from this business';
    }
    if (type == 'new_batch') return 'A new ticket release is now available';
    if (type == 'price_change') return 'Ticket prices have been updated';
    if (type == 'last_tickets') return 'Tickets are almost sold out';
    return 'New update about this event';
  }

  DateTime? _date(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yy, HH:mm', 'en_US').format(date);
  }

  String _validityLabel(BuildContext context, DateTime? expiresAt) {
    if (expiresAt == null) {
      return _t(context, 'Sem validade definida', 'No expiration set');
    }
    final formatted = DateFormat('dd MMM yy', 'en_US').format(expiresAt);
    return _t(context, 'Válido até $formatted', 'Valid until $formatted');
  }

  String _remainingLabel(BuildContext context, DateTime? expiresAt) {
    if (expiresAt == null) return '';
    final now = DateTime.now();
    final diff = expiresAt.difference(now);
    if (diff.inMinutes <= 0) {
      return _t(context, 'Encerra hoje', 'Ends today');
    }
    if (diff.inDays >= 1) {
      final days = diff.inDays;
      return _t(
        context,
        'Termina em $days ${days == 1 ? 'dia' : 'dias'}',
        'Ends in $days ${days == 1 ? 'day' : 'days'}',
      );
    }
    final hours = diff.inHours.clamp(1, 23);
    return _t(
      context,
      'Termina em $hours ${hours == 1 ? 'hora' : 'horas'}',
      'Ends in $hours ${hours == 1 ? 'hour' : 'hours'}',
    );
  }

  Future<String> _originName({
    required bool isEvent,
    required DocumentReference? businessRef,
    required DocumentReference? eventRef,
  }) async {
    if (isEvent && eventRef != null) {
      final event = await EventosRecord.getDocumentOnce(eventRef);
      return event.nome.trim().isNotEmpty ? event.nome : 'Evento';
    }
    if (businessRef != null) {
      final business = await ProfissionaisRecord.getDocumentOnce(businessRef);
      return business.nome.trim().isNotEmpty ? business.nome : 'Business';
    }
    return '-';
  }

  Future<void> _goToOrigin({
    required BuildContext context,
    required bool isEvent,
    required DocumentReference? businessRef,
    required DocumentReference? eventRef,
  }) async {
    if (Navigator.of(context).canPop()) {
      context.safePop();
      return;
    }

    if (isEvent && eventRef != null) {
      context.pushNamed(
        EventosDetalhesWidget.routeName,
        queryParameters: {
          'eventDetailsRef': serializeParam(
            eventRef,
            ParamType.DocumentReference,
          ),
        }.withoutNulls,
      );
      return;
    }

    if (businessRef != null) {
      context.pushNamed(
        SobreWidget.routeName,
        queryParameters: {
          'profRef': serializeParam(
            businessRef,
            ParamType.DocumentReference,
          ),
          'publicView': serializeParam(true, ParamType.bool),
        }.withoutNulls,
      );
      return;
    }

    context.safePop();
  }

  Future<void> _shareUpdate({
    required BuildContext context,
    required String title,
    required String description,
    required String updateType,
    required bool isEvent,
  }) async {
    final parts = <String>[
      _t(context, 'Confira esta atualização no meuBR:', 'Check this update on meuBR:'),
      if (title.trim().isNotEmpty) title.trim(),
      '${_t(context, 'Tipo', 'Type')}: ${_typeLabel(context, updateType)}',
      if (description.trim().isNotEmpty) description.trim(),
      _typeSubtext(context, updateType, isEvent),
    ];

    await SharePlus.instance.share(
      ShareParams(
        text: parts.join('\n'),
      ),
    );
  }

  Widget _infoRow({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(
              icon,
              size: 16.0,
              color: FlutterFlowTheme.of(context).secondaryText,
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: updateRef.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final rawData = snapshot.data!.data();
        final data =
            rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};

        if (data.isEmpty) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            appBar: AppBar(
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
                onPressed: () => context.safePop(),
              ),
              title: Text(_t(context, 'Novidade', 'Update')),
              centerTitle: true,
            ),
            body: Center(
              child: Text(
                _t(context, 'Atualização não encontrada.', 'Update not found.'),
              ),
            ),
          );
        }

        final imageUrl = (data['imageUrl'] ?? '').toString().trim();
        final title = (data['title'] ?? '').toString().trim();
        final description = (data['description'] ?? '').toString().trim();
        final updateType = (data['updateType'] ?? '').toString().trim();
        final expiresAt = _date(data['expiresAt']);
        final createdAt = _date(data['createdAt']);
        final businessRef = data['businessRef'] as DocumentReference?;
        final eventRef = data['eventRef'] as DocumentReference?;
        final isEvent = eventRef != null;
        final remainingLabel = _remainingLabel(context, expiresAt);
        final fallbackSubtext = _typeSubtext(context, updateType, isEvent);
        final descriptionToShow =
            description.isNotEmpty ? description : fallbackSubtext;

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
            title: Text(_typeLabel(context, updateType)),
            titleTextStyle: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  color: FlutterFlowTheme.of(context).primaryText,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 20.0),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageUrl.isNotEmpty)
                      Image.network(
                        imageUrl,
                        width: double.infinity,
                        height: 230.0,
                        fit: BoxFit.cover,
                        errorBuilder: (context, _, __) => Container(
                          height: 150.0,
                          color: FlutterFlowTheme.of(context).primaryBackground,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: FlutterFlowTheme.of(context).secondaryText,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        height: 120.0,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              FlutterFlowTheme.of(context)
                                  .primary
                                  .withValues(alpha: 0.20),
                              FlutterFlowTheme.of(context).secondaryBackground,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.campaign_outlined,
                          size: 36.0,
                          color: FlutterFlowTheme.of(context).primary,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: remainingLabel.isNotEmpty
                                      ? Text(
                                          remainingLabel,
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmallFamily,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .secondaryText,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(context)
                                                        .bodySmallIsCustom,
                                              ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                InkWell(
                                  onTap: () async {
                                    await _shareUpdate(
                                      context: context,
                                      title: title,
                                      description: descriptionToShow,
                                      updateType: updateType,
                                      isEvent: isEvent,
                                    );
                                  },
                                  child: Icon(
                                    Icons.share_outlined,
                                    size: 18.0,
                                    color: FlutterFlowTheme.of(context).primary,
                                  ),
                                ),
                              ],
                            ),
                            if (title.isNotEmpty) ...[
                              const SizedBox(height: 12.0),
                              Text(
                                title,
                                style: FlutterFlowTheme.of(context)
                                    .headlineSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .headlineSmallFamily,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .headlineSmallIsCustom,
                                    ),
                              ),
                            ],
                            const SizedBox(height: 8.0),
                            FutureBuilder<String>(
                              future: _originName(
                                isEvent: isEvent,
                                businessRef: businessRef,
                                eventRef: eventRef,
                              ),
                              builder: (context, originSnapshot) {
                                final originName =
                                    originSnapshot.data?.trim().isNotEmpty ==
                                            true
                                        ? originSnapshot.data!.trim()
                                        : _t(context, 'origem', 'source');
                                final prefix = isEvent
                                    ? _t(
                                        context,
                                        'Atualizacao de ',
                                        'Update from ',
                                      )
                                    : _t(
                                        context,
                                        'Publicado por ',
                                        'Published by ',
                                      );
                                return Text(
                                  '$prefix$originName',
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                );
                              },
                            ),
                            if (descriptionToShow.isNotEmpty) ...[
                              const SizedBox(height: 14.0),
                              Text(
                                descriptionToShow,
                                style: FlutterFlowTheme.of(context)
                                    .bodyLarge
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodyLargeFamily,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodyLargeIsCustom,
                                    ),
                              ),
                            ],
                            const SizedBox(height: 16.0),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 12.0,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFCF6),
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(
                                  color: const Color(0xFFDFB23C),
                                  width: 0.07,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 8.0,
                                    color: Color(0x567A7A7A),
                                    offset: Offset(0.0, 2.0),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _t(context, 'Informações', 'Information'),
                                    style: FlutterFlowTheme.of(context)
                                        .titleSmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .titleSmallFamily,
                                          color: const Color(0xFF333333),
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .titleSmallIsCustom,
                                        ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  _infoRow(
                                    context: context,
                                    icon: Icons.sell_outlined,
                                    label: _t(context, 'Tipo', 'Type'),
                                    value: _typeLabel(context, updateType),
                                  ),
                                  _infoRow(
                                    context: context,
                                    icon: Icons.calendar_month_outlined,
                                    label:
                                        _t(context, 'Publicado', 'Published'),
                                    value: _formatDate(createdAt),
                                  ),
                                  _infoRow(
                                    context: context,
                                    icon: Icons.schedule_outlined,
                                    label: _t(context, 'Validade', 'Validity'),
                                    value: _validityLabel(context, expiresAt),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: FFButtonWidget(
                    onPressed: () async => _goToOrigin(
                      context: context,
                      isEvent: isEvent,
                      businessRef: businessRef,
                      eventRef: eventRef,
                    ),
                    text: _t(
                      context,
                      isEvent ? 'Ver evento' : 'Ver business',
                      isEvent ? 'View event' : 'View business',
                    ),
                    options: FFButtonOptions(
                      width: double.infinity,
                      height: 52.0,
                      color: FlutterFlowTheme.of(context).primary,
                      textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).titleSmallFamily,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.0,
                            useGoogleFonts: !FlutterFlowTheme.of(context)
                                .titleSmallIsCustom,
                          ),
                      borderRadius: BorderRadius.circular(12.0),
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
