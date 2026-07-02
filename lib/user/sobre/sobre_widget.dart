import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/location_display_utils.dart';
import '/pagamento/business/impulsionar_anuncio_online/impulsionar_anuncio_online_widget.dart';
import '/utils/business_plan_utils.dart';
import '/widgets/app_network_image.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';
import '/widgets/expandable_description_text.dart';
import '/widgets/updates_section_widget.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class SobreWidget extends StatefulWidget {
  const SobreWidget({
    super.key,
    required this.profRef,
    this.publicView = false,
  });

  final DocumentReference? profRef;
  final bool publicView;

  static String routeName = 'Sobre';
  static String routePath = '/sobre';

  @override
  State<SobreWidget> createState() => _SobreWidgetState();
}

class _SobreWidgetState extends State<SobreWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _statusRaw(ProfissionaisRecord prof) =>
      ((prof.snapshotData['status'] as String?) ?? '').toLowerCase().trim();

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

  String _businessLocationPill(ProfissionaisRecord prof) {
    return extractNeighborhood(
      fullAddress: prof.local,
      extraData: prof.snapshotData,
    );
  }

  String _businessFullAddress(ProfissionaisRecord prof) {
    return extractFullAddress(
      fallbackAddress: prof.local,
      extraData: prof.snapshotData,
    );
  }

  String _locationPillText(ProfissionaisRecord prof) {
    final neighborhood = _businessLocationPill(prof).trim();
    if (neighborhood.isNotEmpty) return neighborhood;
    final full = _businessFullAddress(prof).trim();
    if (full.isNotEmpty) return full;
    return _t('Local não informado', 'Location not informed');
  }

  String _businessBannerImageUrl(ProfissionaisRecord prof) {
    final explicit =
        (prof.snapshotData['bannerImageUrl'] ?? '').toString().trim();
    if (explicit.isNotEmpty) return explicit;
    return prof.imagem;
  }

  double _businessBannerOffsetX(ProfissionaisRecord prof) {
    return ((prof.snapshotData['bannerOffsetX'] as num?) ?? 0).toDouble();
  }

  double _businessBannerOffsetY(ProfissionaisRecord prof) {
    return ((prof.snapshotData['bannerOffsetY'] as num?) ?? 0).toDouble();
  }

  double _businessBannerScale(ProfissionaisRecord prof) {
    return clampBusinessBannerScale(
      ((prof.snapshotData['bannerScale'] as num?) ?? 1).toDouble(),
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

  String _businessHoursText(ProfissionaisRecord prof) {
    final data = prof.snapshotData;
    final candidates = [
      data['horarioFuncionamento'],
      data['horario'],
      data['businessHours'],
      data['openingHours'],
    ];
    for (final value in candidates) {
      final text = (value ?? '').toString().trim();
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  List<String> _galleryImages(ProfissionaisRecord prof) {
    final data = prof.snapshotData;
    if (data['hasGallery'] != true) return const [];
    final candidates = [
      data['galleryImages'],
      data['galeriaImages'],
      data['galeria'],
      data['imagensGaleria'],
    ];
    final urls = <String>[];
    for (final candidate in candidates) {
      if (candidate is List) {
        for (final item in candidate) {
          final url = (item ?? '').toString().trim();
          if (url.startsWith('http')) {
            urls.add(url);
          }
        }
        if (urls.isNotEmpty) break;
      }
    }

    final unique = <String>[];
    final seen = <String>{};
    for (final url in urls) {
      if (seen.add(url)) unique.add(url);
      if (unique.length >= 6) break;
    }
    return unique;
  }

  Future<void> _openGalleryImage(String imageUrl) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            InteractiveViewer(
              child: AppNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                errorIcon: Icons.broken_image_outlined,
                errorIconColor: Colors.white70,
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ],
        ),
      ),
    );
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

  int _actionableCountByContext(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (docs.isEmpty) return 0;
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
    return _isActionableRejection(latest.data()) ? 1 : 0;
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

  String _highlightLabel(ProfissionaisRecord prof) {
    final data = prof.snapshotData;
    final homepage = data['homepage'] == true;
    if (!homepage) return 'No featured placement';
    final type = ((data['homepageType'] as String?) ?? 'normal').toLowerCase();
    final days = data['homepageDays'];
    final daysText = days == null ? '' : ' • ${days.toString()} days';
    if (type == 'banner') return 'Homepage banner$daysText';
    return 'Featured placement$daysText';
  }

  bool _paymentAttention(ProfissionaisRecord prof) =>
      prof.snapshotData['paymentAttention'] == true;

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

  Future<void> _toggleFavoriteBusiness(bool isFavorited) async {
    if (currentUserReference == null || widget.profRef == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Faça login para salvar favoritos.',
                'Please log in to save favorites.'),
          ),
        ),
      );
      return;
    }

    final favRef =
        currentUserReference!.collection('favorites').doc(widget.profRef!.id);

    try {
      if (isFavorited) {
        await favRef.delete();
      } else {
        await favRef.set({
          'type': 'business',
          'businessRef': widget.profRef,
          'profRef': widget.profRef,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao favoritar: $e')),
      );
    }
  }

  Future<void> _shareBusiness(ProfissionaisRecord prof) async {
    final parts = <String>[
      _t('Confira este serviço no meuBR:', 'Check out this service on meuBR:'),
      prof.nome,
      if (prof.local.trim().isNotEmpty) 'Local: ${prof.local}',
      if (prof.descricao.trim().isNotEmpty) prof.descricao,
      if (prof.website.trim().isNotEmpty) prof.website,
      if (prof.instagram.trim().isNotEmpty) prof.instagram,
    ];

    await SharePlus.instance.share(
      ShareParams(text: parts.join('\n')),
    );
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
      child: child,
    );
  }

  Widget _listItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    int? badgeCount,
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
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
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

  Widget _chip(
    IconData icon,
    String text, {
    bool largerText = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: FlutterFlowTheme.of(context).secondaryText,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: (largerText
                    ? FlutterFlowTheme.of(context).bodyMedium
                    : FlutterFlowTheme.of(context).bodySmall)
                .override(
              fontFamily: largerText
                  ? FlutterFlowTheme.of(context).bodyMediumFamily
                  : FlutterFlowTheme.of(context).bodySmallFamily,
              color: FlutterFlowTheme.of(context).secondaryText,
              letterSpacing: 0.0,
              useGoogleFonts: largerText
                  ? !FlutterFlowTheme.of(context).bodyMediumIsCustom
                  : !FlutterFlowTheme.of(context).bodySmallIsCustom,
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactActionsBar(ProfissionaisRecord prof) {
    bool hasValidWebsite(String rawUrl) {
      final value = rawUrl.trim();
      if (value.isEmpty) return false;
      final uri = Uri.tryParse(value);
      if (uri == null) return false;
      return (uri.scheme == 'https' || uri.scheme == 'http') &&
          (uri.host.isNotEmpty);
    }

    final actions = <Map<String, dynamic>>[];
    if (prof.telefone.trim().isNotEmpty) {
      actions.add({
        'icon': Icons.chat,
        'label': 'Chat',
        'onTap': () async => launchURL('https://wa.me/61${prof.telefone}'),
      });
    }
    if (prof.instagram.trim().isNotEmpty) {
      actions.add({
        'icon': Icons.camera_alt_outlined,
        'label': 'Instagram',
        'onTap': () async => launchURL(prof.instagram),
      });
    }
    if (hasValidWebsite(prof.website)) {
      actions.add({
        'icon': Icons.public_rounded,
        'label': _t('Site', 'Site'),
        'onTap': () async => launchURL(prof.website),
      });
    }
    if (actions.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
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
      child: Row(
        children: List.generate(actions.length * 2 - 1, (index) {
          if (index.isOdd) {
            return Container(
              width: 0.5,
              height: 42.0,
              color: const Color(0xFFE0E3E7),
            );
          }
          final item = actions[index ~/ 2];
          return Expanded(
            child: InkWell(
              onTap: () async {
                final handler = item['onTap'] as Future<void> Function();
                await handler();
              },
              borderRadius: BorderRadius.circular(10.0),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 14.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: FlutterFlowTheme.of(context).primary,
                      size: 22.0,
                    ),
                    const SizedBox(width: 10.0),
                    Text(
                      item['label'] as String,
                      style: FlutterFlowTheme.of(context).titleMedium.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).titleMediumFamily,
                            color: FlutterFlowTheme.of(context).primaryText,
                            fontSize: 15.0,
                            letterSpacing: 0.0,
                            useGoogleFonts: !FlutterFlowTheme.of(context)
                                .titleMediumIsCustom,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.profRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<ProfissionaisRecord>(
      stream: ProfissionaisRecord.getDocument(widget.profRef!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final prof = snapshot.data!;
        final galleryImages = _galleryImages(prof);
        // Keep this screen as the public business details view by default.
        // Management mode only appears if explicitly enabled in data.
        final ownerMode = !widget.publicView &&
            (currentUserReference?.id ?? '') == (prof.userref?.id ?? '') &&
            (prof.snapshotData['showManagement'] == true);

        return StreamBuilder<DocumentSnapshot>(
          stream: currentUserReference == null || widget.profRef == null
              ? const Stream.empty()
              : currentUserReference!
                  .collection('favorites')
                  .doc(widget.profRef!.id)
                  .snapshots(),
          builder: (context, favoriteSnapshot) {
            final isFavorited = favoriteSnapshot.data?.exists ?? false;

            return Scaffold(
              key: scaffoldKey,
              backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
              appBar: AppBar(
                backgroundColor:
                    FlutterFlowTheme.of(context).secondaryBackground,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back,
                      color: FlutterFlowTheme.of(context).primary),
                  onPressed: () => context.safePop(),
                ),
                title: Text(
                  'Detalhes',
                  style: FlutterFlowTheme.of(context).titleLarge.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleLargeFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleLargeIsCustom,
                      ),
                ),
                centerTitle: true,
              ),
              body: SafeArea(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    0,
                    0,
                    0,
                    140 + MediaQuery.of(context).padding.bottom,
                  ),
                  children: [
                    if (ownerMode) ...[
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color:
                              FlutterFlowTheme.of(context).secondaryBackground,
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 3.0,
                              color: Color(0x33000000),
                              offset: Offset(0.0, 1.0),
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
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        FlutterFlowTheme.of(context).alternate,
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
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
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
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodyMediumFamily,
                                              color:
                                                  FlutterFlowTheme.of(context)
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
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: _statusColor(context, prof),
                                        ),
                                      ),
                                      child: Text(
                                        _statusLabel(prof),
                                        style: FlutterFlowTheme.of(context)
                                            .bodySmall
                                            .override(
                                              fontFamily:
                                                  FlutterFlowTheme.of(context)
                                                      .bodySmallFamily,
                                              color:
                                                  _statusColor(context, prof),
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
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 0.0, 0.0, 8.0),
                        child: Text(
                          _t('Status e cobrança', 'Status and billing'),
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
                              ),
                        ),
                      ),
                      _sectionCard(
                        context: context,
                        child:
                            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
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
                                    style:
                                        FlutterFlowTheme.of(context).bodySmall,
                                  ),
                                ] else if (hasRejectedStatus) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _t(
                                      'Seu anúncio foi rejeitado. Aguardando retorno detalhado do administrador para você corrigir e reenviar.',
                                      'Your listing was rejected. Waiting for detailed admin feedback so you can fix and resubmit.',
                                    ),
                                    style:
                                        FlutterFlowTheme.of(context).bodySmall,
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text('Plano atual: ${_planLabel(prof)}'),
                                const SizedBox(height: 6),
                                Text(_billingStatusLine(prof)),
                                const SizedBox(height: 6),
                                Text(
                                    'Current placement: ${_highlightLabel(prof)}'),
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
                                        color:
                                            FlutterFlowTheme.of(context).error,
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
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .titleSmallIsCustom,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _paymentIssueMessage(prof),
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall,
                                        ),
                                        const SizedBox(height: 8),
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
                                              _t(
                                                'Atualizar pagamento',
                                                'Update payment',
                                              ),
                                              style: FlutterFlowTheme.of(
                                                      context)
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
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 0.0, 0.0, 8.0),
                        child: Text(
                          _t('Gerenciar anúncio', 'Manage listing'),
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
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
                        icon: Icons.rocket_launch_outlined,
                        label: 'Promote business',
                        onTap: () => _openAdditionalPromotion(prof),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 0.0, 0.0, 8.0),
                        child: Text(
                          'Assinatura',
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
                              ),
                        ),
                      ),
                      _listItem(
                        context: context,
                        icon: Icons.pause_circle_outline_rounded,
                        label: _t('Solicitar suspensão', 'Request pause'),
                        onTap: () async {
                          if (_showReactivateButton(prof)) {
                            context.pushNamed(
                              ReativarAnuncioWidget.routeName,
                              queryParameters: {
                                'businessRef': serializeParam(
                                  prof.reference,
                                  ParamType.DocumentReference,
                                ),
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
                        label: 'Solicitar cancelamento',
                        onTap: () => _requestCancel(prof),
                      ),
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('admin_requests')
                            .where('businessRef', isEqualTo: prof.reference)
                            .snapshots(),
                        builder: (context, rejectedSnapshot) {
                          final rejectedActionCount = rejectedSnapshot.hasData
                              ? _actionableCountByContext(
                                  rejectedSnapshot.data!.docs)
                              : 0;
                          return _listItem(
                            context: context,
                            icon: Icons.history_rounded,
                            label:
                                _t('Acompanhar solicitações', 'Track requests'),
                            badgeCount: rejectedActionCount > 0
                                ? rejectedActionCount
                                : null,
                            onTap: () => context
                                .pushNamed(MinhasSolicitacoesWidget.routeName),
                          );
                        },
                      ),
                    ] else ...[
                      Container(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            BusinessBannerFrame(
                              imageProvider: NetworkImage(
                                valueOrDefault<String>(
                                  _businessBannerImageUrl(prof),
                                  'https://picsum.photos/600',
                                ),
                              ),
                              offsetX: _businessBannerOffsetX(prof),
                              offsetY: _businessBannerOffsetY(prof),
                              scale: _businessBannerScale(prof),
                              height: 260,
                              backgroundColor: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  16.0, 8.0, 16.0, 16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Wrap(
                                      alignment: WrapAlignment.end,
                                      spacing: 10.0,
                                      runSpacing: 4.0,
                                      children: [
                                        InkWell(
                                          onTap: () async {
                                            await _toggleFavoriteBusiness(
                                                isFavorited);
                                          },
                                          child: Icon(
                                            isFavorited
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            size: 18.0,
                                            color: isFavorited
                                                ? Colors.red
                                                : FlutterFlowTheme.of(context)
                                                    .primary,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            await _shareBusiness(prof);
                                          },
                                          child: Icon(
                                            Icons.share_outlined,
                                            size: 18.0,
                                            color: FlutterFlowTheme.of(context)
                                                .primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    prof.nome,
                                    textAlign: TextAlign.center,
                                    style: FlutterFlowTheme.of(context)
                                        .headlineSmall
                                        .override(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      if (prof.online)
                                        _chip(Icons.language, 'Online')
                                      else
                                        _chip(Icons.place_outlined,
                                            _locationPillText(prof),
                                            largerText: true),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (prof.telefone.trim().isNotEmpty ||
                          prof.instagram.trim().isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: _contactActionsBar(prof),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: _sectionCard(
                          context: context,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sobre',
                                style: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .titleSmallFamily,
                                      fontWeight: FontWeight.w700,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleSmallIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              ExpandableDescriptionText(
                                text: prof.descricao,
                                seeMoreText: _t('Ler mais', 'See more'),
                                seeLessText: _t('Ler menos', 'See less'),
                                textAlign: TextAlign.justify,
                                style: FlutterFlowTheme.of(context)
                                    .bodyMedium
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodyMediumFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .primaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodyMediumIsCustom,
                                    ),
                              ),
                              if (!prof.online) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _t('Endereço', 'Address'),
                                  style: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .titleSmallFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .titleSmallIsCustom,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                SelectableText(
                                  _businessFullAddress(prof).isNotEmpty
                                      ? _businessFullAddress(prof)
                                      : _t('Endereço não informado.',
                                          'Address not informed.'),
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        fontWeight: FontWeight.normal,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: InkWell(
                                    onTap: () async {
                                      await launchMap(
                                        location: prof.locLatlng,
                                        title: '',
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.location_pin,
                                          size: 18.0,
                                          color: FlutterFlowTheme.of(context)
                                              .primaryText,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Ver no mapa',
                                          style: FlutterFlowTheme.of(context)
                                              .bodyMedium
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyMediumFamily,
                                                color:
                                                    FlutterFlowTheme.of(context)
                                                        .primaryText,
                                                fontWeight: FontWeight.normal,
                                                decoration:
                                                    TextDecoration.underline,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .bodyMediumIsCustom,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              if (_businessHoursText(prof).isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _t('Horário de funcionamento',
                                      'Opening hours'),
                                  style: FlutterFlowTheme.of(context)
                                      .titleSmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .titleSmallFamily,
                                        fontWeight: FontWeight.w700,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .titleSmallIsCustom,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _businessHoursText(prof),
                                  style:
                                      FlutterFlowTheme.of(context).bodyMedium,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (galleryImages.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18.0,
                                ),
                                child: Text(
                                  'Galeria',
                                  style: FlutterFlowTheme.of(context)
                                      .titleMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .titleMediumFamily,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.w700,
                                        color: FlutterFlowTheme.of(context)
                                            .primaryText,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .titleMediumIsCustom,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18.0,
                                ),
                                child: SizedBox(
                                  height: 124,
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final itemWidth =
                                          (constraints.maxWidth - 16) / 2.5;
                                      return ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        physics: const BouncingScrollPhysics(),
                                        itemCount: galleryImages.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(width: 8),
                                        itemBuilder: (context, index) {
                                          final imageUrl = galleryImages[index];
                                          return SizedBox(
                                            width: itemWidth,
                                            child: InkWell(
                                              onTap: () =>
                                                  _openGalleryImage(imageUrl),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Image.network(
                                                  imageUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      Container(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primaryBackground,
                                                    child: Icon(
                                                      Icons
                                                          .broken_image_outlined,
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .secondaryText,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      UpdatesSectionWidget(
                        sectionTitle:
                            _t('🔥 Últimas Novidades', '🔥 Latest Updates'),
                        businessRef: prof.reference,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
