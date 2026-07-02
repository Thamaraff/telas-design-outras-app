import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/utils/business_plan_utils.dart';
import '/utils/region_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class EscolhaPlanoBusinessWidget extends StatefulWidget {
  const EscolhaPlanoBusinessWidget({super.key});

  static String routeName = 'EscolhaPlanoBusiness';
  static String routePath = '/escolhaPlanoBusiness';

  @override
  State<EscolhaPlanoBusinessWidget> createState() =>
      _EscolhaPlanoBusinessWidgetState();
}

class _EscolhaPlanoBusinessWidgetState
    extends State<EscolhaPlanoBusinessWidget> {
  String _t(String pt, String en) =>
      FFLocalizations.of(context).getVariableText(ptText: pt, enText: en);

  bool _isPlanComingSoon(BusinessPlanOption option) {
    return option.planType == kBusinessPlanOnlineNational;
  }

  Future<void> _selectPlan(BusinessPlanOption option) async {
    final selectedRegion = normalizeRegionSlug(FFAppState().selectedRegion);
    final fields = businessCoverageFieldsForPlan(
      planType: option.planType,
      selectedRegion: selectedRegion,
    );
    context.pushNamed(
      CadastrarBusinessWidget.routeName,
      queryParameters: serializeBusinessPlanQueryParameters(fields),
    );
  }

  Widget _planCard(BusinessPlanOption option) {
    final isComingSoon = _isPlanComingSoon(option);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22.0, 24.0, 22.0, 22.0),
      decoration: AppCardStyles.highlightedCard(
        context,
        color: FlutterFlowTheme.of(context).secondaryBackground,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isComingSoon) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                color:
                    FlutterFlowTheme.of(context).primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999.0),
              ),
              child: Text(
                _t('Em breve', 'Coming soon'),
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                      color: FlutterFlowTheme.of(context).primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodySmallIsCustom,
                    ),
              ),
            ),
            const SizedBox(height: 14.0),
          ],
          Text(
            _t(option.titlePt, option.titleEn),
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  color: isComingSoon
                      ? FlutterFlowTheme.of(context).secondaryText
                      : FlutterFlowTheme.of(context).primaryText,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10.0),
          Text(
            _t(option.descriptionPt, option.descriptionEn),
            style: FlutterFlowTheme.of(context).bodyMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                  color: FlutterFlowTheme.of(context).secondaryText,
                  letterSpacing: 0.0,
                  lineHeight: 1.35,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
            decoration: BoxDecoration(
              color:
                  FlutterFlowTheme.of(context).primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999.0),
            ),
            child: Text(
              _t(option.coveragePt, option.coverageEn),
              style: FlutterFlowTheme.of(context).bodySmall.override(
                    fontFamily: FlutterFlowTheme.of(context).bodySmallFamily,
                    color: isComingSoon
                        ? FlutterFlowTheme.of(context).secondaryText
                        : FlutterFlowTheme.of(context).primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).bodySmallIsCustom,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 18.0),
          Text(
            'AUD \$${option.monthlyPriceAud.toStringAsFixed(2)}/mês',
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
                  color: isComingSoon
                      ? FlutterFlowTheme.of(context).secondaryText
                      : FlutterFlowTheme.of(context).primaryText,
                  fontSize: 22.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleMediumIsCustom,
                ),
            textAlign: TextAlign.center,
          ),
          if (!isComingSoon) ...[
            const SizedBox(height: 18.0),
            Align(
              alignment: Alignment.center,
              child: FFButtonWidget(
                onPressed: () => _selectPlan(option),
                text: _t('Selecionar', 'Select'),
                options: FFButtonOptions(
                  width: 240.0,
                  height: 48.0,
                  color: FlutterFlowTheme.of(context).primary,
                  textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        color: Colors.white,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                  elevation: 1.5,
                  borderSide: const BorderSide(
                    color: Colors.transparent,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(14.0),
                ),
              ),
            ),
          ],
        ],
      ),
    );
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
            _t('Anuncie o seu negócio', 'Advertise your business'),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  color: FlutterFlowTheme.of(context).primaryText,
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
            padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 140.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(
                    'Selecione o plano ideal para o alcance do seu business.',
                    'Select the ideal plan for your business reach.',
                  ),
                  style: FlutterFlowTheme.of(context).titleSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleSmallFamily,
                        color: FlutterFlowTheme.of(context).primaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleSmallIsCustom,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18.0),
                ...selectableBusinessPlanOptions().map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: _planCard(option),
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
