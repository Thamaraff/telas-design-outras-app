import '/backend/backend.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/stripe/stripe_mode.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class ReativarAnuncioWidget extends StatefulWidget {
  const ReativarAnuncioWidget({
    super.key,
    this.businessRef,
    this.eventRef,
  });

  final DocumentReference? businessRef;
  final DocumentReference? eventRef;

  static String routeName = 'ReativarAnuncio';
  static String routePath = '/reativarAnuncio';

  @override
  State<ReativarAnuncioWidget> createState() => _ReativarAnuncioWidgetState();
}

class _ReativarAnuncioWidgetState extends State<ReativarAnuncioWidget> {
  bool _isLoading = false;

  DocumentReference? get _targetRef => widget.businessRef ?? widget.eventRef;

  DateTime? _parsePeriodEnd(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) {
      if (value > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    if (value is num) {
      final intValue = value.toInt();
      if (intValue > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(intValue);
      }
      return DateTime.fromMillisecondsSinceEpoch(intValue * 1000);
    }
    if (value is String && value.trim().isNotEmpty) {
      final parsedInt = int.tryParse(value.trim());
      if (parsedInt != null) {
        if (parsedInt > 1000000000000) {
          return DateTime.fromMillisecondsSinceEpoch(parsedInt);
        }
        return DateTime.fromMillisecondsSinceEpoch(parsedInt * 1000);
      }
      return DateTime.tryParse(value.trim());
    }
    return null;
  }

  DateTime? _readCurrentEnd(Map<String, dynamic> data) {
    const keys = [
      'activeUntil',
      'currentPeriodEnd',
      'periodEnd',
      'subscriptionCurrentPeriodEnd',
      'billingPeriodEnd',
      'expiresAt',
      'expirationDate',
      'expiryDate',
    ];

    for (final key in keys) {
      final parsed = _parsePeriodEnd(data[key]);
      if (parsed != null) return parsed;
    }
    return null;
  }

  bool _isCancelScheduledStatus(String? rawStatus) {
    final status = (rawStatus ?? '').toLowerCase().trim();
    return status == 'cancel_scheduled' || status == 'pause_scheduled';
  }

  Future<void> _openEditFlow() async {
    if (widget.eventRef != null) {
      context.pushNamed(
        EditarEventWidget.routeName,
        queryParameters: {
          'eventDetailsRef': serializeParam(
            widget.eventRef,
            ParamType.DocumentReference,
          ),
        }.withoutNulls,
      );
      return;
    }

    context.pushNamed(
      EditarBusinessWidget.routeName,
      queryParameters: {
        'businessRef': serializeParam(
          widget.businessRef,
          ParamType.DocumentReference,
        ),
        'reactivate': serializeParam(
          true,
          ParamType.bool,
        ),
      }.withoutNulls,
    );
  }

  Future<void> _handleReactivate() async {
    if (_isLoading || _targetRef == null) return;
    setState(() => _isLoading = true);

    try {
      final snap = await _targetRef!.get();
      if (!snap.exists) {
        throw Exception('Anúncio não encontrado.');
      }
      final data = (snap.data() as Map<String, dynamic>? ?? {});
      final status = data['status'] as String?;
      final stripeSubscriptionId =
          (data['stripeSubscriptionId'] as String?)?.trim() ?? '';
      final activeUntil = _readCurrentEnd(data);
      final hasPeriodActive =
          activeUntil != null && activeUntil.isAfter(DateTime.now());

      if (widget.businessRef != null &&
          _isCancelScheduledStatus(status) &&
          stripeSubscriptionId.isNotEmpty &&
          hasPeriodActive) {
        final response = await makeCloudCall(
          'resumeBusinessSubscriptionCancel',
          {
            'stripeSubscriptionId': stripeSubscriptionId,
            'isProd': stripeIsProdMode(),
          },
        );

        if (response['success'] != true) {
          final message = (response['error'] ??
                  response['message'] ??
                  'Não foi possível reativar no Stripe.')
              .toString();
          throw Exception(message);
        }

        final endFromStripe = _parsePeriodEnd(
              response['currentPeriodEndMs'] ??
                  response['currentPeriodEnd'] ??
                  response['currentPeriodEndSeconds'],
            ) ??
            activeUntil;

        final updateData = <String, dynamic>{
          'status': 'active',
          'pauseRequested': false,
          'pauseReason': FieldValue.delete(),
          'pauseNote': FieldValue.delete(),
          'pausedAt': FieldValue.delete(),
          'reactivatedAt': FieldValue.serverTimestamp(),
        };
        updateData['activeUntil'] = endFromStripe;
        updateData['currentPeriodEnd'] = endFromStripe;

        await _targetRef!.update(updateData);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anúncio reativado com sucesso.')),
        );
        context.goNamed(MeusservicosWidget.routeName);
        return;
      }

      await _openEditFlow();
    } catch (e) {
      appLog('Erro ao reativar anúncio: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível reativar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          elevation: 2.0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
            ),
            onPressed: () => context.safePop(),
          ),
          title: Text(
            'Reativar anúncio',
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
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).secondaryBackground,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: FlutterFlowTheme.of(context).alternate,
                  width: 1.0,
                ),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8.0,
                    color: Color(0x12000000),
                    offset: Offset(0.0, 3.0),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Você está iniciando a reativação do seu anúncio.',
                    style: FlutterFlowTheme.of(context).bodyMedium,
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    'Você poderá revisar suas informações antes de continuar para um novo pagamento.',
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          color: FlutterFlowTheme.of(context).secondaryText,
                          letterSpacing: 0.0,
                          lineHeight: 1.35,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                  const SizedBox(height: 18.0),
                  FFButtonWidget(
                    onPressed: _isLoading ? null : _handleReactivate,
                    text: _isLoading ? 'Processando...' : 'Revisar e continuar',
                    options: FFButtonOptions(
                      width: double.infinity,
                      height: 50.0,
                      color: FlutterFlowTheme.of(context).primary,
                      textStyle: FlutterFlowTheme.of(context)
                          .titleSmall
                          .override(
                            fontFamily:
                                FlutterFlowTheme.of(context).titleSmallFamily,
                            color: Colors.white,
                            letterSpacing: 0.0,
                            useGoogleFonts: !FlutterFlowTheme.of(context)
                                .titleSmallIsCustom,
                          ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
