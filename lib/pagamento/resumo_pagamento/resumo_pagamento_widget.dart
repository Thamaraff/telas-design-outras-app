import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/billing/billing_catalog.dart';
import '/backend/billing/billing_models.dart';
import '/backend/billing/billing_service.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/pagamento/business/termosde_servicos/termosde_servicos_widget.dart';
import '/utils/event_publication_promo_utils.dart';
import '/utils/business_plan_utils.dart';
import '/utils/business_category_utils.dart';
import '/utils/region_utils.dart';
import '/index.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'resumo_pagamento_model.dart';
export 'resumo_pagamento_model.dart';

class ResumoPagamentoWidget extends StatefulWidget {
  const ResumoPagamentoWidget({super.key});

  static String routeName = 'resumoPagamento';
  static String routePath = '/resumoPagamento';

  @override
  State<ResumoPagamentoWidget> createState() => _ResumoPagamentoWidgetState();
}

class _ResumoPagamentoWidgetState extends State<ResumoPagamentoWidget> {
  late ResumoPagamentoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isPaying = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  Widget _buildLegalLinksCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.0),
      decoration: AppCardStyles.highlightedCard(
        context,
        color: FlutterFlowTheme.of(context).primaryBackground,
      ),
      child: RichText(
        textAlign: TextAlign.center,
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
              text: _t(
                'Ao continuar, você concorda com os ',
                'By continuing, you agree to the ',
              ),
            ),
            TextSpan(
              text: _t('Termos de Serviço', 'Terms of Service'),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    letterSpacing: 0.0,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TermosdeServicosWidget(),
                    ),
                  );
                },
            ),
            TextSpan(
              text: _t(' e a ', ' and the '),
            ),
            TextSpan(
              text: _t('Política de Privacidade', 'Privacy Policy'),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: FlutterFlowTheme.of(context).primary,
                    letterSpacing: 0.0,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PoliticadeprivacidadeWidget(),
                    ),
                  );
                },
            ),
            const TextSpan(text: '.'),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ResumoPagamentoModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  double _parseMoney(String raw) {
    final sanitized =
        raw.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.');
    return double.tryParse(sanitized) ?? 0.0;
  }

  String _formatAud(double value) {
    return 'AUD \$${value.toStringAsFixed(2)}';
  }

  String _formatAudFromCents(int cents) {
    return _formatAud(cents / 100.0);
  }

  BillingApplePayFutureChargeConfig? _approvalApplePayConfig({
    required bool isBusiness,
    required bool isEvent,
    required String? planType,
    required int publicationCents,
    required int homepageCents,
    required String homepageLabel,
    required DateTime? businessFirstBillingDate,
    bool includePublication = true,
    bool includeHomepage = true,
    bool includeBusinessSubscription = true,
  }) {
    final items = <BillingApplePayFutureChargeItem>[];

    if (includePublication && publicationCents > 0) {
      items.add(
        BillingApplePayFutureChargeItem(
          label: isEvent
              ? _t('Publicação do evento', 'Event publication')
              : _t('Publicação', 'Publication'),
          amount: publicationCents / 100.0,
        ),
      );
    }

    if (includeHomepage && homepageCents > 0) {
      items.add(
        BillingApplePayFutureChargeItem(
          label: homepageLabel,
          amount: homepageCents / 100.0,
        ),
      );
    }

    if (isBusiness && includeBusinessSubscription) {
      items.add(
        BillingApplePayFutureChargeItem(
          label: _t(
            'Assinatura mensal ${businessPlanTitle(planType)}',
            'Monthly subscription ${businessPlanTitle(planType, english: true)}',
          ),
          amount: businessPlanPriceAud(planType),
          kind: BillingApplePayFutureChargeItemKind.monthlyRecurring,
          startDate: businessFirstBillingDate,
        ),
      );

      return BillingApplePayFutureChargeConfig(
        items: items,
        requestType: BillingApplePayFutureChargeRequestType.recurring,
        requestDescription: _t('Assinatura do meuBR', 'meuBR subscription'),
      );
    }

    if (items.isEmpty) return null;

    return BillingApplePayFutureChargeConfig(
      items: items,
    );
  }

  BillingOffering _businessSubscriptionOffering(String? planType) {
    final normalizedPlanType = normalizeBusinessPlanType(planType);
    if (normalizedPlanType == kBusinessPlanOnlineNational) {
      return BillingOffering.businessMonthlySubscriptionNational;
    }
    if (normalizedPlanType == kBusinessPlanOnlineInternational) {
      return BillingOffering.businessMonthlySubscriptionInternational;
    }
    return BillingOffering.businessMonthlySubscriptionLocal;
  }

  BillingOffering? _homepageHighlightOffering({
    required String? businessPlanType,
    required String? homepageType,
    required int? homepageDays,
  }) {
    if (homepageType == null || homepageDays == null) return null;
    return BillingCatalog.homepageHighlightOfferingFor(
      type: homepageType,
      days: homepageDays,
      wideCoverage: isWideCoverageBusinessPlan(businessPlanType),
    );
  }

  DateTime _addMonths(DateTime from, int monthsToAdd) {
    final targetMonth = from.month + monthsToAdd;
    final year = from.year + ((targetMonth - 1) ~/ 12);
    final month = ((targetMonth - 1) % 12) + 1;
    final lastDayOfTargetMonth = DateTime(year, month + 1, 0).day;
    final day =
        from.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : from.day;
    return DateTime(
      year,
      month,
      day,
      from.hour,
      from.minute,
      from.second,
      from.millisecond,
      from.microsecond,
    );
  }

  int _homepageAddonCents({
    required bool homepage,
    required String? businessPlanType,
    required String? homepageType,
    required int? homepageDays,
  }) {
    if (!homepage || homepageDays == null) return 0;
    return businessHighlightPriceCents(
      planType: businessPlanType,
      type: homepageType ?? 'normal',
      days: homepageDays,
    );
  }

  int calculateTotalAmount({
    required bool isEvent,
    required bool isBusiness,
    required String? businessPlanType,
    required bool isFree,
    required int eventTrialMonths,
    required bool homepage,
    required String? homepageType,
    required int? homepageDays,
  }) {
    final baseCents = isFree
        ? 0
        : isEvent
            ? (eventTrialMonths > 0 ? 0 : 1999)
            : isBusiness
                ? 0
                : 0;
    final addonCents = _homepageAddonCents(
      homepage: homepage,
      businessPlanType: businessPlanType,
      homepageType: homepageType,
      homepageDays: homepageDays,
    );
    return baseCents + addonCents;
  }

  DateTime? _dateFromMs(dynamic value) {
    if (value == null) return null;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is double)
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    if (value is String) {
      final asInt = int.tryParse(value);
      if (asInt != null) return DateTime.fromMillisecondsSinceEpoch(asInt);
      return DateTime.tryParse(value);
    }
    return null;
  }

  DateTime _businessFirstBillingDateEstimate(Map<String, String> params) {
    final fromNextBilling = _dateFromMs(params['nextBillingDate']);
    if (fromNextBilling != null) return fromNextBilling;
    final fromTrialEnd = _dateFromMs(params['trialEndDate']);
    if (fromTrialEnd != null) return fromTrialEnd;
    return _addMonths(DateTime.now(), 3);
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final twelve =
        RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
            .firstMatch(value);
    if (twelve != null) {
      final hourRaw = int.tryParse(twelve.group(1)!);
      final minute = int.tryParse(twelve.group(2)!);
      final suffix = (twelve.group(3) ?? '').toUpperCase();
      if (hourRaw == null || minute == null) return null;
      if (hourRaw < 1 || hourRaw > 12 || minute < 0 || minute > 59) return null;
      var hour = hourRaw % 12;
      if (suffix == 'PM') hour += 12;
      return TimeOfDay(hour: hour, minute: minute);
    }

    final twentyFour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value);
    if (twentyFour != null) {
      final hour = int.tryParse(twentyFour.group(1)!);
      final minute = int.tryParse(twentyFour.group(2)!);
      if (hour == null || minute == null) return null;
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  DateTime? _parseLegacyDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    final direct = DateTime.tryParse(value);
    if (direct != null) return direct;
    final ddMMyyyy = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(value);
    if (ddMMyyyy != null) {
      return DateTime(
        int.parse(ddMMyyyy.group(3)!),
        int.parse(ddMMyyyy.group(2)!),
        int.parse(ddMMyyyy.group(1)!),
      );
    }
    return null;
  }

  DateTime? _eventStartFromParams(Map<String, String> params) {
    final startIso = (params['startDateTime'] ?? '').trim();
    final parsedIso = DateTime.tryParse(startIso);
    if (parsedIso != null) return parsedIso;

    final date = _parseLegacyDate(params['data'] ?? '');
    final time = _parseTimeOfDay(params['horario'] ?? '');
    if (date == null) return null;
    if (time == null) return DateTime(date.year, date.month, date.day, 9, 0);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  DateTime? _eventEndFromParams(Map<String, String> params, DateTime start) {
    final endIso = (params['endDateTime'] ?? '').trim();
    final parsedIso = DateTime.tryParse(endIso);
    if (parsedIso != null && parsedIso.isAfter(start)) return parsedIso;

    final endDate = _parseLegacyDate(params['endData'] ?? '') ?? start;
    final endTime = _parseTimeOfDay(params['endHorario'] ?? '');
    if (endTime != null) {
      final candidate = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
        endTime.hour,
        endTime.minute,
      );
      if (candidate.isAfter(start)) return candidate;
    }

    return start.add(const Duration(hours: 1));
  }

  List<String> _parseGalleryImagesParam(String? raw) {
    final safeRaw = (raw ?? '').trim();
    if (safeRaw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(safeRaw);
      if (decoded is List) {
        return decoded
            .map((e) => (e ?? '').toString().trim())
            .where((e) => e.startsWith('http'))
            .take(6)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<Map<String, dynamic>> _createBusinessSubscription({
    required String customerEmail,
    required String customerName,
    required String planType,
    String? businessRefPath,
    String? setupIntentId,
    String? stripeCustomerId,
  }) async {
    final payload = <String, dynamic>{
      'email': customerEmail,
      'name': customerName,
      'businessRefPath': businessRefPath ?? '',
      'trialMonths': 3,
      'isProd': stripeIsProdMode(),
      'setupIntentId': setupIntentId ?? '',
      'stripeCustomerId': stripeCustomerId ?? '',
      'planType': normalizeBusinessPlanType(planType),
    };
    final v2 = await makeCloudCall(
      'createBusinessSubscriptionWithTrialV2',
      payload,
    );
    if ((v2['code'] ?? '').toString().trim() != 'not-found') {
      return v2;
    }
    return makeCloudCall(
      'createBusinessSubscriptionWithTrial',
      payload,
    );
  }

  String _businessSubscriptionErrorMessage(Map<String, dynamic> response) {
    final code = (response['code'] ?? '').toString().trim();
    final backendMessage =
        (response['error'] ?? response['message'] ?? '').toString().trim();

    if (code == 'not-found') {
      return _t(
        'A função de contratação do serviço mensal não está publicada. Faça deploy da Cloud Function createBusinessSubscriptionWithTrial.',
        'The monthly service enrollment function is not deployed. Deploy the createBusinessSubscriptionWithTrial Cloud Function.',
      );
    }
    if (code == 'unauthenticated') {
      return _t(
        'Sua sessão expirou. Faça login novamente e tente de novo.',
        'Your session has expired. Please sign in again and try again.',
      );
    }
    if (code == 'failed-precondition' &&
        backendMessage.toLowerCase().contains('production secret key')) {
      return _t(
        'Stripe em produção não configurado nas Cloud Functions (secret key ausente).',
        'Stripe production is not configured in Cloud Functions (missing secret key).',
      );
    }
    if (backendMessage.isNotEmpty) return backendMessage;
    return _t(
      'Não foi possível criar a contratação do serviço mensal do business.',
      'Could not create the business monthly service enrollment.',
    );
  }

  Future<bool> _confirmFutureBillingStep() async {
    final proceed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Última etapa', 'Final step')),
        content: Text(
          _t(
            'A divulgação contratada só ficará disponível após a aprovação da sua publicação.',
            'The contracted promotion will only become available after your listing is approved.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_t('Cancelar', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_t('Continuar', 'Continue')),
          ),
        ],
      ),
    );
    return proceed == true;
  }

  String? _highlightRequestType(String? homepageType) {
    final normalized = (homepageType ?? '').trim().toLowerCase();
    if (normalized == 'banner') return 'highlight_banner';
    if (normalized == 'normal') return 'highlight_normal';
    return null;
  }

  Map<String, dynamic> _approvalPaymentFields({
    required String paymentMode,
    required String status,
    required String customerId,
    required String setupIntentId,
    int amountCents = 0,
    String description = '',
  }) {
    final normalizedDescription = description.trim();
    return <String, dynamic>{
      'status': status,
      'approvalPaymentMode': paymentMode,
      'approvalPaymentStatus':
          status == 'awaiting_approval' ? 'awaiting_approval' : 'not_required',
      'approvalStripeCustomerId': customerId,
      'approvalSetupIntentId': setupIntentId,
      'approvalCurrency': 'AUD',
      'approvalAmountCents': amountCents,
      if (normalizedDescription.isNotEmpty)
        'approvalDescription': normalizedDescription,
    };
  }

  Map<String, dynamic> _capturedApprovalPaymentFields({
    required BillingPaymentResponse payment,
    required String paymentMode,
    required String status,
    int amountCents = 0,
    String description = '',
  }) {
    final normalizedDescription = description.trim();
    final productId = (payment.productId ?? '').trim();
    return <String, dynamic>{
      'status': status,
      'approvalPaymentMode': paymentMode,
      'approvalPaymentStatus': 'captured',
      'approvalPaymentProvider': payment.provider.storageValue,
      'approvalCurrency': 'AUD',
      'approvalAmountCents': amountCents,
      'approvalPaymentCaptured': payment.paymentCaptured,
      'paymentId': (payment.paymentId ?? '').trim(),
      if (productId.isNotEmpty) 'approvalStoreProductId': productId,
      if (normalizedDescription.isNotEmpty)
        'approvalDescription': normalizedDescription,
    };
  }

  Future<BillingPaymentResponse?> _purchaseNativeApprovalOffering({
    required BillingOffering offering,
    required int amountCents,
    required String customerEmail,
    required String customerName,
    required String description,
    required int priorCapturedCount,
  }) async {
    final response = await BillingService.processOneTimePayment(
      context,
      amount: amountCents / 100.0,
      currency: 'AUD',
      customerEmail: customerEmail,
      customerName: customerName,
      description: description,
      allowGooglePay: false,
      allowApplePay: isiOS,
      nativeStoreOffering: offering,
      preferNativeStoreBilling: true,
    );

    if ((response.paymentId ?? '').trim().isNotEmpty) {
      return response;
    }

    final errorMessage = (response.errorMessage ?? '').trim();
    if (!mounted) return null;

    final message = errorMessage.isNotEmpty
        ? errorMessage
        : priorCapturedCount > 0
            ? _t(
                'Uma parte do pagamento já foi concluída, mas a solicitação não foi finalizada. Entre em contato com o suporte para concluirmos manualmente.',
                'Part of the payment has already been completed, but the request was not fully submitted. Please contact support so we can complete it manually.',
              )
            : _t(
                'A compra foi cancelada ou não pôde ser concluída.',
                'The purchase was cancelled or could not be completed.',
              );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
    return null;
  }

  Future<void> _createHighlightAdminRequest({
    required DocumentReference userRef,
    DocumentReference? businessRef,
    DocumentReference? eventRef,
    required String homepageType,
    required int? homepageDays,
    BillingPaymentResponse? approvalPayment,
    String? setupIntentId,
    String? stripeCustomerId,
    String? uploadedPromoImage,
    String? regionSlug,
    String? planType,
    String? businessType,
    String? coverageType,
    String? country,
    List<String>? countries,
    List<String>? regions,
    List<String>? effectiveRegions,
    String? targetName,
    String? basePrice,
  }) async {
    final requestType = _highlightRequestType(homepageType);
    if (requestType == null) return;
    final highlightAmountCents = _homepageAddonCents(
      homepage: true,
      businessPlanType: planType,
      homepageType: homepageType,
      homepageDays: homepageDays,
    );
    final waitingApproval = highlightAmountCents > 0 &&
        (setupIntentId ?? '').trim().isNotEmpty &&
        (stripeCustomerId ?? '').trim().isNotEmpty;

    final title = requestType == 'highlight_banner'
        ? _t(
            'Solicitação de banner promocional na página principal',
            'Home page banner promotion request',
          )
        : _t(
            'Solicitação de divulgação na página principal',
            'Home page promotion request',
          );
    final normalizedPlanType = normalizeBusinessPlanType(planType);
    final normalizedBusinessType = (businessType ?? '').trim().toLowerCase();
    final normalizedCoverageType = (coverageType ?? '').trim().toLowerCase();
    final normalizedCountry = normalizeCountrySlug(country);
    final normalizedCountries = normalizeCountrySlugList(countries);
    final normalizedRegions = normalizeRegionSlugList(regions);
    final normalizedEffectiveRegions =
        normalizeRegionSlugList(effectiveRegions);
    final normalizedRegionSlug = normalizeRegionSlug(regionSlug);
    final requestRegions =
        businessRef != null && normalizedEffectiveRegions.length > 1
            ? normalizedEffectiveRegions
            : [
                if (normalizedRegionSlug.isNotEmpty) normalizedRegionSlug,
              ];
    final safeRequestRegions =
        requestRegions.isNotEmpty ? requestRegions : [kDefaultRegionSlug];
    final isRegionalizedRequest =
        businessRef != null && normalizedEffectiveRegions.length > 1;
    final requestGroupId = isRegionalizedRequest
        ? FirebaseFirestore.instance.collection('admin_requests').doc().id
        : '';
    final coverageSummary = businessCoverageSummaryFromData(
      {
        'planType': normalizedPlanType,
        'coverageType': normalizedCoverageType,
        'country': normalizedCountry,
        'countries': normalizedCountries,
        'region': normalizedRegionSlug,
        'regions': normalizedRegions.isNotEmpty
            ? normalizedRegions
            : normalizedEffectiveRegions,
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
    final commonPaymentFields =
        ((approvalPayment?.paymentId ?? '').trim().isNotEmpty &&
                approvalPayment?.paymentCaptured == true)
            ? _capturedApprovalPaymentFields(
                payment: approvalPayment!,
                paymentMode: 'one_time',
                status: 'pending',
                amountCents: highlightAmountCents,
                description: title,
              )
            : _approvalPaymentFields(
                paymentMode: waitingApproval ? 'one_time' : 'none',
                status: waitingApproval ? 'awaiting_approval' : 'pending',
                customerId: (stripeCustomerId ?? '').trim(),
                setupIntentId: (setupIntentId ?? '').trim(),
                amountCents: highlightAmountCents,
                description: title,
              );
    final adminRequests =
        FirebaseFirestore.instance.collection('admin_requests');
    final batch = FirebaseFirestore.instance.batch();

    for (final region in safeRequestRegions) {
      final regionalSlug = normalizeRegionSlug(region);
      final requestRef = adminRequests.doc();
      batch.set(requestRef, {
        'type': requestType,
        ...commonPaymentFields,
        'userRef': userRef,
        'businessRef': businessRef,
        'eventRef': eventRef,
        'days': homepageDays,
        'region': regionalSlug,
        'regionLabel': regionLabelFromSlug(regionalSlug),
        if (normalizedPlanType.isNotEmpty) 'planType': normalizedPlanType,
        if (normalizedBusinessType.isNotEmpty)
          'businessType': normalizedBusinessType,
        if ((businessRef != null && isRegionalizedRequest)
            ? true
            : normalizedCoverageType.isNotEmpty)
          'coverageType':
              isRegionalizedRequest ? 'region' : normalizedCoverageType,
        if (normalizedCountry.isNotEmpty) 'country': normalizedCountry,
        if (normalizedCountries.isNotEmpty) 'countries': normalizedCountries,
        'regions': isRegionalizedRequest
            ? [regionalSlug]
            : (normalizedRegions.isNotEmpty
                ? normalizedRegions
                : [regionalSlug]),
        'effectiveRegions': [regionalSlug],
        if ((basePrice ?? '').trim().isNotEmpty) 'basePrice': basePrice!.trim(),
        if ((targetName ?? '').trim().isNotEmpty)
          'targetName': targetName!.trim(),
        if (requestType == 'highlight_banner')
          'creativeMode': 'uploaded_banner_image',
        if (requestType == 'highlight_banner' &&
            (uploadedPromoImage ?? '').trim().isNotEmpty)
          'uploadedPromoImage': uploadedPromoImage!.trim(),
        'title': title,
        'subtitle': _t(
          'Pedido recebido. Você só será cobrado quando a solicitação for aprovada e agendada.',
          'Request received. You will only be charged once it is approved and scheduled.',
        ),
        'startDate': null,
        'endDate': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'adminMessage': null,
        'reviewedAt': null,
        'reviewedBy': null,
        'requiresResubmission': false,
        'seenByAdmin': false,
        'requestGroupId': requestGroupId.isEmpty ? null : requestGroupId,
        'requestGroupRegionCount': safeRequestRegions.length,
        'isRegionalizedRequest': isRegionalizedRequest,
        'details': {
          'source': 'resumo_pagamento',
          'coverageSummary': coverageSummary,
          'coverageType': normalizedCoverageType,
          'country': normalizedCountry,
          'countries': normalizedCountries,
          'regions': normalizedRegions.isNotEmpty
              ? normalizedRegions
              : normalizedEffectiveRegions,
          'effectiveRegions': safeRequestRegions,
          'requestGroupRegions': safeRequestRegions,
          'requestGroupRegionCount': safeRequestRegions.length,
          'isRegionalizedRequest': isRegionalizedRequest,
        },
      });
    }

    await batch.commit();
  }

  Future<void> _createEvent({
    required Map<String, String> params,
    required bool homepage,
    required String? homepageType,
    required int? homepageDays,
    required int eventTrialMonths,
    required bool isPaid,
    BillingPaymentResponse? publicationApprovalPayment,
    BillingPaymentResponse? highlightApprovalPayment,
    String? setupIntentId,
    String? stripeCustomerId,
  }) async {
    final regionSlug = normalizeRegionSlug(params['region']);
    final regionLabel = (params['regionLabel'] ?? '').trim().isNotEmpty
        ? (params['regionLabel'] ?? '').trim()
        : regionLabelFromSlug(regionSlug);
    final startDateTime = _eventStartFromParams(params) ?? DateTime.now();
    final endDateTime = _eventEndFromParams(params, startDateTime) ??
        startDateTime.add(const Duration(hours: 1));
    final archiveUntil = endDateTime.add(const Duration(days: 30));

    final normalizedPrice = _parseMoney(params['preco'] ?? '0');
    final eventData = createEventosRecordData(
      nome: params['nome'],
      descricao: params['descricao'],
      data: params['data'],
      imagem: params['imagem'],
      organizerName: params['organizerName'],
      organizerInstagram: params['organizerInstagram'],
      organizerImage: params['organizerImage'],
      site: params['site'],
      preco: normalizedPrice,
      local: params['local'],
      publico: false,
      horario: params['horario'],
      userRef: currentUserReference,
      frontpage: false,
      categorias: '',
      palavraschave: params['palavraschave'],
    );
    eventData['homepageRequested'] = homepage;
    eventData['homepage'] = false;
    eventData['homepageType'] = homepage ? (homepageType ?? 'normal') : null;
    if (homepageDays != null) {
      eventData['homepageDays'] = homepageDays;
    }
    if (homepage) {
      eventData['homepageStatus'] = 'pending';
      eventData['highlightStatus'] = 'pending';
    }
    eventData['isPaid'] = isPaid;
    eventData['status'] = 'pending';
    eventData['startDateTime'] = startDateTime;
    eventData['endDateTime'] = endDateTime;
    eventData['archiveUntil'] = archiveUntil;
    eventData['isMultiDayEvent'] =
        (params['isMultiDayEvent'] ?? '').toLowerCase() == 'true';
    eventData['userEmail'] = currentUserEmail;
    eventData['eventPricingMode'] = 'one_time';
    eventData['region'] = regionSlug;
    eventData['regionLabel'] = regionLabel;
    if (eventTrialMonths > 0) {
      final now = DateTime.now();
      final promotionalEnd =
          isEventPublicationPromoActive() ? eventPublicationPromoEnd : null;
      eventData['trialStartDate'] = now;
      eventData['trialEndDate'] =
          promotionalEnd ?? now.add(Duration(days: eventTrialMonths * 30));
      eventData['trialMonths'] = eventTrialMonths;
      eventData['nextBillingDate'] =
          promotionalEnd ?? now.add(Duration(days: eventTrialMonths * 30));
      eventData['billingCycle'] = 'none';
    }
    final eventChargeCents = isPaid && eventTrialMonths <= 0 ? 1999 : 0;
    final hasCapturedPublicationPayment =
        (publicationApprovalPayment?.paymentId ?? '').trim().isNotEmpty &&
            publicationApprovalPayment?.paymentCaptured == true;
    final waitingApproval = eventChargeCents > 0 &&
        (setupIntentId ?? '').trim().isNotEmpty &&
        (stripeCustomerId ?? '').trim().isNotEmpty;
    if (hasCapturedPublicationPayment) {
      eventData.addAll(
        _capturedApprovalPaymentFields(
          payment: publicationApprovalPayment!,
          paymentMode: 'one_time',
          status: 'pending',
          amountCents: eventChargeCents,
          description: _t(
            'Publicação de evento MeuBR',
            'MeuBR event listing',
          ),
        ),
      );
    } else if (waitingApproval) {
      eventData.addAll(
        _approvalPaymentFields(
          paymentMode: 'one_time',
          status: 'awaiting_approval',
          customerId: stripeCustomerId!.trim(),
          setupIntentId: setupIntentId!.trim(),
          amountCents: eventChargeCents,
          description: _t('Publicação de evento MeuBR', 'MeuBR event listing'),
        ),
      );
    }
    final eventRef = EventosRecord.collection.doc();
    final batch = FirebaseFirestore.instance.batch();
    batch.set(eventRef, eventData);

    if (currentUserReference != null) {
      final adminRequestRef =
          FirebaseFirestore.instance.collection('admin_requests').doc();
      batch.set(adminRequestRef, {
        'userRef': currentUserReference,
        'eventRef': eventRef,
        'type': 'event_create',
        ...(hasCapturedPublicationPayment
            ? _capturedApprovalPaymentFields(
                payment: publicationApprovalPayment!,
                paymentMode: 'one_time',
                status: 'pending',
                amountCents: eventChargeCents,
                description:
                    _t('Publicação de evento MeuBR', 'MeuBR event listing'),
              )
            : _approvalPaymentFields(
                paymentMode: waitingApproval ? 'one_time' : 'none',
                status: waitingApproval ? 'awaiting_approval' : 'pending',
                customerId: (stripeCustomerId ?? '').trim(),
                setupIntentId: (setupIntentId ?? '').trim(),
                amountCents: eventChargeCents,
                description:
                    _t('Publicação de evento MeuBR', 'MeuBR event listing'),
              )),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'adminMessage': null,
        'reviewedAt': null,
        'reviewedBy': null,
        'requiresResubmission': false,
        'seenByAdmin': false,
        'region': regionSlug,
        'regionLabel': regionLabel,
      });
    }

    await batch.commit();

    if (currentUserReference != null) {
      final highlightType = _highlightRequestType(homepageType);
      if (homepage && highlightType != null) {
        await _createHighlightAdminRequest(
          userRef: currentUserReference!,
          eventRef: eventRef,
          homepageType: homepageType!,
          homepageDays: homepageDays,
          approvalPayment: highlightApprovalPayment,
          setupIntentId: setupIntentId,
          stripeCustomerId: stripeCustomerId,
          regionSlug: regionSlug,
        );
      }
    }
  }

  Future<void> _createBusiness({
    required Map<String, String> params,
    required bool homepage,
    required String? homepageType,
    required int? homepageDays,
    required bool isPaid,
    BillingPaymentResponse? subscriptionApprovalPayment,
    BillingPaymentResponse? highlightApprovalPayment,
    String? setupIntentId,
    String? stripeCustomerId,
    String? uploadedPromoImage,
  }) async {
    final regionSlug = normalizeRegionSlug(params['region']);
    final planType = normalizeBusinessPlanType(params['planType']);
    final derivedCoverage = businessCoverageFieldsForPlan(
      planType: planType,
      selectedRegion: regionSlug,
    );
    final businessType =
        (params['businessType'] ?? derivedCoverage['businessType'] ?? 'local')
            .toString()
            .trim()
            .toLowerCase();
    final coverageType =
        (params['coverageType'] ?? derivedCoverage['coverageType'] ?? 'region')
            .toString()
            .trim()
            .toLowerCase();
    final countrySlug = normalizeCountrySlug(
      params['country'] ?? derivedCoverage['country']?.toString(),
    );
    final requestedCountries = normalizeCountrySlugList(params['countries']);
    final requestedRegions = normalizeRegionSlugList(params['regions']);
    final countries = requestedCountries.isNotEmpty
        ? requestedCountries
        : List<String>.from(derivedCoverage['countries'] as List<dynamic>);
    final regions = requestedRegions.isNotEmpty
        ? requestedRegions
        : List<String>.from(derivedCoverage['regions'] as List<dynamic>);
    final regionLabel = (params['regionLabel'] ?? '').trim().isNotEmpty
        ? (params['regionLabel'] ?? '').trim()
        : regionLabelFromSlug(regionSlug);
    final hasGallery = params['hasGallery'] == 'true';
    final galleryImages = hasGallery
        ? _parseGalleryImagesParam(params['galleryImages'])
        : <String>[];

    final lat = double.tryParse(params['latitude'] ?? '');
    final lng = double.tryParse(params['longitude'] ?? '');
    final businessData = createProfissionaisRecordData(
      nome: params['nome'],
      categoria: normalizeBusinessCategory(params['categoria']),
      imagem: params['imagem'],
      palavraschave: params['palavraschave'],
      instagram: params['instagram'],
      website: params['site'],
      local: params['local'],
      descricao: params['descricao'],
      telefone: params['telefone'],
      locLatlng: (lat != null && lng != null) ? LatLng(lat, lng) : null,
      publico: false,
      userref: currentUserReference,
      frontpage: false,
      online: businessType == 'online' || params['online'] == 'true',
      hasGallery: hasGallery,
      galleryImages: hasGallery ? galleryImages : <String>[],
      businessType: businessType,
      coverageType: coverageType,
      planType: planType,
      country: countrySlug,
      countries: countries,
      regions: regions,
      region: regionSlug,
      regionLabel: regionLabel,
    );
    final bannerImageUrl = (params['bannerImageUrl'] ?? '').trim();
    final bannerOffsetX = double.tryParse(params['bannerOffsetX'] ?? '') ?? 0.0;
    final bannerOffsetY = double.tryParse(params['bannerOffsetY'] ?? '') ?? 0.0;
    final bannerScale = double.tryParse(params['bannerScale'] ?? '') ?? 1.0;
    businessData['hasGallery'] = hasGallery;
    businessData['galleryImages'] = hasGallery ? galleryImages : <String>[];
    businessData['bannerImageUrl'] =
        bannerImageUrl.isNotEmpty ? bannerImageUrl : (params['imagem'] ?? '');
    businessData['bannerOffsetX'] = bannerOffsetX;
    businessData['bannerOffsetY'] = bannerOffsetY;
    businessData['bannerScale'] = bannerScale;
    businessData['homepageRequested'] = homepage;
    businessData['homepage'] = false;
    businessData['homepageType'] = homepage ? (homepageType ?? 'normal') : null;
    if (homepageDays != null) {
      businessData['homepageDays'] = homepageDays;
    }
    if (homepage) {
      businessData['homepageStatus'] = 'pending';
      businessData['highlightStatus'] = 'pending';
    }
    businessData['isPaid'] = isPaid;
    businessData['status'] = 'pending';
    businessData['userEmail'] = currentUserEmail;
    businessData['basePrice'] =
        businessPlanPriceAud(planType).toStringAsFixed(2);
    businessData['horarioFuncionamento'] =
        (params['horarioFuncionamento'] ?? '').trim();
    final hasCapturedSubscriptionPayment =
        (subscriptionApprovalPayment?.paymentId ?? '').trim().isNotEmpty &&
            subscriptionApprovalPayment?.paymentCaptured == true;
    final waitingApproval = (setupIntentId ?? '').trim().isNotEmpty &&
        (stripeCustomerId ?? '').trim().isNotEmpty;
    if (hasCapturedSubscriptionPayment) {
      businessData.addAll(
        _capturedApprovalPaymentFields(
          payment: subscriptionApprovalPayment!,
          paymentMode: 'subscription',
          status: 'pending',
          amountCents: businessPlanPriceCents(planType),
          description: _t(
            'Assinatura mensal ${businessPlanTitle(planType)}',
            'Monthly subscription ${businessPlanTitle(planType, english: true)}',
          ),
        ),
      );
      businessData['subscriptionStatus'] = 'active';
      businessData['billingCycle'] = 'monthly';
    } else if (waitingApproval) {
      businessData.addAll(
        _approvalPaymentFields(
          paymentMode: 'subscription',
          status: 'awaiting_approval',
          customerId: stripeCustomerId!.trim(),
          setupIntentId: setupIntentId!.trim(),
          description: _t(
            'Assinatura mensal ${businessPlanTitle(planType)}',
            'Monthly subscription ${businessPlanTitle(planType, english: true)}',
          ),
        ),
      );
      businessData['subscriptionStatus'] = 'awaiting_approval';
      businessData['billingCycle'] = 'monthly';
    }
    final normalizedHomepageType = (homepageType ?? '').trim().toLowerCase();
    final normalizedUploadedPromoImage = (uploadedPromoImage ?? '').trim();
    if (homepage &&
        normalizedHomepageType == 'banner' &&
        normalizedUploadedPromoImage.isNotEmpty) {
      businessData['creativeMode'] = 'uploaded_banner_image';
      businessData['uploadedPromoImage'] = normalizedUploadedPromoImage;
    }
    final businessRef = ProfissionaisRecord.collection.doc();
    final batch = FirebaseFirestore.instance.batch();
    batch.set(businessRef, businessData);
    if (currentUserReference != null) {
      final adminRequestRef =
          FirebaseFirestore.instance.collection('admin_requests').doc();
      batch.set(adminRequestRef, {
        'userRef': currentUserReference,
        'businessRef': businessRef,
        'type': 'business_create',
        ...(hasCapturedSubscriptionPayment
            ? _capturedApprovalPaymentFields(
                payment: subscriptionApprovalPayment!,
                paymentMode: 'subscription',
                status: 'pending',
                amountCents: businessPlanPriceCents(planType),
                description: _t(
                  'Assinatura mensal ${businessPlanTitle(planType)}',
                  'Monthly subscription ${businessPlanTitle(planType, english: true)}',
                ),
              )
            : _approvalPaymentFields(
                paymentMode: waitingApproval ? 'subscription' : 'none',
                status: waitingApproval ? 'awaiting_approval' : 'pending',
                customerId: (stripeCustomerId ?? '').trim(),
                setupIntentId: (setupIntentId ?? '').trim(),
                description: _t(
                  'Assinatura mensal ${businessPlanTitle(planType)}',
                  'Monthly subscription ${businessPlanTitle(planType, english: true)}',
                ),
              )),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'adminMessage': null,
        'reviewedAt': null,
        'reviewedBy': null,
        'requiresResubmission': false,
        'businessType': businessType,
        'coverageType': coverageType,
        'planType': planType,
        'country': countrySlug,
        'countries': countries,
        'regions': regions,
        'basePrice': businessPlanPriceAud(planType).toStringAsFixed(2),
        'details': {
          'source': 'resumo_pagamento',
          'homepage': homepage,
          'homepageType': homepageType,
          'homepageDays': homepageDays,
          'businessType': businessType,
          'coverageType': coverageType,
          'planType': planType,
          'country': countrySlug,
          'countries': countries,
          'regions': regions,
          'coverageSummary': businessCoverageSummaryFromData(
            {
              'coverageType': coverageType,
              'planType': planType,
              'country': countrySlug,
              'countries': countries,
              'region': regionSlug,
              'regions': regions,
            },
          ),
          'basePrice': businessPlanPriceAud(planType).toStringAsFixed(2),
          if (normalizedHomepageType == 'banner')
            'creativeMode': 'uploaded_banner_image',
          if (normalizedHomepageType == 'banner' &&
              normalizedUploadedPromoImage.isNotEmpty)
            'uploadedPromoImage': normalizedUploadedPromoImage,
        },
        'seenByAdmin': false,
        'region': regionSlug,
        'regionLabel': regionLabel,
      });
    }

    await batch.commit();

    if (currentUserReference != null) {
      final highlightType = _highlightRequestType(homepageType);
      if (homepage && highlightType != null) {
        await _createHighlightAdminRequest(
          userRef: currentUserReference!,
          businessRef: businessRef,
          homepageType: homepageType!,
          homepageDays: homepageDays,
          approvalPayment: highlightApprovalPayment,
          setupIntentId: setupIntentId,
          stripeCustomerId: stripeCustomerId,
          uploadedPromoImage: normalizedUploadedPromoImage,
          regionSlug: regionSlug,
          planType: planType,
          businessType: businessType,
          coverageType: coverageType,
          country: countrySlug,
          countries: countries,
          regions: regions,
          effectiveRegions: regions,
          targetName: params['nome'],
          basePrice: businessPlanPriceAud(planType).toStringAsFixed(2),
        );
      }
    }
  }

  DocumentReference? _resolveDocRef(String? path) {
    final safePath = (path ?? '').trim();
    if (safePath.isEmpty) return null;
    return FirebaseFirestore.instance.doc(safePath);
  }

  Future<void> _reactivateBusiness({
    required DocumentReference businessRef,
    required Map<String, String> params,
    required String customerEmail,
    required String customerName,
    String? paymentId,
  }) async {
    final planType = normalizeBusinessPlanType(params['planType']);
    final regionSlug = normalizeRegionSlug(params['region']);
    final derivedCoverage = businessCoverageFieldsForPlan(
      planType: planType,
      selectedRegion: regionSlug,
    );
    final businessType =
        (params['businessType'] ?? derivedCoverage['businessType'] ?? 'local')
            .toString()
            .trim()
            .toLowerCase();
    final coverageType =
        (params['coverageType'] ?? derivedCoverage['coverageType'] ?? 'region')
            .toString()
            .trim()
            .toLowerCase();
    final countrySlug = normalizeCountrySlug(
      params['country'] ?? derivedCoverage['country']?.toString(),
    );
    final requestedCountries = normalizeCountrySlugList(params['countries']);
    final requestedRegions = normalizeRegionSlugList(params['regions']);
    final countries = requestedCountries.isNotEmpty
        ? requestedCountries
        : List<String>.from(derivedCoverage['countries'] as List<dynamic>);
    final regions = requestedRegions.isNotEmpty
        ? requestedRegions
        : List<String>.from(derivedCoverage['regions'] as List<dynamic>);
    final regionLabel = (params['regionLabel'] ?? '').trim().isNotEmpty
        ? (params['regionLabel'] ?? '').trim()
        : regionLabelFromSlug(regionSlug);
    final hasGallery = params['hasGallery'] == 'true';
    final galleryImages = hasGallery
        ? _parseGalleryImagesParam(params['galleryImages'])
        : <String>[];

    final lat = double.tryParse(params['latitude'] ?? '');
    final lng = double.tryParse(params['longitude'] ?? '');
    final stripeSubscriptionId = (params['stripeSubscriptionId'] ?? '').trim();
    final currentStripeCustomerId = (params['stripeCustomerId'] ?? '').trim();
    Map<String, dynamic>? subscriptionData;
    if (stripeSubscriptionId.isEmpty) {
      subscriptionData = await _createBusinessSubscription(
        customerEmail: customerEmail,
        customerName: customerName,
        businessRefPath: businessRef.path,
        planType: planType,
      );
      if (subscriptionData['success'] != true) {
        final message = _businessSubscriptionErrorMessage(subscriptionData);
        throw Exception(message);
      }
    }

    final updateData = <String, dynamic>{
      'nome': params['nome'] ?? '',
      'categoria': normalizeBusinessCategory(params['categoria']),
      'imagem': params['imagem'] ?? '',
      'bannerImageUrl': (params['bannerImageUrl'] ?? '').trim().isNotEmpty
          ? (params['bannerImageUrl'] ?? '').trim()
          : (params['imagem'] ?? ''),
      'bannerOffsetX': double.tryParse(params['bannerOffsetX'] ?? '') ?? 0.0,
      'bannerOffsetY': double.tryParse(params['bannerOffsetY'] ?? '') ?? 0.0,
      'bannerScale': double.tryParse(params['bannerScale'] ?? '') ?? 1.0,
      'palavraschave': params['palavraschave'] ?? '',
      'instagram': params['instagram'] ?? '',
      'website': params['site'] ?? '',
      'local': params['local'] ?? '',
      'descricao': params['descricao'] ?? '',
      'horarioFuncionamento': (params['horarioFuncionamento'] ?? '').trim(),
      'telefone': params['telefone'] ?? '',
      'online': businessType == 'online' || params['online'] == 'true',
      'businessType': businessType,
      'coverageType': coverageType,
      'planType': planType,
      'country': countrySlug,
      'countries': countries,
      'regions': regions,
      'region': regionSlug,
      'regionLabel': regionLabel,
      'basePrice': businessPlanPriceAud(planType).toStringAsFixed(2),
      'locLatlng': (lat != null && lng != null) ? LatLng(lat, lng) : null,
      'publico': true,
      'status': 'active',
      'pauseRequested': false,
      'pauseReason': FieldValue.delete(),
      'pausedAt': FieldValue.delete(),
      'isPaid': true,
      'reactivatedAt': FieldValue.serverTimestamp(),
      'billingCycle': 'monthly',
      'hasGallery': hasGallery,
      'galleryImages': hasGallery ? galleryImages : <String>[],
    };

    if (paymentId != null && paymentId.isNotEmpty) {
      updateData['paymentId'] = paymentId;
    }

    if (stripeSubscriptionId.isNotEmpty) {
      updateData['stripeSubscriptionId'] = stripeSubscriptionId;
      if (currentStripeCustomerId.isNotEmpty) {
        updateData['stripeCustomerId'] = currentStripeCustomerId;
      }
    } else if (subscriptionData != null) {
      updateData['stripeCustomerId'] = subscriptionData['stripeCustomerId'];
      updateData['stripeSubscriptionId'] =
          subscriptionData['stripeSubscriptionId'];
      updateData['subscriptionStatus'] =
          (subscriptionData['subscriptionStatus'] ?? '').toString();
      updateData['trialStartDate'] =
          _dateFromMs(subscriptionData['trialStartDateMs']);
      updateData['trialEndDate'] =
          _dateFromMs(subscriptionData['trialEndDateMs']);
      updateData['currentPeriodEnd'] =
          _dateFromMs(subscriptionData['currentPeriodEndMs']);
      updateData['nextBillingDate'] =
          _dateFromMs(subscriptionData['nextBillingDateMs']);
    }

    await businessRef.update(updateData);
  }

  @override
  Widget build(BuildContext context) {
    final params = GoRouterState.of(context).uri.queryParameters;

    final nomeParam = params['nome'] ?? '';
    final adTypeParam = params['adType'] ?? '';
    final nome =
        nomeParam.trim().isNotEmpty ? nomeParam.trim() : _t('Anúncio', 'Ad');
    final adType = adTypeParam.trim().isNotEmpty
        ? adTypeParam.trim()
        : _t('Anúncio', 'Ad');
    final categoriaOuTipo = params['categoria']?.trim() ?? '';
    final isFree = params['isFree'] == 'true';
    final homepage = params['homepage'] == 'true';
    final homepageType = params['homepageType']?.trim().isNotEmpty == true
        ? params['homepageType']!.trim()
        : null;
    final uploadedPromoImage =
        params['uploadedPromoImage']?.trim().isNotEmpty == true
            ? params['uploadedPromoImage']!.trim()
            : null;
    final homepageDays = int.tryParse(params['homepageDays'] ?? '');
    final hasGallery = params['hasGallery'] == 'true';
    final galleryImages = hasGallery
        ? _parseGalleryImagesParam(params['galleryImages'])
        : <String>[];
    final eventTrialMonths =
        int.tryParse(params['eventTrialMonths'] ?? '') ?? 0;
    final reactivateFlow = params['reactivate'] == 'true';
    final businessRef = _resolveDocRef(params['businessRef']);
    final adTypeLower = adType.toLowerCase();
    final categoriaOuTipoLower = categoriaOuTipo.toLowerCase();
    final isEvent = adTypeLower.contains('evento');
    final isBusiness = adTypeLower.contains('business');
    final planType = normalizeBusinessPlanType(params['planType']);
    final businessCoverageType =
        (params['coverageType'] ?? 'region').trim().toLowerCase();
    final businessCountry = normalizeCountrySlug(params['country']);
    final businessCountries = normalizeCountrySlugList(params['countries']);
    final businessRegions = normalizeRegionSlugList(params['regions']);
    final isPaidEvent = isEvent &&
        (adTypeLower.contains('pago') || categoriaOuTipoLower.contains('pago'));
    final hasHomepageHighlight =
        homepage && (homepageType == 'normal' || homepageType == 'banner');
    final showGalleryInPreview = hasGallery && galleryImages.isNotEmpty;
    final businessFirstBillingDate =
        isBusiness ? _businessFirstBillingDateEstimate(params) : null;
    final businessPlan = businessPlanOptionFromType(planType);
    final businessCoverageSummary = businessCoverageSummaryFromData(
      {
        'planType': planType,
        'coverageType': businessCoverageType,
        'region': params['region'] ?? '',
        'regions': businessRegions,
        'country': businessCountry,
        'countries': businessCountries,
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );

    final publicationCents = isFree
        ? 0
        : isEvent
            ? (eventTrialMonths > 0 ? 0 : 1999)
            : isBusiness
                ? 0
                : 0;
    final homepageCents = _homepageAddonCents(
      homepage: homepage,
      businessPlanType: isBusiness ? planType : null,
      homepageType: homepageType,
      homepageDays: homepageDays,
    );
    final totalAmount = calculateTotalAmount(
      isEvent: isEvent,
      isBusiness: isBusiness,
      businessPlanType: isBusiness ? planType : null,
      isFree: isFree,
      eventTrialMonths: eventTrialMonths,
      homepage: homepage,
      homepageType: homepageType,
      homepageDays: homepageDays,
    );
    final totalPrice = totalAmount / 100.0;
    final needsPayment = totalAmount > 0;

    final homepageLabel = homepageType == 'banner'
        ? _t('Banner na página principal', 'Home page banner')
        : _t('Divulgação na página principal', 'Home page promotion');

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          elevation: 2.0,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 20.0,
            borderWidth: 1.0,
            buttonSize: 44.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 28.0,
            ),
            onPressed: () async {
              context.safePop();
            },
          ),
          title: Text(
            _t('Resumo do pagamento', 'Payment summary'),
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
          top: true,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16.0,
              16.0,
              16.0,
              120.0 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: AppCardStyles.highlightedCard(
                    context,
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome,
                        style: FlutterFlowTheme.of(context)
                            .titleMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .titleMediumFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleMediumIsCustom,
                            ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        '${_t('Tipo', 'Type')}: $adType',
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      if (categoriaOuTipo.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            '${_t('Categoria', 'Category')}: $categoriaOuTipo',
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                      if (isBusiness)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            '${_t('Plano', 'Plan')}: ${_t(businessPlan.titlePt, businessPlan.titleEn)}',
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                      if (isBusiness)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            '${_t('Cobertura', 'Coverage')}: $businessCoverageSummary',
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                      if (showGalleryInPreview)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            _t(
                              'Galeria: ${galleryImages.length} imagem(ns)',
                              'Gallery: ${galleryImages.length} image(s)',
                            ),
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: AppCardStyles.highlightedCard(
                    context,
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isBusiness
                            ? _t('Resumo do plano', 'Plan summary')
                            : _t('Resumo dos serviços', 'Service summary'),
                        style: FlutterFlowTheme.of(context)
                            .titleMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .titleMediumFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleMediumIsCustom,
                            ),
                      ),
                      const SizedBox(height: 12.0),
                      if (isBusiness) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _t('Plano selecionado', 'Selected plan'),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Text(
                              _t(businessPlan.titlePt, businessPlan.titleEn),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                _t('Cobertura', 'Coverage'),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                businessCoverageSummary,
                                textAlign: TextAlign.right,
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _t('Assinatura mensal', 'Monthly subscription'),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Text(
                              '${_formatAud(businessPlan.monthlyPriceAud)}/${_t('mês', 'month')}',
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          _t('Promoção: 3 meses grátis',
                              'Promotion: 3 months free'),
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
                        const SizedBox(height: 6.0),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _t('Cobrança hoje', 'Charge today'),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Text(
                              _formatAud(totalPrice),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          _t(
                            'Primeira cobrança em: ${DateFormat('dd/MM/yy').format(businessFirstBillingDate ?? DateTime.now())}',
                            'First charge on: ${DateFormat('dd/MM/yy').format(businessFirstBillingDate ?? DateTime.now())}',
                          ),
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
                      ],
                      if (!isBusiness)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _t(
                                  'Publicação comercial',
                                  'Commercial publication',
                                ),
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Text(
                              _formatAudFromCents(publicationCents),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                      if (isPaidEvent && eventTrialMonths > 0) ...[
                        const SizedBox(height: 6.0),
                        Text(
                          _t('Promoção: 3 meses grátis',
                              'Promotion: 3 months free'),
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
                      ],
                      if (homepage) ...[
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '$homepageLabel (${homepageDays ?? '-'} ${_t('dias', 'days')})',
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                            ),
                            Text(
                              _formatAudFromCents(homepageCents),
                              style: FlutterFlowTheme.of(context).bodyMedium,
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14.0),
                      Divider(
                        thickness: 1.0,
                        color: FlutterFlowTheme.of(context).alternate,
                      ),
                      const SizedBox(height: 10.0),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _t('Total', 'Total'),
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleMediumFamily,
                                    color: FlutterFlowTheme.of(context)
                                        .primaryText,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleMediumIsCustom,
                                  ),
                            ),
                          ),
                          Text(
                            _formatAud(totalPrice),
                            style: FlutterFlowTheme.of(context)
                                .titleMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                if (hasHomepageHighlight) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14.0),
                    decoration: AppCardStyles.highlightedCard(
                      context,
                      color: FlutterFlowTheme.of(context).primaryBackground,
                    ),
                    child: Text(
                      _t(
                        'Os espaços promocionais na página principal são limitados e sujeitos à disponibilidade do período selecionado.',
                        'Home page promotional slots are limited and subject to availability for the selected period.',
                      ),
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            letterSpacing: 0.0,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                          ),
                    ),
                  ),
                  const SizedBox(height: 18.0),
                ],
                if (!reactivateFlow && (isBusiness || needsPayment)) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14.0),
                    decoration: AppCardStyles.highlightedCard(
                      context,
                      color: FlutterFlowTheme.of(context).primaryBackground,
                    ),
                    child: Text(
                      _t(
                        'A divulgação contratada só ficará disponível após aprovação.',
                        'The contracted promotion will only become available after approval.',
                      ),
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            letterSpacing: 0.0,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18.0),
                ],
                if (isBusiness || isPaidEvent || needsPayment) ...[
                  _buildLegalLinksCard(),
                  const SizedBox(height: 18.0),
                ],
                FFButtonWidget(
                  onPressed: _isPaying
                      ? null
                      : () async {
                          if (_isPaying) return;
                          safeSetState(() => _isPaying = true);
                          try {
                            if (currentUserReference == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _t(
                                      'Faça login para continuar.',
                                      'Please log in to continue.',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }

                            final canProceed =
                                await ensureEmailVerifiedOrShowDialog(
                              context,
                            );
                            if (!canProceed) {
                              return;
                            }

                            final safeCustomerEmail =
                                currentUserEmail.trim().isNotEmpty
                                    ? currentUserEmail.trim()
                                    : '';
                            final safeCustomerName =
                                currentUserDisplayName.trim().isNotEmpty
                                    ? currentUserDisplayName.trim()
                                    : '';

                            if (reactivateFlow &&
                                isBusiness &&
                                businessRef == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _t(
                                      'Não foi possível iniciar a reativação: anúncio não encontrado.',
                                      'Could not start reactivation: ad not found.',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }

                            if (reactivateFlow && isBusiness) {
                              if (!needsPayment || businessRef == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      _t(
                                        'A reativação exige pagamento para ser concluída.',
                                        'Reactivation requires payment to be completed.',
                                      ),
                                    ),
                                  ),
                                );
                                return;
                              }

                              final reactivationOffering =
                                  _businessSubscriptionOffering(planType);
                              final response =
                                  await BillingService.processOneTimePayment(
                                context,
                                amount: totalAmount,
                                currency: 'AUD',
                                customerEmail: safeCustomerEmail,
                                customerName: safeCustomerName,
                                description: 'Pagamento MeuBR',
                                allowGooglePay: false,
                                allowApplePay: isiOS,
                                nativeStoreOffering: reactivationOffering,
                                preferNativeStoreBilling: BillingService
                                    .shouldPreferNativeStoreBilling(
                                  reactivationOffering,
                                ),
                              );

                              if (response.paymentId == null) {
                                final errMessage = response.errorMessage ?? '';
                                if (errMessage.trim().isNotEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _t(
                                          'Erro no pagamento: $errMessage',
                                          'Payment error: $errMessage',
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return;
                              }

                              await _reactivateBusiness(
                                businessRef: businessRef,
                                params: params,
                                customerEmail: safeCustomerEmail,
                                customerName: safeCustomerName,
                                paymentId: response.paymentId!,
                              );
                            } else {
                              final requiresApprovalPayment = isBusiness ||
                                  publicationCents > 0 ||
                                  homepageCents > 0;
                              String? setupIntentId;
                              String? stripeCustomerId;
                              BillingPaymentResponse?
                                  publicationApprovalPayment;
                              BillingPaymentResponse?
                                  subscriptionApprovalPayment;
                              BillingPaymentResponse? highlightApprovalPayment;

                              if (requiresApprovalPayment) {
                                final shouldContinue =
                                    await _confirmFutureBillingStep();
                                if (!shouldContinue) {
                                  return;
                                }
                                final subscriptionOffering = isBusiness
                                    ? _businessSubscriptionOffering(planType)
                                    : null;
                                final highlightOffering =
                                    _homepageHighlightOffering(
                                  businessPlanType:
                                      isBusiness ? planType : null,
                                  homepageType: homepageType,
                                  homepageDays: homepageDays,
                                );
                                final useNativeSubscription =
                                    subscriptionOffering != null &&
                                        BillingService
                                            .shouldPreferNativeStoreBilling(
                                          subscriptionOffering,
                                        );
                                final useNativePublication =
                                    publicationCents > 0 &&
                                        BillingService
                                            .shouldPreferNativeStoreBilling(
                                          BillingOffering.eventPaidPublication,
                                        );
                                final useNativeHighlight = homepageCents > 0 &&
                                    highlightOffering != null &&
                                    BillingService
                                        .shouldPreferNativeStoreBilling(
                                      highlightOffering,
                                    );
                                var capturedNativePayments = 0;

                                if (useNativePublication) {
                                  publicationApprovalPayment =
                                      await _purchaseNativeApprovalOffering(
                                    offering:
                                        BillingOffering.eventPaidPublication,
                                    amountCents: publicationCents,
                                    customerEmail: safeCustomerEmail,
                                    customerName: safeCustomerName,
                                    description: _t(
                                      'Publicação de evento MeuBR',
                                      'MeuBR event listing',
                                    ),
                                    priorCapturedCount: capturedNativePayments,
                                  );
                                  if (publicationApprovalPayment == null) {
                                    return;
                                  }
                                  capturedNativePayments += 1;
                                }

                                if (useNativeSubscription) {
                                  subscriptionApprovalPayment =
                                      await _purchaseNativeApprovalOffering(
                                    offering: subscriptionOffering,
                                    amountCents: businessPlanPriceCents(
                                      planType,
                                    ),
                                    customerEmail: safeCustomerEmail,
                                    customerName: safeCustomerName,
                                    description: _t(
                                      'Assinatura mensal ${businessPlanTitle(planType)}',
                                      'Monthly subscription ${businessPlanTitle(planType, english: true)}',
                                    ),
                                    priorCapturedCount: capturedNativePayments,
                                  );
                                  if (subscriptionApprovalPayment == null) {
                                    return;
                                  }
                                  capturedNativePayments += 1;
                                }

                                if (useNativeHighlight) {
                                  highlightApprovalPayment =
                                      await _purchaseNativeApprovalOffering(
                                    offering: highlightOffering,
                                    amountCents: homepageCents,
                                    customerEmail: safeCustomerEmail,
                                    customerName: safeCustomerName,
                                    description: homepageLabel,
                                    priorCapturedCount: capturedNativePayments,
                                  );
                                  if (highlightApprovalPayment == null) {
                                    return;
                                  }
                                  capturedNativePayments += 1;
                                }

                                final requiresStripeSetup = (isBusiness &&
                                        !useNativeSubscription) ||
                                    (publicationCents > 0 &&
                                        !useNativePublication) ||
                                    (homepageCents > 0 && !useNativeHighlight);

                                if (requiresStripeSetup) {
                                  final applePayConfig =
                                      _approvalApplePayConfig(
                                    isBusiness: isBusiness,
                                    isEvent: isEvent,
                                    planType: isBusiness ? planType : null,
                                    publicationCents: publicationCents,
                                    homepageCents: homepageCents,
                                    homepageLabel: homepageLabel,
                                    businessFirstBillingDate:
                                        businessFirstBillingDate,
                                    includePublication: publicationCents > 0 &&
                                        !useNativePublication,
                                    includeHomepage: homepageCents > 0 &&
                                        !useNativeHighlight,
                                    includeBusinessSubscription:
                                        isBusiness && !useNativeSubscription,
                                  );
                                  final setupResult = await BillingService
                                      .processFuturePaymentSetup(
                                    context,
                                    customerEmail: safeCustomerEmail,
                                    customerName: safeCustomerName,
                                    allowApplePay: isiOS,
                                    preferNativeStoreBilling: false,
                                    applePayConfig: applePayConfig,
                                  );
                                  if (setupResult.setupIntentId == null ||
                                      setupResult.setupIntentId!.isEmpty ||
                                      setupResult.customerId == null ||
                                      setupResult.customerId!.isEmpty) {
                                    final err =
                                        (setupResult.errorMessage ?? '').trim();
                                    if (err.isNotEmpty) {
                                      throw Exception(err);
                                    }
                                    return;
                                  }
                                  setupIntentId = setupResult.setupIntentId;
                                  stripeCustomerId = setupResult.customerId;
                                }
                              }

                              if (isEvent) {
                                await _createEvent(
                                  params: params,
                                  homepage: homepage,
                                  homepageType: homepageType,
                                  homepageDays: homepageDays,
                                  eventTrialMonths: eventTrialMonths,
                                  isPaid: isPaidEvent,
                                  publicationApprovalPayment:
                                      publicationApprovalPayment,
                                  highlightApprovalPayment:
                                      highlightApprovalPayment,
                                  setupIntentId: setupIntentId,
                                  stripeCustomerId: stripeCustomerId,
                                );
                              } else {
                                await _createBusiness(
                                  params: params,
                                  homepage: homepage,
                                  homepageType: homepageType,
                                  homepageDays: homepageDays,
                                  isPaid: true,
                                  subscriptionApprovalPayment:
                                      subscriptionApprovalPayment,
                                  highlightApprovalPayment:
                                      highlightApprovalPayment,
                                  setupIntentId: setupIntentId,
                                  stripeCustomerId: stripeCustomerId,
                                  uploadedPromoImage: uploadedPromoImage,
                                );
                              }
                            }

                            if (!mounted) return;
                            await showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (alertDialogContext) {
                                return AlertDialog(
                                  title: Text(_t(
                                      'Solicitação enviada', 'Request sent')),
                                  content: Text(
                                    _t(
                                      "Sua publicação foi enviada com sucesso e está em processo de análise.\n\nVocê pode acompanhar o status da sua solicitação na seção 'Meus anúncios'.",
                                      "Your listing was submitted successfully and is now under review.\n\nYou can track your request status in the 'My Ads' section.",
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(alertDialogContext);
                                        context.goNamed(
                                            MeusservicosWidget.routeName);
                                      },
                                      child: Text(_t('Continuar', 'Continue')),
                                    ),
                                  ],
                                );
                              },
                            );
                          } catch (e, st) {
                            appLog('Erro no botão de pagamento: $e');
                            appLog('StackTrace completo:\n$st');
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _t(
                                    'Não foi possível concluir o pagamento. Tente novamente.',
                                    'Could not complete the payment. Please try again.',
                                  ),
                                ),
                              ),
                            );
                          } finally {
                            if (mounted) {
                              safeSetState(() => _isPaying = false);
                            }
                          }
                        },
                  text: _isPaying
                      ? _t('Processando...', 'Processing...')
                      : needsPayment
                          ? _t('Pagar agora', 'Pay now')
                          : (isBusiness
                              ? _t('Iniciar teste grátis', 'Start free trial')
                              : _t('Concluir sem pagamento',
                                  'Submit without payment')),
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 50.0,
                    padding: const EdgeInsets.all(0.0),
                    color: FlutterFlowTheme.of(context).primary,
                    textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleSmallFamily,
                          color: Colors.white,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleSmallIsCustom,
                        ),
                    elevation: 2.0,
                    borderSide: const BorderSide(
                      color: Colors.transparent,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
