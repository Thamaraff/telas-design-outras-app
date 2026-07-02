import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class AnuncieBusinessWidget extends StatefulWidget {
  const AnuncieBusinessWidget({super.key});

  static String routeName = 'AnuncieBusiness';
  static String routePath = '/anuncieBusiness';

  @override
  State<AnuncieBusinessWidget> createState() => _AnuncieBusinessWidgetState();
}

class _AnuncieBusinessWidgetState extends State<AnuncieBusinessWidget> {
  String _t(String pt, String en) =>
      FFLocalizations.of(context).getVariableText(ptText: pt, enText: en);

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
            onPressed: () => context.safePop(),
          ),
          title: Text(
            _t('Anuncie Business', 'Advertise Business'),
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22.0),
                    decoration: AppCardStyles.highlightedCard(context),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 76.0,
                          height: 76.0,
                          decoration: BoxDecoration(
                            color: FlutterFlowTheme.of(context)
                                .primary
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(22.0),
                          ),
                          child: Icon(
                            Icons.storefront_outlined,
                            color: FlutterFlowTheme.of(context).primary,
                            size: 38.0,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        Text(
                          _t(
                            'Anuncie seu business localmente ou online, em uma região, no país inteiro ou em todos os países disponíveis no meuBR.',
                            'Advertise your business locally or online, in one region, across a whole country, or in every country available on meuBR.',
                          ),
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context)
                              .bodyLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodyLargeFamily,
                                color:
                                    FlutterFlowTheme.of(context).secondaryText,
                                letterSpacing: 0.0,
                                lineHeight: 1.4,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodyLargeIsCustom,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20.0),
                FFButtonWidget(
                  onPressed: () async {
                    context.pushNamed(EscolhaPlanoBusinessWidget.routeName);
                  },
                  text: _t('Cadastrar business', 'Register business'),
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
