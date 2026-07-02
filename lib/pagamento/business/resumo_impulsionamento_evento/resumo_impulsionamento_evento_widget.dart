import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/billing/billing_catalog.dart';
import '/backend/billing/billing_models.dart';
import '/backend/billing/billing_service.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import '/utils/region_utils.dart';
import 'package:flutter/material.dart';

class ResumoImpulsionamentoEventoWidget extends StatefulWidget {
  const ResumoImpulsionamentoEventoWidget({
    super.key,
    required this.eventRef,
    required this.homepageType,
    required this.homepageDays,
    this.uploadedPromoImage,
    this.creativeOffsetX,
    this.creativeOffsetY,
    this.creativeScale,
  });

  final DocumentReference? eventRef;
  final String? homepageType;
  final int? homepageDays;
  final String? uploadedPromoImage;
  final double? creativeOffsetX;
  final double? creativeOffsetY;
  final double? creativeScale;

  static String routeName = 'resumoImpulsionamentoEvento';
  static String routePath = '/resumoImpulsionamentoEvento';

  @override
  State<ResumoImpulsionamentoEventoWidget> createState() =>
      _ResumoImpulsionamentoEventoWidgetState();
}

class _ResumoImpulsionamentoEventoWidgetState
    extends State<ResumoImpulsionamentoEventoWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isPaying = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  int _priceCents(String type, int days) {
    if (type == 'banner') {
      if (days == 4) return 1299;
      if (days == 7) return 1999;
      return 0;
    }
    if (days == 4) return 499;
    if (days == 7) return 899;
    return 0;
  }

  String _typeLabel(String type) => type == 'banner'
      ? _t('Banner promocional na página principal 🔥', 'Home page banner 🔥')
      : _t('Divulgação na página principal', 'Home page promotion');
  String _formatAudFromCents(int cents) =>
      'AUD \$${(cents / 100).toStringAsFixed(2)}';
  String _requestTypeFromHomepageType(String type) =>
      type == 'banner' ? 'highlight_banner' : 'highlight_normal';

  bool _shouldPreferNativeStoreBilling(String type, int days) {
    final offering = BillingCatalog.homepageHighlightOfferingFor(
      type: type,
      days: days,
    );
    if (offering == null) {
      return false;
    }
    return BillingService.shouldPreferNativeStoreBilling(offering);
  }

  BillingOffering? _offeringFor(String type, int days) {
    return BillingCatalog.homepageHighlightOfferingFor(
      type: type,
      days: days,
    );
  }

  Map<String, dynamic> _approvalPaymentFields({
    required int amountCents,
    required String title,
    bool includeRequestStatus = true,
    String? customerId,
    String? setupIntentId,
    BillingPaymentResponse? capturedPayment,
  }) {
    final providerValue = capturedPayment?.provider.storageValue ?? 'stripe';
    final paymentId = (capturedPayment?.paymentId ?? '').trim();
    final productId = (capturedPayment?.productId ?? '').trim();
    final hasCapturedPayment =
        capturedPayment?.paymentCaptured == true && paymentId.isNotEmpty;

    return <String, dynamic>{
      if (includeRequestStatus)
        'status': hasCapturedPayment ? 'pending' : 'awaiting_approval',
      'approvalPaymentMode': 'one_time',
      'approvalPaymentStatus':
          hasCapturedPayment ? 'paid_pending_approval' : 'awaiting_approval',
      'approvalPaymentProvider': providerValue,
      'approvalPaymentCaptured': hasCapturedPayment,
      if ((customerId ?? '').trim().isNotEmpty)
        'approvalStripeCustomerId': customerId!.trim(),
      if ((setupIntentId ?? '').trim().isNotEmpty)
        'approvalSetupIntentId': setupIntentId!.trim(),
      'approvalCurrency': 'AUD',
      'approvalAmountCents': amountCents,
      'approvalDescription': title,
      if (paymentId.isNotEmpty) 'paymentId': paymentId,
      if (productId.isNotEmpty) 'approvalStoreProductId': productId,
      if (hasCapturedPayment)
        'approvalPaymentCapturedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<void> _payAndSave(EventosRecord evento, String type, int days) async {
    if (_isPaying) return;
    final canProceed = await ensureEmailVerifiedOrShowDialog(context);
    if (!canProceed) return;
    final totalCents = _priceCents(type, days);
    final uploadedPromoImage = (widget.uploadedPromoImage ?? '').trim();
    final creativeOffsetX = widget.creativeOffsetX ?? 0.0;
    final creativeOffsetY = widget.creativeOffsetY ?? 0.0;
    final creativeScale = widget.creativeScale ?? 1.0;
    if (type == 'banner' && uploadedPromoImage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Envie uma imagem para o banner antes de continuar.',
              'Upload a banner image before continuing.',
            ),
          ),
        ),
      );
      return;
    }
    if (totalCents <= 0) return;

    safeSetState(() => _isPaying = true);
    try {
      final preferNativeStore = _shouldPreferNativeStoreBilling(type, days);
      final nativeOffering = _offeringFor(type, days);
      final paymentResult = await BillingService.processOneTimePayment(
        context,
        amount: totalCents / 100,
        currency: 'AUD',
        customerEmail: currentUserEmail,
        customerName: currentUserDisplayName,
        description: _typeLabel(type),
        allowApplePay: isiOS,
        allowGooglePay: isAndroid,
        nativeStoreOffering: nativeOffering,
        preferNativeStoreBilling:
            preferNativeStore && nativeOffering != null,
      );
      if (!mounted) return;
      if (paymentResult.paymentId == null || !paymentResult.paymentCaptured) {
        final message = (paymentResult.errorMessage ?? '').trim();
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
        return;
      }
      await evento.reference.update({
        'homepageRequested': true,
        'homepage': false,
        'homepageType': type,
        'homepageDays': days,
        'homepageStatus': 'pending',
        'homepageStartDate': null,
        'homepageEndDate': null,
        'homepageApproved': false,
        'highlightStatus': 'pending',
        ..._approvalPaymentFields(
          amountCents: totalCents,
          title: type == 'banner'
              ? 'Home page banner promotion request'
              : 'Home page promotion request',
          includeRequestStatus: false,
          capturedPayment: paymentResult,
        ),
        if (type == 'banner') 'creativeOffsetX': creativeOffsetX,
        if (type == 'banner') 'creativeOffsetY': creativeOffsetY,
        if (type == 'banner') 'creativeScale': creativeScale,
        if (type == 'banner') 'creativeMode': 'uploaded_banner_image',
        if (type == 'banner') 'creativeImageUrl': uploadedPromoImage,
        if (type == 'banner') 'uploadedPromoImage': uploadedPromoImage,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final requestType = _requestTypeFromHomepageType(type);
      final title = type == 'banner'
          ? 'Home page banner promotion request'
          : 'Home page promotion request';
      final regionSlug =
          normalizeRegionSlug((evento.snapshotData['region'] ?? '').toString());
      final regionLabel = regionLabelFromSlug(regionSlug);

      await FirebaseFirestore.instance.collection('admin_requests').add({
        'type': requestType,
        'eventRef': evento.reference,
        'userRef': currentUserReference ?? evento.userRef,
        'region': regionSlug,
        'regionLabel': regionLabel,
        ..._approvalPaymentFields(
          amountCents: totalCents,
          title: title,
          capturedPayment: paymentResult,
        ),
        'title': title,
        'subtitle':
            'Request received. Payment is confirmed and the placement will be scheduled after approval.',
        'days': days,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'adminMessage': null,
        'reviewedAt': null,
        'reviewedBy': null,
        'requiresResubmission': false,
        'startDate': null,
        'endDate': null,
        'highlightType': type,
        'highlightDays': days,
        if (type == 'banner') 'creativeOffsetX': creativeOffsetX,
        if (type == 'banner') 'creativeOffsetY': creativeOffsetY,
        if (type == 'banner') 'creativeScale': creativeScale,
        if (type == 'banner') 'creativeMode': 'uploaded_banner_image',
        if (type == 'banner') 'creativeImageUrl': uploadedPromoImage,
        if (type == 'banner') 'uploadedPromoImage': uploadedPromoImage,
        'seenByAdmin': false,
      });

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            _t('Solicitação enviada', 'Request sent'),
          ),
          content: Text(
            _t(
              'Seu pagamento foi confirmado e a solicitação foi enviada para aprovação.',
              'Your payment was confirmed and the request was sent for approval.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                _t('Continuar', 'Continue'),
              ),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (confirmed == true) {
        context.goNamed(
          GerenciarAnuncioEventoWidget.routeName,
          queryParameters: {
            'eventRef':
                serializeParam(evento.reference, ParamType.DocumentReference),
          }.withoutNulls,
        );
      }
    } catch (e, st) {
      appLog(
        _t(
          'Erro no fluxo de impulsionamento evento: $e',
          'Event promotion flow error: $e',
        ),
      );
      appLogStack(st);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Erro no pagamento: $e', 'Payment error: $e'),
          ),
        ),
      );
    } finally {
      if (mounted) safeSetState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = (widget.homepageType ?? '').trim().toLowerCase();
    final days = widget.homepageDays ?? 0;

    if (widget.eventRef == null ||
        (type != 'normal' && type != 'banner') ||
        (days != 4 && days != 7)) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          leading: IconButton(
            onPressed: () => context.safePop(),
            icon: Icon(Icons.arrow_back_rounded,
                color: FlutterFlowTheme.of(context).primary),
          ),
          title: Text(
            _t('Resumo da Compra', 'Purchase summary'),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Text(
              _t('Dados de impulsionamento inválidos.',
                  'Invalid promotion data.'),
              style: FlutterFlowTheme.of(context).bodyMedium),
        ),
      );
    }

    final totalCents = _priceCents(type, days);

    return StreamBuilder<EventosRecord>(
      stream: EventosRecord.getDocument(widget.eventRef!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            body: Center(
              child: SizedBox(
                width: 42.0,
                height: 42.0,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    FlutterFlowTheme.of(context).primary,
                  ),
                ),
              ),
            ),
          );
        }
        final evento = snapshot.data!;
        return Scaffold(
          key: scaffoldKey,
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          appBar: AppBar(
            backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
            leading: IconButton(
              onPressed: () => context.safePop(),
              icon: Icon(Icons.arrow_back_rounded,
                  color: FlutterFlowTheme.of(context).primary),
            ),
            title: Text(
              _t('Resumo da Compra', 'Purchase summary'),
              style: FlutterFlowTheme.of(context).titleLarge.override(
                    fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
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
              padding: EdgeInsets.fromLTRB(
                16.0,
                16.0,
                16.0,
                120.0 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                _block(
                  title: _t('Seu anúncio', 'Your ad'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row(_t('Nome', 'Name'), evento.nome),
                      const SizedBox(height: 8.0),
                      _row(_t('Categoria', 'Category'), evento.categorias),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                _block(
                  title:
                      _t('Impulsionamento selecionado', 'Selected promotion'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row(_t('Tipo', 'Type'), _typeLabel(type)),
                      const SizedBox(height: 8.0),
                      _row(_t('Duração', 'Duration'),
                          '$days ${_t('dias', 'days')}'),
                      const SizedBox(height: 8.0),
                      _row(_t('Preço', 'Price'),
                          _formatAudFromCents(totalCents)),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: AppCardStyles.highlightedCard(
                    context,
                    color: const Color(0xFFFFF3E0),
                  ).copyWith(
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(
                      color: const Color(0xFFE58A00),
                      width: 0.7,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _t('Total', 'Total'),
                          style: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleMediumFamily,
                                color: const Color(0xFF8A4B00),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleMediumIsCustom,
                              ),
                        ),
                      ),
                      Text(
                        _formatAudFromCents(totalCents),
                        style:
                            FlutterFlowTheme.of(context).headlineSmall.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .headlineSmallFamily,
                                  color: const Color(0xFF8A4B00),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .headlineSmallIsCustom,
                                ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18.0),
                FFButtonWidget(
                  onPressed: _isPaying
                      ? null
                      : () async => _payAndSave(evento, type, days),
                  text: _isPaying
                      ? _t('Processando...', 'Processing...')
                      : _t('Continuar para pagamento', 'Continue to payment'),
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 50.0,
                    color: FlutterFlowTheme.of(context).primary,
                    textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleSmallFamily,
                          color: Colors.white,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleSmallIsCustom,
                        ),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _block({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: AppCardStyles.highlightedCard(context).copyWith(
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppCardStyles.cardTitleStyle(context).override(
              fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
              color: FlutterFlowTheme.of(context).primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).titleMediumIsCustom,
            ),
          ),
          const SizedBox(height: 10.0),
          child,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 90.0,
          child: Text(
            '$label:',
            style: AppCardStyles.cardLabelStyle(context).override(
              fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
              letterSpacing: 0.0,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.trim().isEmpty ? '-' : value,
            style: AppCardStyles.cardBodyStyle(context).override(
              fontFamily: FlutterFlowTheme.of(context).bodyLargeFamily,
              fontSize: FlutterFlowTheme.of(context).bodyLarge.fontSize,
              fontWeight: FlutterFlowTheme.of(context).bodyLarge.fontWeight,
              letterSpacing:
                  FlutterFlowTheme.of(context).bodyLarge.letterSpacing,
              useGoogleFonts: !FlutterFlowTheme.of(context).bodyLargeIsCustom,
            ),
          ),
        ),
      ],
    );
  }
}
