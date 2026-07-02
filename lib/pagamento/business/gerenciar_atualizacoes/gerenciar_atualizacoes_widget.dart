import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/pagamento/business/criar_atualizacao/criar_atualizacao_widget.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class GerenciarAtualizacoesWidget extends StatefulWidget {
  const GerenciarAtualizacoesWidget({
    super.key,
    this.businessRef,
    this.eventRef,
    this.targetName,
    this.initialRegion,
  });

  final DocumentReference? businessRef;
  final DocumentReference? eventRef;
  final String? targetName;
  final String? initialRegion;

  @override
  State<GerenciarAtualizacoesWidget> createState() =>
      _GerenciarAtualizacoesWidgetState();
}

class _GerenciarAtualizacoesWidgetState
    extends State<GerenciarAtualizacoesWidget> {
  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const Offset _cardShadowOffset = Offset(0.0, 2.0);

  bool get _isEvent => widget.eventRef != null;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _typeLabel(String rawType) {
    final type = rawType.trim().toLowerCase();
    switch (type) {
      case 'promotion':
        return _t('Promoção', 'Promotion');
      case 'announcement':
        return _t('Atualização', 'Update');
      case 'new_batch':
        return _t('Novo lote', 'New ticket release');
      case 'price_change':
        return _t('Mudança de preço', 'Price update');
      case 'last_tickets':
        return _t('Últimos ingressos', 'Last tickets');
      default:
        return _t('Atualização', 'Update');
    }
  }

  DateTime? _asDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    return null;
  }

  DateTime _sortDate(Map<String, dynamic> data) {
    return _asDate(data['updatedAt']) ??
        _asDate(data['createdAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  bool _isActive(Map<String, dynamic> data) {
    if (data['isActive'] != true) return false;
    final expiresAt = _asDate(data['expiresAt']);
    if (expiresAt == null) return true;
    return expiresAt.isAfter(DateTime.now());
  }

  String _statusLabel(Map<String, dynamic> data) {
    return _isActive(data) ? _t('Ativo', 'Active') : _t('Expirado', 'Expired');
  }

  Color _statusColor(Map<String, dynamic> data) {
    return _isActive(data) ? const Color(0xFF1B8E3E) : const Color(0xFFB35A00);
  }

  String _expiryLabel(Map<String, dynamic> data) {
    final expiresAt = _asDate(data['expiresAt']);
    if (expiresAt == null) return _t('Sem validade', 'No expiration');
    final formatted = DateFormat('dd MMM yy, HH:mm', 'en_US').format(expiresAt);
    return _t('Válido até $formatted', 'Valid until $formatted');
  }

  Future<void> _openCreate({DocumentReference? updateRef}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CriarAtualizacaoWidget(
          updateRef: updateRef,
          businessRef: widget.businessRef,
          eventRef: widget.eventRef,
          targetName: widget.targetName,
          initialRegion: widget.initialRegion,
        ),
      ),
    );
    if (mounted) safeSetState(() {});
  }

  Future<void> _deleteUpdate(
    DocumentReference updateRef,
    Map<String, dynamic> data,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('Excluir novidade', 'Delete update')),
        content: Text(
          _t(
            'Essa novidade deixará de aparecer para os usuários. Deseja continuar?',
            'This update will no longer be visible to users. Do you want to continue?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_t('Cancelar', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(_t('Excluir', 'Delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final imageUrl = (data['imageUrl'] ?? '').toString().trim();
    if (imageUrl.isNotEmpty) {
      try {
        final storageRef = FirebaseStorage.instance.refFromURL(imageUrl);
        await storageRef.delete();
      } catch (_) {
        // Ignore storage deletion failures so Firestore cleanup still succeeds.
      }
    }

    await updateRef.delete();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _t(
            'Novidade excluída da plataforma com sucesso.',
            'Update deleted from the platform successfully.',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    BoxDecoration _cardDecoration({
      double radius = 14.0,
      Color? color,
    }) =>
        BoxDecoration(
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

    final refField = _isEvent ? 'eventRef' : 'businessRef';
    final refValue = widget.eventRef ?? widget.businessRef;

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: FlutterFlowTheme.of(context).primary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEvent
              ? _t('Gerenciar atualizações', 'Manage updates')
              : _t('Gerenciar novidades', 'Manage updates'),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: refValue == null
            ? Center(
                child: Text(
                  _t('Referência inválida.', 'Invalid reference.'),
                ),
              )
            : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('updates')
                    .where(refField, isEqualTo: refValue)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(
                      child: SizedBox(
                        width: 40.0,
                        height: 40.0,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            FlutterFlowTheme.of(context).primary,
                          ),
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs.toList(growable: false)
                    ..sort((a, b) =>
                        _sortDate(b.data()).compareTo(_sortDate(a.data())));

                  if (docs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _t('Você ainda não publicou novidades',
                                  'You have not published any updates yet'),
                              textAlign: TextAlign.center,
                              style: FlutterFlowTheme.of(context).titleMedium,
                            ),
                            const SizedBox(height: 14.0),
                            FFButtonWidget(
                              onPressed: () async => _openCreate(),
                              text: _t('Publicar novidade', 'Publish update'),
                              options: FFButtonOptions(
                                width: 220.0,
                                height: 44.0,
                                color: FlutterFlowTheme.of(context).primary,
                                textStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .titleSmallFamily,
                                      color: Colors.white,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleSmallIsCustom,
                                    ),
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      16.0,
                      16.0,
                      16.0,
                      24.0 + MediaQuery.of(context).padding.bottom,
                    ),
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FFButtonWidget(
                          onPressed: () async => _openCreate(),
                          text: _t('+ Publicar novidade', '+ Publish update'),
                          options: FFButtonOptions(
                            height: 42.0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14.0,
                              vertical: 0.0,
                            ),
                            color: FlutterFlowTheme.of(context).primary,
                            textStyle: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodyMediumFamily,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodyMediumIsCustom,
                                ),
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      ...docs.map((doc) {
                        final data = doc.data();
                        final imageUrl =
                            (data['imageUrl'] ?? '').toString().trim();
                        final title = (data['title'] ?? '').toString().trim();
                        final type =
                            _typeLabel((data['updateType'] ?? '').toString());
                        final status = _statusLabel(data);
                        final statusColor = _statusColor(data);
                        final expiryLabel = _expiryLabel(data);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          padding: const EdgeInsets.all(12.0),
                          decoration: _cardDecoration(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (imageUrl.isNotEmpty) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.0),
                                  child: Image.network(
                                    imageUrl,
                                    width: double.infinity,
                                    height: 130.0,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, _, __) => Container(
                                      height: 90.0,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                              ],
                              Text(
                                title.isEmpty
                                    ? _t('Sem título', 'Untitled')
                                    : title,
                                style: FlutterFlowTheme.of(context)
                                    .titleMedium
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .titleMediumFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleMediumIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 6.0),
                              Row(
                                children: [
                                  Text(
                                    type,
                                    style:
                                        FlutterFlowTheme.of(context).bodySmall,
                                  ),
                                  const SizedBox(width: 10.0),
                                  Text(
                                    status,
                                    style: FlutterFlowTheme.of(context)
                                        .bodySmall
                                        .override(
                                          fontFamily:
                                              FlutterFlowTheme.of(context)
                                                  .bodySmallFamily,
                                          color: statusColor,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.0,
                                          useGoogleFonts:
                                              !FlutterFlowTheme.of(context)
                                                  .bodySmallIsCustom,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                expiryLabel,
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 10.0),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: _cardDecoration(
                                        radius: 10.0,
                                        color: const Color(0xFFFFFFFF),
                                      ),
                                      child: OutlinedButton(
                                        onPressed: () async => _openCreate(
                                          updateRef: doc.reference,
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryText,
                                          backgroundColor:
                                              const Color(0xFFFFFFFF),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          ),
                                          side: BorderSide.none,
                                        ),
                                        child: Text(_t('Editar', 'Edit')),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10.0),
                                  Expanded(
                                    child: Container(
                                      decoration: _cardDecoration(
                                        radius: 10.0,
                                        color: const Color(0xFFFFFFFF),
                                      ),
                                      child: OutlinedButton(
                                        onPressed: () async =>
                                            _deleteUpdate(doc.reference, data),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              FlutterFlowTheme.of(context)
                                                  .primaryText,
                                          backgroundColor:
                                              const Color(0xFFFFFFFF),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          ),
                                          side: BorderSide.none,
                                        ),
                                        child: Text(_t('Excluir', 'Delete')),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
