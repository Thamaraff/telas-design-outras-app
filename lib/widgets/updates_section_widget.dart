import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/user/atualizacao_detalhes/atualizacao_detalhes_widget.dart';
import '/utils/region_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UpdatesSectionWidget extends StatelessWidget {
  const UpdatesSectionWidget({
    super.key,
    required this.sectionTitle,
    this.businessRef,
    this.eventRef,
  });

  final String sectionTitle;
  final DocumentReference? businessRef;
  final DocumentReference? eventRef;

  bool _isPt(BuildContext context) =>
      FFLocalizations.of(context).languageCode.toLowerCase().startsWith('pt');

  String _typeLabel(BuildContext context, String rawType) {
    final isPt = _isPt(context);
    switch (rawType.trim().toLowerCase()) {
      case 'promotion':
        return isPt ? 'Promoção' : 'Promotion';
      case 'announcement':
        return isPt ? 'Aviso' : 'Update';
      case 'new_batch':
        return isPt ? 'Novo lote' : 'New ticket release';
      case 'price_change':
        return isPt ? 'Mudança de preço' : 'Price update';
      case 'last_tickets':
        return isPt ? 'Últimos ingressos' : 'Last tickets';
      case 'expiring':
        return isPt ? 'Expirando' : 'Expiring';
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

  Color _typeColor(BuildContext context, String rawType) {
    switch (rawType.trim().toLowerCase()) {
      case 'promotion':
        return const Color(0xFF1B8E3E);
      case 'announcement':
        return const Color(0xFF1E88E5);
      case 'last_tickets':
        return const Color(0xFFE53935);
      case 'expiring':
        return const Color(0xFFEF6C00);
      default:
        return FlutterFlowTheme.of(context).primary;
    }
  }

  bool _isVisibleUpdate(Map<String, dynamic> data) {
    if (data['isActive'] != true) return false;

    final selectedRegion = normalizeRegionSlug(FFAppState().selectedRegion);
    final docRegion = normalizeRegionSlug((data['region'] ?? '').toString());
    if (docRegion != selectedRegion) return false;

    final expires = data['expiresAt'];
    DateTime? expiresAt;
    if (expires is DateTime) {
      expiresAt = expires;
    } else if (expires is Timestamp) {
      expiresAt = expires.toDate();
    }

    if (expiresAt != null && !expiresAt.isAfter(DateTime.now())) {
      return false;
    }

    return true;
  }

  DateTime _sortDate(Map<String, dynamic> data) {
    final created = data['createdAt'];
    if (created is DateTime) return created;
    if (created is Timestamp) return created.toDate();
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  DateTime? _expiresAt(Map<String, dynamic> data) {
    final expires = data['expiresAt'];
    if (expires is DateTime) return expires;
    if (expires is Timestamp) return expires.toDate();
    return null;
  }

  String _remainingLabel(BuildContext context, DateTime? expiresAt) {
    if (expiresAt == null) return '';
    final now = DateTime.now();
    final duration = expiresAt.difference(now);
    final isPt = _isPt(context);
    if (duration.inMinutes <= 0) {
      return isPt ? 'Encerra hoje' : 'Ends today';
    }
    if (duration.inDays >= 1) {
      final days = duration.inDays;
      if (isPt) return '$days ${days == 1 ? 'dia restante' : 'dias restantes'}';
      return '$days ${days == 1 ? 'day left' : 'days left'}';
    }
    final hours = duration.inHours.clamp(1, 23);
    if (isPt)
      return '$hours ${hours == 1 ? 'hora restante' : 'horas restantes'}';
    return '$hours ${hours == 1 ? 'hour left' : 'hours left'}';
  }

  String _ctaLabel(BuildContext context, String rawType) {
    final isPt = _isPt(context);
    return isPt ? 'Ver detalhes' : 'View details';
  }

  @override
  Widget build(BuildContext context) {
    final refField = businessRef != null ? 'businessRef' : 'eventRef';
    final refValue = businessRef ?? eventRef;
    if (refValue == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('updates')
          .where(refField, isEqualTo: refValue)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final docs = snapshot.data!.docs
            .where((doc) => _isVisibleUpdate(doc.data()))
            .toList(growable: false)
          ..sort((a, b) => _sortDate(b.data()).compareTo(_sortDate(a.data())));

        if (docs.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  sectionTitle,
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleMediumFamily,
                        fontWeight: FontWeight.w800,
                        color: FlutterFlowTheme.of(context).primary,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleMediumIsCustom,
                      ),
                ),
              ),
              const SizedBox(height: 10.0),
              ...docs.map((doc) {
                final data = doc.data();
                final rawType = (data['updateType'] ?? '').toString();
                final imageUrl = (data['imageUrl'] ?? '').toString().trim();
                final title = (data['title'] ?? '').toString().trim();
                final description =
                    (data['description'] ?? '').toString().trim();
                final typeLabel = _typeLabel(context, rawType);
                final typeColor = _typeColor(context, rawType);
                final expiresAt = _expiresAt(data);
                final remainingLabel = _remainingLabel(context, expiresAt);
                final fallbackSubtext =
                    _typeSubtext(context, rawType, eventRef != null);
                final descriptionToShow =
                    description.isNotEmpty ? description : fallbackSubtext;

                return InkWell(
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AtualizacaoDetalhesWidget(
                          updateRef: doc.reference,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(10.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: typeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999.0),
                              ),
                              child: Text(
                                typeLabel,
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: typeColor,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                            ),
                            const Spacer(),
                            if (remainingLabel.isNotEmpty)
                              Text(
                                remainingLabel,
                                textAlign: TextAlign.right,
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.0,
                                      useGoogleFonts: !FlutterFlowTheme.of(
                                              context)
                                          .bodySmallIsCustom,
                                    ),
                              ),
                          ],
                        ),
                        if (imageUrl.isNotEmpty) ...[
                          const SizedBox(height: 6.0),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.network(
                              imageUrl,
                              width: double.infinity,
                              height: 150.0,
                              fit: BoxFit.cover,
                              errorBuilder: (context, _, __) => Container(
                                height: 100.0,
                                color: FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (title.isNotEmpty) ...[
                          const SizedBox(height: 6.0),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: FlutterFlowTheme.of(context)
                                .titleMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                          ),
                        ],
                        if (descriptionToShow.isNotEmpty) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            descriptionToShow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodyMediumFamily,
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodyMediumIsCustom,
                                ),
                          ),
                        ],
                        const SizedBox(height: 2.0),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton.icon(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AtualizacaoDetalhesWidget(
                                    updateRef: doc.reference,
                                  ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                              backgroundColor: Colors.transparent,
                              elevation: 0.0,
                            ),
                            icon: Icon(
                              Icons.open_in_new_rounded,
                              size: 16.0,
                              color: const Color(0xFF7A7A7A),
                            ),
                            label: Text(
                              _ctaLabel(context, rawType),
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    color: const Color(0xFF7A7A7A),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodySmallIsCustom,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
