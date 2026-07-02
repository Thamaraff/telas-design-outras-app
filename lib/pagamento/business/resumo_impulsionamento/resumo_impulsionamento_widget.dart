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
import '/utils/business_plan_utils.dart';
import '/utils/region_utils.dart';
import 'package:flutter/material.dart';

class ResumoImpulsionamentoWidget extends StatefulWidget {
  const ResumoImpulsionamentoWidget({
    super.key,
    required this.businessRef,
    required this.homepageType,
    required this.homepageDays,
    this.uploadedPromoImage,
    this.creativeOffsetX,
    this.creativeOffsetY,
    this.creativeScale,
  });

  final DocumentReference? businessRef;
  final String? homepageType;
  final int? homepageDays;
  final String? uploadedPromoImage;
  final double? creativeOffsetX;
  final double? creativeOffsetY;
  final double? creativeScale;

  static String routeName = 'resumoImpulsionamento';
  static String routePath = '/resumoImpulsionamento';

  @override
  State<ResumoImpulsionamentoWidget> createState() =>
      _ResumoImpulsionamentoWidgetState();
}

class _ResumoImpulsionamentoWidgetState
    extends State<ResumoImpulsionamentoWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isPaying = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _businessPlanType(ProfissionaisRecord business) {
    final raw = (business.snapshotData['planType'] ?? '').toString();
    return normalizeBusinessPlanType(raw);
  }

  int _priceCents({
    required String? planType,
    required String type,
    required int days,
  }) {
    return businessHighlightPriceCents(
      planType: planType,
      type: type,
      days: days,
    );
  }

  Map<String, dynamic> _highlightCoverageFromBusiness(
    ProfissionaisRecord business,
  ) {
    final data = business.snapshotData;
    final planType = _businessPlanType(business);
    final region = normalizeRegionSlug((data['region'] ?? '').toString());
    final country = normalizeCountrySlug(
      (data['country'] ?? countrySlugFromRegion(region)).toString(),
    );
    final countries = normalizeCountrySlugList(data['countries']);
    final regions = normalizeRegionSlugList(data['regions']);
    final effectiveRegions = effectiveRegionSlugsFromData(
      data,
      fallbackRegion: region,
    );

    return <String, dynamic>{
      'planType': planType,
      'businessType': (data['businessType'] ?? '').toString().trim(),
      'coverageType': (data['coverageType'] ?? '').toString().trim(),
      'country': country,
      'countries': countries.isNotEmpty ? countries : [country],
      'regions': regions.isNotEmpty ? regions : effectiveRegions,
      'effectiveRegions':
          effectiveRegions.isNotEmpty ? effectiveRegions : [region],
      'basePrice': (data['basePrice'] ?? '').toString().trim(),
      'region': region,
      'regionLabel': regionLabelFromSlug(region),
    };
  }

  String _typeLabel(String type) => type == 'banner'
      ? _t('Banner promocional na página principal 🔥', 'Home page banner 🔥')
      : _t('Divulgação na página principal', 'Home page promotion');

  String _formatAudFromCents(int cents) =>
      'AUD \$${(cents / 100).toStringAsFixed(2)}';

  String _requestTypeFromHomepageType(String type) =>
      type == 'banner' ? 'highlight_banner' : 'highlight_normal';

  String _highlightCoverageSummary(Map<String, dynamic> coverage) {
    return businessCoverageSummaryFromData(
      {
        'planType': (coverage['planType'] ?? '').toString(),
        'coverageType': (coverage['coverageType'] ?? '').toString(),
        'country': (coverage['country'] ?? '').toString(),
        'countries': coverage['countries'] ?? const <String>[],
        'region': (coverage['region'] ?? '').toString(),
        'regions': coverage['regions'] ?? const <String>[],
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
  }

  bool _shouldPreferNativeStoreBilling(
    String? planType,
    String type,
    int days,
  ) {
    final offering = BillingCatalog.homepageHighlightOfferingFor(
      type: type,
      days: days,
      wideCoverage: isWideCoverageBusinessPlan(planType),
    );
    if (offering == null) {
      return false;
    }
    return BillingService.shouldPreferNativeStoreBilling(offering);
  }

  BillingOffering? _offeringFor(String? planType, String type, int days) {
    return BillingCatalog.homepageHighlightOfferingFor(
      type: type,
      days: days,
      wideCoverage: isWideCoverageBusinessPlan(planType),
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

  Future<void> _payAndSave(
      ProfissionaisRecord business, String type, int days) async {
    if (_isPaying) return;
    final canProceed = await ensureEmailVerifiedOrShowDialog(context);
    if (!canProceed) return;
    final planType = _businessPlanType(business);
    final coverage = _highlightCoverageFromBusiness(business);
    final totalCents = _priceCents(
      planType: planType,
      type: type,
      days: days,
    );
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
    if (totalCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Seleção inválida para pagamento.',
                'Invalid payment selection.'),
          ),
        ),
      );
      return;
    }

    safeSetState(() => _isPaying = true);
    try {
      final preferNativeStore =
          _shouldPreferNativeStoreBilling(planType, type, days);
      final nativeOffering = _offeringFor(planType, type, days);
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
        preferNativeStoreBilling: preferNativeStore && nativeOffering != null,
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

      await business.reference.update({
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
      final overallCoverageType =
          (coverage['coverageType'] ?? '').toString().trim().toLowerCase();
      final overallCountry = (coverage['country'] ?? '').toString().trim();
      final overallCountries = normalizeCountrySlugList(coverage['countries']);
      final overallRegions = normalizeRegionSlugList(coverage['regions']);
      final effectiveRegions = normalizeRegionSlugList(
        coverage['effectiveRegions'],
      );
      final regionSlug = (coverage['region'] ?? '').toString();
      final fallbackRegions =
          effectiveRegions.isNotEmpty ? effectiveRegions : [regionSlug];
      final requestRegions = fallbackRegions.isNotEmpty
          ? fallbackRegions
          : [normalizeRegionSlug(regionSlug)];
      final isRegionalizedRequest = requestRegions.length > 1;
      final requestGroupId = isRegionalizedRequest
          ? FirebaseFirestore.instance.collection('admin_requests').doc().id
          : '';
      final coverageSummary = _highlightCoverageSummary(coverage);
      final commonPaymentFields = _approvalPaymentFields(
        amountCents: totalCents,
        title: title,
        capturedPayment: paymentResult,
      );
      final adminRequests =
          FirebaseFirestore.instance.collection('admin_requests');
      final batch = FirebaseFirestore.instance.batch();

      for (final region in requestRegions) {
        final normalizedRegion = normalizeRegionSlug(region);
        final requestRef = adminRequests.doc();
        batch.set(requestRef, {
          'type': requestType,
          'businessRef': business.reference,
          'userRef': currentUserReference ?? business.userref,
          'region': normalizedRegion,
          'regionLabel': regionLabelFromSlug(normalizedRegion),
          'planType': planType,
          'businessType': (coverage['businessType'] ?? '').toString(),
          'coverageType':
              isRegionalizedRequest ? 'region' : overallCoverageType,
          'country': overallCountry,
          'countries': overallCountries,
          'regions': isRegionalizedRequest
              ? [normalizedRegion]
              : (overallRegions.isNotEmpty
                  ? overallRegions
                  : [normalizedRegion]),
          'effectiveRegions': [normalizedRegion],
          'basePrice': (coverage['basePrice'] ?? '').toString(),
          ...commonPaymentFields,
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
          'homepageType': type,
          'highlightDays': days,
          'homepageDays': days,
          'targetName': business.nome,
          'requestGroupId': requestGroupId.isEmpty ? null : requestGroupId,
          'requestGroupRegionCount': requestRegions.length,
          'isRegionalizedRequest': isRegionalizedRequest,
          'details': {
            'source': 'resumo_impulsionamento',
            'coverageSummary': coverageSummary,
            'coverageType': overallCoverageType,
            'country': overallCountry,
            'countries': overallCountries,
            'regions':
                overallRegions.isNotEmpty ? overallRegions : requestRegions,
            'effectiveRegions': requestRegions,
            'requestGroupRegions': requestRegions,
            'requestGroupRegionCount': requestRegions.length,
            'isRegionalizedRequest': isRegionalizedRequest,
          },
          if (type == 'banner') 'creativeOffsetX': creativeOffsetX,
          if (type == 'banner') 'creativeOffsetY': creativeOffsetY,
          if (type == 'banner') 'creativeScale': creativeScale,
          if (type == 'banner') 'creativeMode': 'uploaded_banner_image',
          if (type == 'banner') 'creativeImageUrl': uploadedPromoImage,
          if (type == 'banner') 'uploadedPromoImage': uploadedPromoImage,
          'seenByAdmin': false,
        });
      }

      await batch.commit();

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
          GerenciarAnuncioBusinessWidget.routeName,
          queryParameters: {
            'businessRef':
                serializeParam(business.reference, ParamType.DocumentReference),
          }.withoutNulls,
        );
      }
    } catch (e, st) {
      appLog(_t(
          'Erro no fluxo de impulsionamento: $e', 'Promotion flow error: $e'));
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
      if (mounted) {
        safeSetState(() => _isPaying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = (widget.homepageType ?? '').trim().toLowerCase();
    final days = widget.homepageDays ?? 0;

    if (widget.businessRef == null ||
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
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<ProfissionaisRecord>(
      stream: ProfissionaisRecord.getDocument(widget.businessRef!),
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

        final business = snapshot.data!;
        final planType = _businessPlanType(business);
        final coverageSummary =
            _highlightCoverageSummary(_highlightCoverageFromBusiness(business));
        final totalCents = _priceCents(
          planType: planType,
          type: type,
          days: days,
        );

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
                      _row(_t('Nome', 'Name'), business.nome),
                      const SizedBox(height: 8.0),
                      _row(_t('Categoria', 'Category'), business.categoria),
                      const SizedBox(height: 8.0),
                      _row(
                        _t('Plano', 'Plan'),
                        businessPlanTitle(
                          planType,
                          english: !FFLocalizations.of(context)
                              .languageCode
                              .toLowerCase()
                              .startsWith('pt'),
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      _row(_t('Cobertura', 'Coverage'), coverageSummary),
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
                      : () async => _payAndSave(business, type, days),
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
