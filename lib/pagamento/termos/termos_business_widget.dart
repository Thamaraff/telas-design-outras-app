import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/app_card_styles.dart';
import '/utils/business_plan_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class TermosBusinessWidget extends StatefulWidget {
  const TermosBusinessWidget({super.key});

  static String routeName = 'termosBusiness';
  static String routePath = '/termosBusiness';

  @override
  State<TermosBusinessWidget> createState() => _TermosBusinessWidgetState();
}

class _TermosBusinessWidgetState extends State<TermosBusinessWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _accepted = false;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: FlutterFlowTheme.of(context).titleMedium.override(
            fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
            color: FlutterFlowTheme.of(context).primaryText,
            letterSpacing: 0.0,
            useGoogleFonts: !FlutterFlowTheme.of(context).titleMediumIsCustom,
          ),
    );
  }

  Widget _sectionBody(String text) {
    return Text(
      text,
      style: FlutterFlowTheme.of(context).bodyMedium.override(
            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
            color: FlutterFlowTheme.of(context).secondaryText,
            letterSpacing: 0.0,
            lineHeight: 1.4,
            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
          ),
    );
  }

  Widget _infoCard({
    required String title,
    required String body,
    IconData? icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: AppCardStyles.highlightedCard(
        context,
        color: FlutterFlowTheme.of(context).secondaryBackground,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              width: 42.0,
              height: 42.0,
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context)
                    .primary
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Icon(
                icon,
                color: FlutterFlowTheme.of(context).primary,
                size: 22.0,
              ),
            ),
            const SizedBox(width: 12.0),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(title),
                const SizedBox(height: 6.0),
                _sectionBody(body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = GoRouterState.of(context).uri.queryParameters;
    final nome = params['nome'] ?? _t('Anúncio Business', 'Business Ad');
    final categoria = params['categoria'] ?? '';
    final adType = params['adType'] ?? 'Business';
    final isFree = params['isFree'] ?? 'false';
    final homepage = params['homepage'] ?? 'false';
    final homepageType = params['homepageType'] ?? '';
    final homepageDays = params['homepageDays'] ?? '';
    final uploadedPromoImage = params['uploadedPromoImage'] ?? '';
    final hasGallery = params['hasGallery'] ?? 'false';
    final galleryImages = params['galleryImages'] ?? '[]';
    final horarioFuncionamento = params['horarioFuncionamento'] ?? '';
    final bannerImageUrl = params['bannerImageUrl'] ?? '';
    final bannerOffsetX = params['bannerOffsetX'] ?? '0';
    final bannerOffsetY = params['bannerOffsetY'] ?? '0';
    final bannerScale = params['bannerScale'] ?? '1';
    final basePrice = params['basePrice'] ?? '7.99';
    final descricao = params['descricao'] ?? '';
    final imagem = params['imagem'] ?? '';
    final site = params['site'] ?? '';
    final palavraschave = params['palavraschave'] ?? '';
    final telefone = params['telefone'] ?? '';
    final instagram = params['instagram'] ?? '';
    final local = params['local'] ?? '';
    final online = params['online'] ?? 'false';
    final latitude = params['latitude'] ?? '';
    final longitude = params['longitude'] ?? '';
    final reactivate = params['reactivate'] ?? 'false';
    final businessRef = params['businessRef'] ?? '';
    final stripeSubscriptionId = params['stripeSubscriptionId'] ?? '';
    final stripeCustomerId = params['stripeCustomerId'] ?? '';
    final region = params['region'] ?? '';
    final regionLabel = params['regionLabel'] ?? '';
    final businessType = params['businessType'] ?? 'local';
    final coverageType = params['coverageType'] ?? 'region';
    final planType = normalizeBusinessPlanType(params['planType']);
    final country = params['country'] ?? '';
    final countries = params['countries'] ?? '[]';
    final regions = params['regions'] ?? '[]';
    final coverageSummary = businessCoverageSummaryFromData(
      {
        'planType': planType,
        'coverageType': coverageType,
        'region': region,
        'regions': regions,
        'country': country,
        'countries': countries,
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
    final planOption = businessPlanOptionFromType(planType);
    final monthlyPrice = businessPlanPriceAud(planType).toStringAsFixed(2);

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        elevation: 2.0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: FlutterFlowTheme.of(context).primary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _t('Revisar e confirmar', 'Review and confirm'),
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18.0),
                      decoration: AppCardStyles.highlightedCard(
                        context,
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t(planOption.titlePt, planOption.titleEn),
                            style: FlutterFlowTheme.of(context).titleLarge,
                          ),
                          const SizedBox(height: 10.0),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0x14D9A441),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Text(
                              _t('3 meses grátis', '3 months free'),
                              style: FlutterFlowTheme.of(context)
                                  .titleSmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleSmallFamily,
                                    color: FlutterFlowTheme.of(context).primary,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleSmallIsCustom,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Text(
                            _t(
                              'Depois do período promocional, o plano selecionado passa para AUD \$$monthlyPrice por mês.',
                              'After the promotional period, the selected plan becomes AUD \$$monthlyPrice per month.',
                            ),
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            coverageSummary,
                            style: FlutterFlowTheme.of(context).bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    _infoCard(
                      icon: Icons.autorenew_rounded,
                      title: _t('Cobrança recorrente', 'Recurring billing'),
                      body: _t(
                        'Após os 3 meses promocionais, o plano de divulgação escolhido será renovado automaticamente por AUD \$$monthlyPrice por mês até que seja cancelado.',
                        'After the 3 promotional months, the selected promotion plan renews automatically at AUD \$$monthlyPrice per month until cancelled.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.credit_card_outlined,
                      title: _t(
                          'Autorização de cobrança', 'Billing authorization'),
                      body: _t(
                        'Ao prosseguir, você autoriza cobranças recorrentes referentes ao serviço mensal de divulgação contratado para manter a publicação comercial do seu negócio disponível na plataforma.',
                        'By continuing, you authorize recurring charges related to the contracted monthly promotion service to keep your business listing available on the platform.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.pause_circle_outline,
                      title: _t(
                          'Cancelamento e suspensão', 'Cancellation and pause'),
                      body: _t(
                        'Você pode cancelar ou suspender o serviço mensal de divulgação quando aplicável. O cancelamento impede cobranças futuras, mas não gera reembolso proporcional de um ciclo já iniciado.',
                        'You can cancel or pause the monthly promotion service when applicable. Cancellation stops future charges, but does not generate a prorated refund for an already-started cycle.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.rule_folder_outlined,
                      title:
                          _t('Análise e publicação', 'Review and publishing'),
                      body: _t(
                        'Sua publicação comercial pode passar por análise antes de ficar disponível na plataforma. O meuBR poderá suspender ou remover publicações com informações falsas, enganosas, duplicadas ou incompatíveis com as regras da comunidade.',
                        'Your business listing may go through review before becoming available on the platform. meuBR may suspend or remove listings with false, misleading, duplicate, or non-compliant information.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.person_outline,
                      title: _t(
                        'Responsabilidade do anunciante',
                        'Advertiser responsibility',
                      ),
                      body: _t(
                        'Você é responsável pela veracidade das informações, imagens, contatos e demais conteúdos publicados na divulgação do seu negócio.',
                        'You are responsible for the accuracy of the information, images, contact details, and other content published in the promotion of your business.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 20.0),
              decoration: BoxDecoration(
                color: FlutterFlowTheme.of(context).primaryBackground,
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8.0,
                    color: Color(0x12000000),
                    offset: Offset(0.0, -2.0),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _accepted,
                    onChanged: (value) {
                      setState(() => _accepted = value ?? false);
                    },
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      _t(
                        'Li e aceito os termos de uso e as condições do serviço de divulgação contratado.',
                        'I have read and accept the terms of use and the conditions of the contracted promotion service.',
                      ),
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  FFButtonWidget(
                    onPressed: _accepted
                        ? () {
                            context.pushNamed(
                              ResumoPagamentoWidget.routeName,
                              queryParameters: {
                                'nome': nome,
                                'categoria': categoria,
                                'adType': adType,
                                'isFree': isFree,
                                'homepage': homepage,
                                'homepageType': homepageType,
                                'homepageDays': homepageDays,
                                'uploadedPromoImage': uploadedPromoImage,
                                'hasGallery': hasGallery,
                                'galleryImages': galleryImages,
                                'horarioFuncionamento': horarioFuncionamento,
                                'bannerImageUrl': bannerImageUrl,
                                'bannerOffsetX': bannerOffsetX,
                                'bannerOffsetY': bannerOffsetY,
                                'bannerScale': bannerScale,
                                'basePrice': basePrice,
                                'descricao': descricao,
                                'imagem': imagem,
                                'site': site,
                                'palavraschave': palavraschave,
                                'telefone': telefone,
                                'instagram': instagram,
                                'local': local,
                                'online': online,
                                'latitude': latitude,
                                'longitude': longitude,
                                'reactivate': reactivate,
                                'businessRef': businessRef,
                                'stripeSubscriptionId': stripeSubscriptionId,
                                'stripeCustomerId': stripeCustomerId,
                                'region': region,
                                'regionLabel': regionLabel,
                                'businessType': businessType,
                                'coverageType': coverageType,
                                'planType': planType,
                                'country': country,
                                'countries': countries,
                                'regions': regions,
                              },
                            );
                          }
                        : null,
                    text: _t('Continuar para pagamento', 'Continue to payment'),
                    options: FFButtonOptions(
                      width: double.infinity,
                      height: 50.0,
                      color: FlutterFlowTheme.of(context).primary,
                      disabledColor: FlutterFlowTheme.of(context).alternate,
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
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
