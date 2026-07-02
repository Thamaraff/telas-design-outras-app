import 'dart:math';
import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/number_symbols_data.dart';
import '/backend/billing/billing_models.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '../../flutter_flow/flutter_flow_util.dart';
import 'stripe_mode.dart';

import '../../flutter_flow/flutter_flow_widgets.dart';
import '../cloud_functions/cloud_functions.dart';

final _isProd = stripeIsProdMode();

// Stripe Credentials
const _kProdStripePublishableKey =
    String.fromEnvironment('STRIPE_PUBLISHABLE_KEY_PROD', defaultValue: '');
const _kTestStripePublishableKey = String.fromEnvironment(
  'STRIPE_PUBLISHABLE_KEY_TEST',
  defaultValue:
      'pk_test_51TJpzQ701sIFLm1FbJ7iMl9pZWkQ9xIGiayIf3avSgK8LLgrE2gxe4uI5UH3e7wqUGEE9q11hJc6rjTgkeQFy87n00sN1UuMC6',
);
const _kAppleMerchantId = String.fromEnvironment(
  'STRIPE_APPLE_MERCHANT_ID',
  defaultValue: 'merchant.com.meubr.app',
);
const _kApplePayManagementUrl = 'https://meubr.carrd.co/';

String stripePublishableKey() =>
    _isProd ? _kProdStripePublishableKey : _kTestStripePublishableKey;
String merchantIdentifier() => isAndroid ? '' : _kAppleMerchantId;

bool _looksLikeStripePublishableKey(String value) {
  final key = value.trim();
  return key.startsWith('pk_test_') || key.startsWith('pk_live_');
}

bool _isEnglishStripeContext(BuildContext context) {
  try {
    return Localizations.localeOf(context)
        .languageCode
        .toLowerCase()
        .startsWith(
          'en',
        );
  } catch (_) {
    return false;
  }
}

String _paymentErrorMessage(BuildContext context) {
  return _isEnglishStripeContext(context)
      ? 'Could not process the payment. Please try again.'
      : 'Não foi possível processar o pagamento. Tente novamente.';
}

String _setupErrorMessage(BuildContext context) {
  return _isEnglishStripeContext(context)
      ? 'Could not set up the payment method. Please try again.'
      : 'Não foi possível configurar a forma de pagamento. Tente novamente.';
}

Future<void>? _stripeInitFuture;
Completer<void>? _stripeOperationLock;

Future<T> _runStripeSerialized<T>(Future<T> Function() action) async {
  while (_stripeOperationLock != null) {
    await _stripeOperationLock!.future;
  }
  final completer = Completer<void>();
  _stripeOperationLock = completer;
  try {
    return await action();
  } finally {
    if (!completer.isCompleted) {
      completer.complete();
    }
    if (identical(_stripeOperationLock, completer)) {
      _stripeOperationLock = null;
    }
  }
}

Future<void> initializeStripe() {
  final existing = _stripeInitFuture;
  if (existing != null) return existing;
  _stripeInitFuture = _initializeStripeInternal();
  return _stripeInitFuture!;
}

Future<void> _initializeStripeInternal() async {
  final key = stripePublishableKey().trim();
  if (!_looksLikeStripePublishableKey(key)) {
    throw Exception(
      _isProd
          ? 'Stripe publishable key (produção) inválida ou ausente.'
          : 'Stripe publishable key (teste) inválida ou ausente.',
    );
  }

  Stripe.publishableKey = key;
  if (merchantIdentifier().isNotEmpty) {
    Stripe.merchantIdentifier = merchantIdentifier();
  }
  try {
    await Stripe.instance.applySettings();
  } catch (_) {
    // Allow retry on next call if native initialization failed.
    _stripeInitFuture = null;
    rethrow;
  }
}

Future<void> _waitForStablePresentation(BuildContext context) async {
  if (!context.mounted) return;
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await WidgetsBinding.instance.endOfFrame;
  await Future<void>.delayed(const Duration(milliseconds: 50));
}

class StripePaymentResponse {
  const StripePaymentResponse({
    this.paymentId,
    this.customerId,
    this.errorMessage,
  });
  final String? paymentId;
  final String? customerId;
  final String? errorMessage;
}

class StripeSetupResponse {
  const StripeSetupResponse({
    this.setupIntentId,
    this.customerId,
    this.errorMessage,
  });
  final String? setupIntentId;
  final String? customerId;
  final String? errorMessage;
}

ApplePayCartSummaryItem _buildApplePaySummaryItem(
  BillingApplePayFutureChargeItem item,
) {
  final amount = item.amount.toStringAsFixed(2);
  switch (item.kind) {
    case BillingApplePayFutureChargeItemKind.deferred:
      final deferredDate =
          (item.startDate ?? DateTime.now().add(const Duration(days: 1)))
                  .millisecondsSinceEpoch ~/
              1000;
      return ApplePayCartSummaryItem.deferred(
        label: item.label,
        amount: amount,
        deferredDate: deferredDate,
      );
    case BillingApplePayFutureChargeItemKind.monthlyRecurring:
      return ApplePayCartSummaryItem.recurring(
        label: item.label,
        amount: amount,
        intervalUnit: ApplePayIntervalUnit.month,
        intervalCount: 1,
        startDate: item.startDate == null
            ? null
            : item.startDate!.millisecondsSinceEpoch ~/ 1000,
      );
    case BillingApplePayFutureChargeItemKind.immediate:
      return ApplePayCartSummaryItem.immediate(
        label: item.label,
        amount: amount,
      );
  }
}

List<ApplePayCartSummaryItem> _buildFutureApplePaySummaryItems(
  BillingApplePayFutureChargeConfig applePayConfig,
) {
  return applePayConfig.items
      .where((item) => item.amount > 0)
      .map(_buildApplePaySummaryItem)
      .toList(growable: false);
}

PaymentRequestType? _buildFutureApplePayRequest(
  BillingApplePayFutureChargeConfig applePayConfig,
  List<ApplePayCartSummaryItem> summaryItems,
) {
  if (applePayConfig.requestType !=
      BillingApplePayFutureChargeRequestType.recurring) {
    return null;
  }

  RecurringCartSummaryItem? recurringBillingItem;
  for (final item in summaryItems) {
    if (item is RecurringCartSummaryItem) {
      recurringBillingItem = item;
      break;
    }
  }

  if (recurringBillingItem == null) return null;

  return PaymentRequestType.recurring(
    description:
        (applePayConfig.requestDescription ?? recurringBillingItem.label)
            .trim(),
    managementUrl:
        (applePayConfig.managementUrl ?? _kApplePayManagementUrl).trim(),
    billing: recurringBillingItem,
  );
}

class _DelayedWebCardField extends StatefulWidget {
  const _DelayedWebCardField({
    required this.buttonColor,
    required this.isDarkMode,
    this.onReady,
    this.onCardChanged,
  });

  final Color buttonColor;
  final bool isDarkMode;
  final VoidCallback? onReady;
  final CardChangedCallback? onCardChanged;

  @override
  State<_DelayedWebCardField> createState() => _DelayedWebCardFieldState();
}

class _DelayedWebCardFieldState extends State<_DelayedWebCardField> {
  bool _showCardField = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() => _showCardField = true);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      widget.onReady?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_showCardField) {
      return SizedBox(
        height: 56.0,
        child: Align(
          alignment: Alignment.centerLeft,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            color: widget.buttonColor,
          ),
        ),
      );
    }

    return CardField(
      onCardChanged: widget.onCardChanged,
      decoration: InputDecoration(
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: widget.buttonColor,
            width: 2.0,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: widget.isDarkMode
                ? const Color(0xFF22282F)
                : const Color(0xFFE0E3E7),
            width: 2.0,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        fillColor: const Color(0xFFF1F4F8),
        filled: widget.isDarkMode,
      ),
      style: GoogleFonts.outfit(
        color: widget.isDarkMode ? Colors.white : const Color(0xFF101213),
        fontSize: 14,
      ),
    );
  }
}

Future<StripePaymentResponse> processStripePayment(
  BuildContext context, {
  required num amount,
  required String currency,
  required String customerEmail,
  String customerName = '',
  String description = '',
  bool allowGooglePay = false,
  bool allowApplePay = false,
  ThemeMode themeStyle = ThemeMode.system,
  Color? buttonColor,
  Color? buttonTextColor,
}) async {
  return _runStripeSerialized(() async {
    try {
      final amountCents = (amount.toDouble() * 100).round();
      await initializeStripe();

      final callName = _isProd ? 'initStripePayment' : 'initStripeTestPayment';
      final response = await makeCloudCall(
        callName,
        {
          'amount': amountCents,
          'currency': currency,
          'email': customerEmail,
          'name': customerName,
          'description': description,
        },
      );
      final success = response['success'] == true;
      if (!success || !response.containsKey('paymentId')) {
        return StripePaymentResponse(
            errorMessage: response['error'] ?? 'Unknown error occurred');
      }

      final paymentIntent = response['paymentIntent']?.toString() ?? '';
      final paymentId = response['paymentId']?.toString() ?? '';
      final customerId = response['customer']?.toString() ?? '';
      if (paymentIntent.isEmpty || paymentId.isEmpty) {
        return const StripePaymentResponse(
          errorMessage:
              'Dados de pagamento incompletos retornados pelo Stripe.',
        );
      }

      /// For web, display a payment sheet with a credit card form.
      if (kIsWeb) {
        return showWebPaymentSheet(
          context,
          paymentId: paymentId,
          customerId: customerId,
          paymentIntentSecret: paymentIntent,
          amount: amount,
          currency: currency,
          description: description,
          buttonColor: buttonColor,
          buttonTextColor: buttonTextColor,
          themeStyle: themeStyle,
        );
      }

      final canTryDirectApplePay = isiOS && allowApplePay;
      if (canTryDirectApplePay) {
        final supportsApplePay = await Stripe.instance.isPlatformPaySupported();
        if (supportsApplePay) {
          try {
            await _waitForStablePresentation(context);
            await Stripe.instance.confirmPlatformPayPaymentIntent(
              clientSecret: paymentIntent,
              confirmParams: PlatformPayConfirmParams.applePay(
                applePay: ApplePayParams(
                  merchantCountryCode: 'AU',
                  currencyCode: currency.toUpperCase(),
                  cartItems: [
                    ApplePayCartSummaryItem.immediate(
                      label: description.trim().isEmpty
                          ? 'MeuBR'
                          : description.trim(),
                      amount: amount.toStringAsFixed(2),
                    ),
                  ],
                ),
              ),
            );
            return StripePaymentResponse(
              paymentId: paymentId,
              customerId: customerId,
            );
          } on StripeException catch (e) {
            appLog('[Stripe] direct Apple Pay payment failed: $e');
            if (e.error.code == FailureCode.Canceled) {
              return StripePaymentResponse();
            }
          }
        }
      }

      /// For mobile, use the native Stripe payment sheet to pay.
      ///
      /// First, initialize payment using the Stripe payment sheet.
      if (!context.mounted) {
        return const StripePaymentResponse(
          errorMessage: 'Tela de pagamento não está mais ativa.',
        );
      }
      await _waitForStablePresentation(context);
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: response['paymentIntent'],
          merchantDisplayName: 'MeuBR',
          paymentMethodOrder: const ['card'],
          googlePay: allowGooglePay
              ? PaymentSheetGooglePay(
                  merchantCountryCode: 'AU',
                  currencyCode: currency,
                  testEnv: !_isProd,
                )
              : null,
          applePay: null,
          style: themeStyle,
          appearance: PaymentSheetAppearance(
            primaryButton: PaymentSheetPrimaryButtonAppearance(
              colors: PaymentSheetPrimaryButtonTheme(
                light: PaymentSheetPrimaryButtonThemeColors(
                  background: buttonColor,
                  text: buttonTextColor,
                ),
                dark: PaymentSheetPrimaryButtonThemeColors(
                  background: buttonColor,
                  text: buttonTextColor,
                ),
              ),
            ),
          ),
        ),
      );

      /// Then show the payment sheet and confirm payment.
      if (!context.mounted) {
        return const StripePaymentResponse(
          errorMessage: 'Tela de pagamento não está mais ativa.',
        );
      }
      await _waitForStablePresentation(context);
      await Stripe.instance.presentPaymentSheet();

      /// Finally, return the completed payment id to for record keeping.
      return StripePaymentResponse(
        paymentId: paymentId,
        customerId: customerId,
      );
    } catch (e) {
      appLog('[Stripe] processStripePayment error: $e');
      if (e is StripeException && e.error.code == FailureCode.Canceled) {
        return StripePaymentResponse();
      }
      return StripePaymentResponse(
        errorMessage: _paymentErrorMessage(context),
      );
    }
  });
}

Future<StripeSetupResponse> processStripeSetupForFuturePayment(
  BuildContext context, {
  required String customerEmail,
  String customerName = '',
  bool allowApplePay = false,
  ThemeMode themeStyle = ThemeMode.system,
  BillingApplePayFutureChargeConfig? applePayConfig,
}) async {
  return _runStripeSerialized(() async {
    try {
      if (kIsWeb) {
        return const StripeSetupResponse(
          errorMessage:
              'Cadastro de cartão para cobrança futura ainda não suportado na versão web.',
        );
      }

      await initializeStripe();
      var response = await makeCloudCall(
        'initApprovalPaymentSetup',
        {
          'email': customerEmail,
          'name': customerName,
          'isProd': _isProd,
        },
      );
      if ((response['code'] ?? '').toString().trim() == 'not-found') {
        response = await makeCloudCall(
          'initBusinessTrialSetup',
          {
            'email': customerEmail,
            'name': customerName,
            'isProd': _isProd,
          },
        );
      }
      if (response['success'] != true) {
        return StripeSetupResponse(
          errorMessage: (response['error'] ??
                  response['message'] ??
                  'Erro ao iniciar cadastro de cobrança futura.')
              .toString(),
        );
      }

      final setupIntentClientSecret =
          (response['setupIntent'] ?? '').toString();
      final setupIntentId = (response['setupIntentId'] ?? '').toString();
      final ephemeralKey = (response['ephemeralKey'] ?? '').toString();
      final customerId = (response['customer'] ?? '').toString();
      if (setupIntentClientSecret.isEmpty ||
          setupIntentId.isEmpty ||
          ephemeralKey.isEmpty ||
          customerId.isEmpty) {
        return const StripeSetupResponse(
          errorMessage:
              'Dados de setup de pagamento incompletos retornados pelo Stripe.',
        );
      }

      if (!context.mounted) {
        return const StripeSetupResponse(
          errorMessage: 'Tela de pagamento não está mais ativa.',
        );
      }
      final canTryDirectApplePay =
          isiOS && allowApplePay && applePayConfig != null;
      if (canTryDirectApplePay) {
        final supportsApplePay = await Stripe.instance.isPlatformPaySupported();
        final summaryItems = _buildFutureApplePaySummaryItems(applePayConfig);
        final request =
            _buildFutureApplePayRequest(applePayConfig, summaryItems);
        if (supportsApplePay && summaryItems.isNotEmpty) {
          try {
            await _waitForStablePresentation(context);
            await Stripe.instance.confirmPlatformPaySetupIntent(
              clientSecret: setupIntentClientSecret,
              confirmParams: PlatformPayConfirmParams.applePay(
                applePay: ApplePayParams(
                  merchantCountryCode: 'AU',
                  currencyCode: applePayConfig.currencyCode.toUpperCase(),
                  cartItems: summaryItems,
                  request: request,
                ),
              ),
            );
            return StripeSetupResponse(
              setupIntentId: setupIntentId,
              customerId: customerId,
            );
          } on StripeException catch (e) {
            appLog('[Stripe] direct Apple Pay setup failed: $e');
            if (e.error.code == FailureCode.Canceled) {
              return const StripeSetupResponse();
            }
          }
        }
      }
      await _waitForStablePresentation(context);
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: setupIntentClientSecret,
          customerEphemeralKeySecret: ephemeralKey,
          customerId: customerId,
          merchantDisplayName: 'MeuBR',
          // Use native Apple Pay confirmation above so we can force AUD and
          // recurring request details. The fallback sheet stays card-only.
          applePay: null,
          style: themeStyle,
        ),
      );
      if (!context.mounted) {
        return const StripeSetupResponse(
          errorMessage: 'Tela de pagamento não está mais ativa.',
        );
      }
      await _waitForStablePresentation(context);
      await Stripe.instance.presentPaymentSheet();

      return StripeSetupResponse(
        setupIntentId: setupIntentId,
        customerId: customerId,
      );
    } catch (e) {
      appLog('[Stripe] processStripeSetupForFuturePayment error: $e');
      if (e is StripeException && e.error.code == FailureCode.Canceled) {
        return const StripeSetupResponse();
      }
      return StripeSetupResponse(
        errorMessage: _setupErrorMessage(context),
      );
    }
  });
}

Future<StripePaymentResponse> showWebPaymentSheet(
  BuildContext context, {
  required String paymentId,
  required String customerId,
  required String paymentIntentSecret,
  required num amount,
  required String currency,
  required String description,
  Color? buttonColor,
  Color? buttonTextColor,
  ThemeMode? themeStyle,
}) async {
  final response = await Navigator.of(context).push<StripePaymentResponse>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _WebStripePaymentPage(
        paymentId: paymentId,
        customerId: customerId,
        paymentIntentSecret: paymentIntentSecret,
        amount: amount.toDouble(),
        currency: currency,
        description: description,
        buttonColor: buttonColor,
        buttonTextColor: buttonTextColor,
        themeStyle: themeStyle,
      ),
    ),
  );
  // Return the payment response, or an empty response if the user canceled.
  return response ?? StripePaymentResponse();
}

class _WebStripePaymentPage extends StatefulWidget {
  const _WebStripePaymentPage({
    required this.paymentId,
    required this.customerId,
    required this.paymentIntentSecret,
    required this.amount,
    required this.currency,
    required this.description,
    required this.buttonColor,
    required this.buttonTextColor,
    required this.themeStyle,
  });

  final String paymentId;
  final String customerId;
  final String paymentIntentSecret;
  final double amount;
  final String currency;
  final String description;
  final Color? buttonColor;
  final Color? buttonTextColor;
  final ThemeMode? themeStyle;

  @override
  State<_WebStripePaymentPage> createState() => _WebStripePaymentPageState();
}

class _WebStripePaymentPageState extends State<_WebStripePaymentPage> {
  bool _cardReady = false;
  bool _isProcessing = false;
  bool _cardEventReceived = false;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = widget.themeStyle == null
        ? Theme.of(context).brightness == Brightness.dark
        : widget.themeStyle == ThemeMode.dark;
    final resolvedButtonColor =
        widget.buttonColor ?? FlutterFlowTheme.of(context).primary;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF101213)
          : FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: isDarkMode
            ? const Color(0xFF101213)
            : FlutterFlowTheme.of(context).secondaryBackground,
        elevation: 2.0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDarkMode
                ? Colors.white
                : FlutterFlowTheme.of(context).primary,
          ),
        ),
        title: Text(
          'Pagamento MeuBR',
          style: FlutterFlowTheme.of(context).titleLarge.override(
                fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                color: isDarkMode
                    ? Colors.white
                    : FlutterFlowTheme.of(context).primaryText,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleLargeIsCustom,
              ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520.0),
          child: Container(
            margin: const EdgeInsets.all(16.0),
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1D2429) : Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: isDarkMode
                    ? const Color(0xFF2A3238)
                    : FlutterFlowTheme.of(context).alternate,
                width: 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.description.isNotEmpty) ...[
                  Text(
                    widget.description,
                    style: GoogleFonts.outfit(
                      color: isDarkMode
                          ? const Color(0xFF95A1AC)
                          : const Color(0xFF57636C),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12.0),
                ],
                _DelayedWebCardField(
                  buttonColor: resolvedButtonColor,
                  isDarkMode: isDarkMode,
                  onReady: () {
                    if (!mounted) return;
                    if (_cardEventReceived) {
                      setState(() => _cardReady = true);
                    }
                  },
                  onCardChanged: (details) {
                    if (!mounted) return;
                    setState(() {
                      _cardEventReceived = true;
                      _cardReady = true;
                    });
                  },
                ),
                const SizedBox(height: 18.0),
                FFButtonWidget(
                  onPressed: (_cardReady && !_isProcessing)
                      ? () async {
                          setState(() => _isProcessing = true);
                          try {
                            final response =
                                await Stripe.instance.confirmPayment(
                              paymentIntentClientSecret:
                                  widget.paymentIntentSecret,
                              data: PaymentMethodParams.card(
                                paymentMethodData: PaymentMethodData(),
                              ),
                              options: PaymentMethodOptions(),
                            );
                            if (!mounted) return;
                            if (response.status ==
                                PaymentIntentsStatus.Succeeded) {
                              Navigator.of(context).pop(
                                StripePaymentResponse(
                                  paymentId: widget.paymentId,
                                  customerId: widget.customerId,
                                ),
                              );
                              return;
                            }
                            setState(() => _isProcessing = false);
                          } catch (e) {
                            if (!mounted) return;
                            if (e is StripeException &&
                                e.error.code == FailureCode.Canceled) {
                              Navigator.of(context).pop(
                                StripePaymentResponse(),
                              );
                              return;
                            }
                            Navigator.of(context).pop(
                              StripePaymentResponse(
                                errorMessage: _paymentErrorMessage(context),
                              ),
                            );
                          }
                        }
                      : null,
                  text: _isProcessing
                      ? 'Processando...'
                      : 'Pay ${_displayAmount(widget.currency, widget.amount)}',
                  options: FFButtonOptions(
                    width: double.infinity,
                    height: 46.0,
                    color: resolvedButtonColor,
                    textStyle: GoogleFonts.outfit(
                      color: widget.buttonTextColor ?? Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    elevation: 2.0,
                    borderSide: const BorderSide(
                      color: Colors.transparent,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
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

String _displayAmount(String currency, double amount) {
  final digitFractions = currencyFractionDigits[currency.toUpperCase()] ?? 2;
  amount /= pow(10, digitFractions);
  return NumberFormat.simpleCurrency(name: currency).format(amount);
}
