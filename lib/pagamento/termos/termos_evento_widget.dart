import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/utils/event_publication_promo_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class TermosEventoWidget extends StatefulWidget {
  const TermosEventoWidget({super.key});

  static String routeName = 'termosEvento';
  static String routePath = '/termosEvento';

  @override
  State<TermosEventoWidget> createState() => _TermosEventoWidgetState();
}

class _TermosEventoWidgetState extends State<TermosEventoWidget> {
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
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: const Color(0xFFDFB23C),
          width: 0.075,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x567A7A7A),
            offset: Offset(0.0, 2.0),
            blurRadius: 8.0,
          ),
        ],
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

  Future<void> _handleContinue({
    required bool isFree,
    required String nome,
    required String descricao,
    required String data,
    required String imagem,
    required String site,
    required String organizerName,
    required String organizerInstagram,
    required String organizerImage,
    required String precoText,
    required String local,
    required String horario,
    required String endHorario,
    required String startDateTime,
    required String endDateTime,
    required String isMultiDayEvent,
    required String palavraschave,
    required bool homepage,
    required String? homepageType,
    required int? homepageDays,
    required String uploadedPromoImage,
    required String region,
    required String regionLabel,
  }) async {
    final normalizedPrice = (precoText.trim().isEmpty ? '0' : precoText)
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'[^0-9.]'), '');
    final basePrice = isFree ? '0' : normalizedPrice;
    final eventTrialMonths = isFree ? 0 : currentEventPublicationTrialMonths();

    context.pushNamed(
      ResumoPagamentoWidget.routeName,
      queryParameters: {
        'nome': nome,
        'categoria': isFree ? 'Evento gratuito' : 'Evento pago',
        'adType': 'Evento',
        'descricao': descricao,
        'data': data,
        'imagem': imagem,
        'site': site,
        'organizerName': organizerName,
        'organizerInstagram': organizerInstagram,
        'organizerImage': organizerImage,
        'preco': normalizedPrice,
        'local': local,
        'horario': horario,
        'endHorario': endHorario,
        'startDateTime': startDateTime,
        'endDateTime': endDateTime,
        'isMultiDayEvent': isMultiDayEvent,
        'palavraschave': palavraschave,
        'isFree': isFree.toString(),
        'homepage': homepage.toString(),
        'homepageType': homepage ? (homepageType ?? '') : '',
        'homepageDays': homepageDays?.toString() ?? '',
        'uploadedPromoImage': homepage ? uploadedPromoImage : '',
        'basePrice': basePrice,
        'eventTrialMonths': eventTrialMonths.toString(),
        'region': region,
        'regionLabel': regionLabel,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFree =
        GoRouterState.of(context).uri.queryParameters['isFree'] == 'true';
    final promotionalFreePublication =
        !isFree && isEventPublicationPromoActive();

    final nome = GoRouterState.of(context).uri.queryParameters['nome'] ?? '';

    final descricao =
        GoRouterState.of(context).uri.queryParameters['descricao'] ?? '';

    final data = GoRouterState.of(context).uri.queryParameters['data'] ?? '';

    final imagem =
        GoRouterState.of(context).uri.queryParameters['imagem'] ?? '';

    final site = GoRouterState.of(context).uri.queryParameters['site'] ?? '';
    final organizerName =
        GoRouterState.of(context).uri.queryParameters['organizerName'] ?? '';
    final organizerInstagram =
        GoRouterState.of(context).uri.queryParameters['organizerInstagram'] ??
            '';
    final organizerImage =
        GoRouterState.of(context).uri.queryParameters['organizerImage'] ?? '';

    final precoText =
        GoRouterState.of(context).uri.queryParameters['preco'] ?? '';

    final local = GoRouterState.of(context).uri.queryParameters['local'] ?? '';

    final horario =
        GoRouterState.of(context).uri.queryParameters['horario'] ?? '';
    final endHorario =
        GoRouterState.of(context).uri.queryParameters['endHorario'] ?? '';
    final startDateTime =
        GoRouterState.of(context).uri.queryParameters['startDateTime'] ?? '';
    final endDateTime =
        GoRouterState.of(context).uri.queryParameters['endDateTime'] ?? '';
    final isMultiDayEvent =
        GoRouterState.of(context).uri.queryParameters['isMultiDayEvent'] ??
            'false';

    final palavraschave =
        GoRouterState.of(context).uri.queryParameters['palavraschave'] ?? '';

    final homepage =
        GoRouterState.of(context).uri.queryParameters['homepage'] == 'true';
    final homepageType =
        GoRouterState.of(context).uri.queryParameters['homepageType'];
    final uploadedPromoImage =
        GoRouterState.of(context).uri.queryParameters['uploadedPromoImage'] ??
            '';
    final region =
        GoRouterState.of(context).uri.queryParameters['region'] ?? '';
    final regionLabel =
        GoRouterState.of(context).uri.queryParameters['regionLabel'] ?? '';

    final homepageDays = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['homepageDays'] ?? '',
    );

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
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        borderRadius: BorderRadius.circular(18.0),
                        border: Border.all(
                          color: const Color(0xFFDFB23C),
                          width: 0.075,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x567A7A7A),
                            offset: Offset(0.0, 2.0),
                            blurRadius: 8.0,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isFree
                                ? _t(
                                    'Publicação de evento gratuito',
                                    'Free event publication',
                                  )
                                : promotionalFreePublication
                                    ? _t(
                                        'Publicação promocional de evento',
                                        'Promotional event publication',
                                      )
                                : _t(
                                    'Publicação de evento pago',
                                    'Paid event publication',
                                  ),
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
                              isFree
                                  ? _t(
                                      'Análise antes da publicação',
                                      'Review before publication',
                                    )
                                  : promotionalFreePublication
                                      ? _t(
                                          '3 meses grátis por tempo limitado',
                                          '3 months free for a limited time',
                                        )
                                  : _t(
                                      'Taxa de publicação antes da divulgação',
                                      'Publication fee before promotion',
                                    ),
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
                            isFree
                                ? _t(
                                    'Eventos gratuitos também passam por aceite e análise antes da publicação na plataforma.',
                                    'Free events also go through validation and review before being published.',
                                  )
                                : promotionalFreePublication
                                    ? _t(
                                        'Durante a promoção atual, eventos pagos podem ser publicados sem taxa de publicação, mas continuam sujeitos à análise e aprovação da plataforma.',
                                        'During the current promotion, paid events can be published with no publication fee, but they remain subject to platform review and approval.',
                                      )
                                : _t(
                                    'Eventos pagos podem exigir confirmação da taxa de publicação antes de ficarem disponíveis na plataforma.',
                                    'Paid events may require confirmation of the publication fee before becoming available on the platform.',
                                  ),
                            style: FlutterFlowTheme.of(context).bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    _infoCard(
                      icon: Icons.verified_outlined,
                      title: _t('Autorização e veracidade',
                          'Authorization and accuracy'),
                      body: _t(
                        'Ao publicar um evento, você declara que possui autorização para divulgá-lo e que todas as informações fornecidas são verdadeiras.',
                        'By publishing an event, you confirm you are authorized to promote it and that all information provided is accurate.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.content_copy_outlined,
                      title: _t('Eventos duplicados', 'Duplicate events'),
                      body: _t(
                        'Um mesmo evento não pode ser publicado duas vezes por pessoas diferentes. A plataforma poderá recusar, suspender ou remover publicações duplicadas.',
                        'The same event cannot be published twice by different users. The platform may reject, suspend, or remove duplicate listings.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.fact_check_outlined,
                      title: _t('Eventos gratuitos e análise',
                          'Free events and review'),
                      body: _t(
                        'Quando um evento for informado como gratuito, a plataforma poderá realizar análise antes da publicação para verificar a autenticidade e a veracidade da informação.',
                        'When an event is marked as free, the platform may perform a review before publication to verify authenticity and accuracy.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.payments_outlined,
                      title: _t('Pagamento', 'Payment'),
                      body: isFree
                          ? _t(
                              'Eventos gratuitos não exigem pagamento, mas permanecem sujeitos à análise e aprovação da plataforma.',
                              'Free events do not require payment, but remain subject to platform review and approval.',
                            )
                          : promotionalFreePublication
                              ? _t(
                                  'Durante a promoção vigente, eventos pagos não exigem taxa de publicação pelos próximos 3 meses, mas seguem sujeitos à análise e aprovação da plataforma.',
                                  'During the current promotion, paid events do not require a publication fee for the next 3 months, but they remain subject to platform review and approval.',
                                )
                          : _t(
                              'Eventos pagos podem estar sujeitos a uma taxa única de publicação, conforme o formato e o período contratado. Quando aplicável, condições promocionais ou exceções serão informadas antes da confirmação.',
                              'Paid events may be subject to a one-time publication fee, depending on the contracted format and period. When applicable, promotional conditions or exceptions will be disclosed before confirmation.',
                            ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.rule_folder_outlined,
                      title:
                          _t('Suspensão e remoção', 'Suspension and removal'),
                      body: _t(
                        'A plataforma poderá suspender ou remover eventos com indícios de fraude, informações enganosas, denúncias relevantes ou descumprimento das regras da comunidade.',
                        'The platform may suspend or remove events with signs of fraud, misleading information, relevant complaints, or community guideline violations.',
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    _infoCard(
                      icon: Icons.person_outline,
                      title: _t(
                        'Responsabilidade do organizador',
                        'Organizer responsibility',
                      ),
                      body: _t(
                        'O organizador é responsável pela realização do evento, pelas informações publicadas e pela comunicação com participantes e interessados.',
                        'The organizer is responsible for the event execution, the published information, and communication with attendees and interested participants.',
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
                        'Li e aceito os termos de publicação, divulgação e condições aplicáveis ao evento.',
                        'I have read and accept the publication, promotion, and applicable event conditions.',
                      ),
                      style: FlutterFlowTheme.of(context).bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  FFButtonWidget(
                    onPressed: _accepted
                        ? () async {
                            await _handleContinue(
                              isFree: isFree,
                              nome: nome,
                              descricao: descricao,
                              data: data,
                              imagem: imagem,
                              site: site,
                              organizerName: organizerName,
                              organizerInstagram: organizerInstagram,
                              organizerImage: organizerImage,
                              precoText: precoText,
                              local: local,
                              horario: horario,
                              endHorario: endHorario,
                              startDateTime: startDateTime,
                              endDateTime: endDateTime,
                              isMultiDayEvent: isMultiDayEvent,
                              palavraschave: palavraschave,
                              homepage: homepage,
                              homepageType: homepageType,
                              homepageDays: homepageDays,
                              uploadedPromoImage: uploadedPromoImage,
                              region: region,
                              regionLabel: regionLabel,
                            );
                          }
                        : null,
                    text: isFree
                        ? _t('Aceitar e enviar', 'Accept and submit')
                        : _t('Continuar para pagamento', 'Continue to payment'),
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
