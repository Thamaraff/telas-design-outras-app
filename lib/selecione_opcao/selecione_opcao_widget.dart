import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/navigation_ui_helper.dart';
import '/utils/event_publication_promo_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'selecione_opcao_model.dart';
export 'selecione_opcao_model.dart';

class SelecioneOpcaoWidget extends StatefulWidget {
  const SelecioneOpcaoWidget({super.key});

  static String routeName = 'SelecioneOpcao';
  static String routePath = '/SelecioneOpcao';

  @override
  State<SelecioneOpcaoWidget> createState() => _SelecioneOpcaoWidgetState();
}

class _SelecioneOpcaoWidgetState extends State<SelecioneOpcaoWidget> {
  late SelecioneOpcaoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SelecioneOpcaoModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contentBottomPadding = NavigationUiHelper.contentBottomPadding(
      context,
      hasBottomNavigationBar: true,
      extra: 20.0,
    );
    final t = FFLocalizations.of(context);
    final eventPromoActive = isEventPublicationPromoActive();
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        elevation: 2.0,
        automaticallyImplyLeading: false,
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
            NavigationUiHelper.handleBack(context);
          },
        ),
        title: Text(
          t.getVariableText(
            ptText: 'Anuncie no meuBR',
            enText: 'Advertise on meuBR',
          ),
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
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: child,
              ),
            );
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16.0,
              24.0,
              16.0,
              contentBottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 8.0),
                  child: Column(
                    children: [
                      Container(
                        width: 112.0,
                        height: 112.0,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Align(
                          alignment: Alignment.center,
                          widthFactor: 0.78,
                          heightFactor: 0.78,
                          child: Image.asset(
                            'assets/images/app_launcher_icon.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      SizedBox(height: 18.0),
                      Text(
                        t.getVariableText(
                          ptText: 'Anuncie no meuBR',
                          enText: 'Advertise on meuBR',
                        ),
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context)
                            .headlineMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .headlineMediumFamily,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .headlineMediumIsCustom,
                            ),
                      ),
                      SizedBox(height: 10.0),
                      Text(
                        t.getVariableText(
                          ptText:
                              'Divulgue seu negócio ou evento para a comunidade brasileira.',
                          enText:
                              'Promote your business or event to the Brazilian community.',
                        ),
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodyMediumFamily,
                              color: FlutterFlowTheme.of(context).secondaryText,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodyMediumIsCustom,
                            ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(10.0, 18.0, 10.0, 24.0),
                  child: Column(
                    children: [
                      Text(
                        t.getVariableText(
                          ptText: '3 MESES GRÁTIS',
                          enText: '3 FREE MONTHS',
                        ),
                        textAlign: TextAlign.center,
                        style:
                            FlutterFlowTheme.of(context).headlineSmall.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .headlineSmallFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontSize: 30.0,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.w800,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .headlineSmallIsCustom,
                                ),
                      ),
                      SizedBox(height: 10.0),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0x14D9A441),
                          borderRadius: BorderRadius.circular(999.0),
                        ),
                        child: Text(
                          t.getVariableText(
                            ptText: 'Oferta de lançamento',
                            enText: 'Launch offer',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodySmallFamily,
                                color: FlutterFlowTheme.of(context).primary,
                                letterSpacing: 0.3,
                                fontWeight: FontWeight.w600,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodySmallIsCustom,
                              ),
                        ),
                      ),
                      SizedBox(height: 14.0),
                      _SharedBenefitsSection(),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(18.0),
                  decoration: AppCardStyles.highlightedCard(context),
                  child: Column(
                    children: [
                      Icon(
                        Icons.storefront_outlined,
                        size: 40.0,
                        color: FlutterFlowTheme.of(context).primary,
                      ),
                      SizedBox(height: 10.0),
                      Text(
                        t.getVariableText(
                          ptText: 'Anuncie Business',
                          enText: 'Advertise Business',
                        ),
                        style: FlutterFlowTheme.of(context).titleLarge.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleLargeFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleLargeIsCustom,
                            ),
                      ),
                      SizedBox(height: 10.0),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context)
                              .primary
                              .withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          t.getVariableText(
                            ptText: 'Planos a partir de AUD \$7.99/mês',
                            enText: 'Plans from AUD \$7.99/month',
                          ),
                          style: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: FlutterFlowTheme.of(context).primary,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        t.getVariableText(
                          ptText:
                              'Divulgue seu business localmente ou online, em uma ou várias regiões.',
                          enText:
                              'Promote your business locally or online, in one or multiple regions.',
                        ),
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleSmallFamily,
                              color: const Color(0xFF7A7A7A),
                              fontSize: 15.0,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleSmallIsCustom,
                            ),
                      ),
                      SizedBox(height: 16.0),
                      FFButtonWidget(
                        onPressed: () async {
                          if (currentUserUid.isNotEmpty) {
                            context.pushNamed(
                                EscolhaPlanoBusinessWidget.routeName);
                          } else {
                            context.pushNamed(
                              LoginWidget.routeName,
                              queryParameters: {
                                'redirectTo':
                                    EscolhaPlanoBusinessWidget.routeName,
                              },
                            );
                          }
                        },
                        text: t.getVariableText(
                          ptText: 'Cadastrar business',
                          enText: 'Register business',
                        ),
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 48.0,
                          padding: EdgeInsets.all(0.0),
                          color: FlutterFlowTheme.of(context).primary,
                          textStyle: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: Colors.white,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                          elevation: 2.0,
                          borderSide: BorderSide(
                            color: Colors.transparent,
                            width: 1.0,
                          ),
                          borderRadius: BorderRadius.circular(14.0),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.0),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(18.0),
                  decoration: AppCardStyles.highlightedCard(context),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_outlined,
                        size: 40.0,
                        color: FlutterFlowTheme.of(context).primary,
                      ),
                      SizedBox(height: 10.0),
                      Text(
                        t.getVariableText(
                          ptText: 'Cadastre seu Evento',
                          enText: 'Register your Event',
                        ),
                        style: FlutterFlowTheme.of(context).titleLarge.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleLargeFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleLargeIsCustom,
                            ),
                      ),
                      SizedBox(height: 10.0),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0x14D9A441),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          t.getVariableText(
                            ptText: eventPromoActive
                                ? '3 meses grátis na publicação de eventos'
                                : '\$19.99 por publicação de evento',
                            enText: eventPromoActive
                                ? '3 months free for event publication'
                                : '\$19.99 per event publication',
                          ),
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: FlutterFlowTheme.of(context).primary,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        t.getVariableText(
                          ptText:
                              eventPromoActive
                                  ? 'Por tempo limitado, publique eventos pagos sem custo de publicação.'
                                  : 'Divulgue eventos gratuitos na plataforma sem custo de publicação.',
                          enText:
                              eventPromoActive
                                  ? 'For a limited time, publish paid events on the platform with no publication fee.'
                                  : 'Promote free events on the platform with no publication fee.',
                        ),
                        textAlign: TextAlign.center,
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleSmallFamily,
                              color: const Color(0xFF7A7A7A),
                              fontSize: 15.0,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleSmallIsCustom,
                            ),
                      ),
                      SizedBox(height: 16.0),
                      FFButtonWidget(
                        onPressed: () async {
                          if (currentUserUid.isNotEmpty) {
                            context.pushNamed(CadastrarEventoWidget.routeName);
                          } else {
                            context.pushNamed(
                              LoginWidget.routeName,
                              queryParameters: {
                                'redirectTo': CadastrarEventoWidget.routeName,
                              },
                            );
                          }
                        },
                        text: t.getVariableText(
                          ptText: 'Cadastrar evento',
                          enText: 'Register event',
                        ),
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 48.0,
                          padding: EdgeInsets.all(0.0),
                          color: FlutterFlowTheme.of(context).primary,
                          textStyle: FlutterFlowTheme.of(context)
                              .titleSmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleSmallFamily,
                                color: Colors.white,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleSmallIsCustom,
                              ),
                          elevation: 2.0,
                          borderSide: BorderSide(
                            color: Colors.transparent,
                            width: 1.0,
                          ),
                          borderRadius: BorderRadius.circular(14.0),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.0),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    t.getVariableText(
                      ptText:
                          'Escolha a opção de divulgação que melhor combina com o seu negócio ou evento.',
                      enText:
                          'Choose the promotion option that best fits your business or event.',
                    ),
                    textAlign: TextAlign.center,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SharedBenefitsSection extends StatelessWidget {
  const _SharedBenefitsSection();

  @override
  Widget build(BuildContext context) {
    final t = FFLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.getVariableText(
            ptText: 'Benefícios',
            enText: 'Benefits',
          ),
          style: FlutterFlowTheme.of(context).titleSmall.override(
                fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                color: FlutterFlowTheme.of(context).primaryText,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.0,
                useGoogleFonts:
                    !FlutterFlowTheme.of(context).titleSmallIsCustom,
              ),
        ),
        SizedBox(height: 8.0),
        _SharedBenefitItem(
          text: t.getVariableText(
            ptText: 'Divulgue seu negócio para a comunidade brasileira',
            enText: 'Promote your business to the Brazilian community',
          ),
        ),
        _SharedBenefitItem(
          text: t.getVariableText(
            ptText: 'Divulgue atualizações, ofertas e promoções do seu negócio',
            enText: 'Promote updates, offers, and promotions for your business',
          ),
        ),
        _SharedBenefitItem(
          text: t.getVariableText(
            ptText: 'Cancele quando quiser, sem taxa de cancelamento',
            enText: 'Cancel whenever you want, with no cancellation fee',
          ),
        ),
        _SharedBenefitItem(
          text: t.getVariableText(
            ptText:
                'Contrate divulgação em destaque na página principal do meuBR',
            enText: 'Purchase home page promotion on meuBR',
          ),
        ),
      ],
    );
  }
}

class _SharedBenefitItem extends StatelessWidget {
  const _SharedBenefitItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1.0),
            child: Icon(
              Icons.check_circle_rounded,
              size: 16.0,
              color: const Color(0xFFDFB23C),
            ),
          ),
          SizedBox(width: 6.0),
          Expanded(
            child: Text(
              text,
              style: FlutterFlowTheme.of(context).titleSmall.override(
                    fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                    color: FlutterFlowTheme.of(context).primaryText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleSmallIsCustom,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
