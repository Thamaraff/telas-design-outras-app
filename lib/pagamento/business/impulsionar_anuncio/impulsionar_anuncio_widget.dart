import '/backend/firebase_storage/storage.dart';
import '/backend/backend.dart';
import '/pagamento/business/adjust_banner/adjust_banner_widget.dart';
import '/flutter_flow/app_card_styles.dart';
import '/flutter_flow/permissions_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/index.dart';
import '/utils/business_plan_utils.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class ImpulsionarAnuncioWidget extends StatefulWidget {
  const ImpulsionarAnuncioWidget({
    super.key,
    required this.businessRef,
    this.onlinePresentation = false,
  });

  final DocumentReference? businessRef;
  final bool onlinePresentation;

  static String routeName = 'impulsionarAnuncio';
  static String routePath = '/impulsionarAnuncio';

  @override
  State<ImpulsionarAnuncioWidget> createState() =>
      _ImpulsionarAnuncioWidgetState();
}

class _ImpulsionarAnuncioWidgetState extends State<ImpulsionarAnuncioWidget> {
  String? _type;
  int? _days;
  bool _isUploadingPromoImage = false;
  String _uploadedPromoImageUrl = '';
  double? _promoImageWidth;
  double? _promoImageHeight;
  String? _promoImageValidationMessage;
  double _promoOffsetX = 0.0;
  double _promoOffsetY = 0.0;
  double _promoScale = 1.0;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  String _planTitle(String planType) => businessPlanTitle(
        planType,
        english: !FFLocalizations.of(context)
            .languageCode
            .toLowerCase()
            .startsWith('pt'),
      );

  String _coverageSummary(ProfissionaisRecord business) {
    final data = business.snapshotData;
    return businessCoverageSummaryFromData(
      {
        'planType': (data['planType'] ?? '').toString(),
        'coverageType': (data['coverageType'] ?? '').toString(),
        'country': (data['country'] ?? '').toString(),
        'countries': data['countries'] ?? const <String>[],
        'region': (data['region'] ?? '').toString(),
        'regions': data['regions'] ?? const <String>[],
      },
      english: !FFLocalizations.of(context)
          .languageCode
          .toLowerCase()
          .startsWith('pt'),
    );
  }

  String _pageTitle(bool online) => online
      ? _t('Divulgação adicional online', 'Online additional promotion')
      : _t('Divulgação adicional', 'Additional promotion');

  String _headline(bool online) => online
      ? _t(
          'Amplie a divulgação do seu business online',
          'Expand the promotion of your online business',
        )
      : _t(
          'Amplie a divulgação do seu negócio',
          'Expand the promotion of your business',
        );

  String _intro(bool online) => online
      ? _t(
          'Escolha um destaque adicional para o seu business online. Os valores abaixo já consideram a cobertura e o plano do seu anúncio online.',
          'Choose an additional placement for your online business. The prices below already reflect your online plan and coverage.',
        )
      : _t(
          'Contrate divulgação de destaque na página principal do meuBR para alcançar novos clientes.',
          'Purchase home page promotion on meuBR to reach new customers.',
        );

  List<String> _normalBullets(bool online) => [
        online
            ? _t(
                'Divulgação do seu business online nos espaços promocionais da página principal dentro da cobertura do seu plano.',
                'Promotion of your online business in home page promotional slots across your plan coverage.',
              )
            : _t(
                'Divulgação do seu negócio em espaço promocional na página principal do meuBR.',
                'Promotion of your business in a promotional space on the meuBR home page.',
              ),
      ];

  List<String> _bannerBullets(bool online) => [
        online
            ? _t(
                'Banner rotativo na homepage para as regiões cobertas pelo seu plano online.',
                'Rotating homepage banner across the regions covered by your online plan.',
              )
            : _t(
                'Divulgação do seu negócio em banner promocional na página principal do meuBR',
                'Promotion of your business in a promotional banner on the meuBR home page',
              ),
      ];

  String _scheduleDescription(bool online) => online
      ? _t(
          'A data e hora de início dependem da disponibilidade dos espaços promocionais em cada região da cobertura do seu plano. O período contratado começa a contar quando a campanha entrar no ar em cada região aprovada. Você pode acompanhar tudo em “Meus anúncios”.',
          'Start times depend on promotional slot availability in each region covered by your plan. Your selected duration starts when the campaign goes live in each approved region. You can track everything in “My Ads”.',
        )
      : _t(
          'A data e hora de início da campanha dependem da disponibilidade dos espaços promocionais no período selecionado. O período contratado começa a contar somente quando sua publicação estiver disponível na página principal. Você pode acompanhar o agendamento da sua campanha a qualquer momento em “Meus anúncios”.',
          'Campaign start times depend on promotional slot availability for the selected period. Your selected duration begins only when your publication is available on the home page. You can track your campaign schedule anytime in “My Ads”.',
        );

  bool _isBannerImageSpecValid({
    required double width,
    required double height,
  }) {
    if (width < 1200 || height < 400) return false;
    if (width <= height) return false;
    final ratio = width / height;
    return ratio >= 2.6 && ratio <= 3.4;
  }

  Future<MediaDimensions?> _resolveDimensions(SelectedFile file) async {
    if (file.dimensions?.width != null && file.dimensions?.height != null) {
      return file.dimensions;
    }
    try {
      final decoded = await decodeImageFromList(file.bytes);
      return MediaDimensions(
        width: decoded.width.toDouble(),
        height: decoded.height.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickPromoBannerImage() async {
    if (!kIsWeb) {
      await requestPermission(photoLibraryPermission);
    }

    final selectedMedia = await selectMedia(
      maxWidth: 1600.0,
      maxHeight: 900.0,
      imageQuality: 95,
      mediaSource: MediaSource.photoGallery,
      multiImage: false,
      includeDimensions: true,
    );

    if (selectedMedia == null ||
        selectedMedia.isEmpty ||
        !selectedMedia
            .every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }

    safeSetState(() => _isUploadingPromoImage = true);
    try {
      final first = selectedMedia.first;
      final dimensions = await _resolveDimensions(first);
      final width = dimensions?.width;
      final height = dimensions?.height;
      if (width == null || height == null) {
        safeSetState(() {
          _promoImageValidationMessage = _t(
              'Não foi possível validar as dimensões da imagem. Tente outra imagem.',
              'Could not validate image dimensions. Please try another image.');
        });
      }

      if (width != null &&
          height != null &&
          !_isBannerImageSpecValid(width: width, height: height)) {
        safeSetState(() {
          _promoImageWidth = width;
          _promoImageHeight = height;
          _promoImageValidationMessage = _t(
              'Sua imagem não está no formato ideal de banner e pode ser recortada ou ajustada na exibição final.',
              'Your image is not in the ideal banner format and may be cropped or adjusted in the final display.');
        });
      }
      final url = await uploadData(first.storagePath, first.bytes);
      if (url != null && url.trim().isNotEmpty) {
        safeSetState(() {
          _uploadedPromoImageUrl = url.trim();
          _promoImageWidth = width;
          _promoImageHeight = height;
          _promoOffsetX = 0.0;
          _promoOffsetY = 0.0;
          _promoScale = 1.0;
          if (width != null &&
              height != null &&
              _isBannerImageSpecValid(width: width, height: height)) {
            _promoImageValidationMessage = null;
          }
        });
      }
    } finally {
      if (mounted) {
        safeSetState(() => _isUploadingPromoImage = false);
      }
    }
  }

  Future<void> _editPromoBanner() async {
    final imageUrl = _uploadedPromoImageUrl.trim();
    if (imageUrl.isEmpty) return;

    final adjustment = await Navigator.of(context).push<BannerAdjustmentResult>(
      MaterialPageRoute(
        builder: (_) => AdjustBannerWidget(
          imageProvider: NetworkImage(imageUrl),
          initialOffsetX: _promoOffsetX,
          initialOffsetY: _promoOffsetY,
          initialScale: _promoScale,
        ),
      ),
    );
    if (adjustment == null) return;

    safeSetState(() {
      _promoOffsetX = adjustment.offsetX;
      _promoOffsetY = adjustment.offsetY;
      _promoScale = adjustment.scale;
    });
  }

  Widget _planCard({
    required String typeKey,
    required String title,
    required List<String> bullets,
    required IconData icon,
  }) {
    final isSelected = _type == typeKey;
    return InkWell(
      borderRadius: BorderRadius.circular(14.0),
      onTap: () => setState(() {
        _type = typeKey;
        if (typeKey != 'banner') {
          _promoImageValidationMessage = null;
          _promoImageWidth = null;
          _promoImageHeight = null;
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14.0),
        decoration: AppCardStyles.highlightedCard(
          context,
          color: isSelected
              ? const Color(0xFFFFF3E0)
              : FlutterFlowTheme.of(context).secondaryBackground,
        ).copyWith(
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE58A00)
                : AppCardStyles.borderColor,
            width: isSelected ? 1.1 : AppCardStyles.borderWidth,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? const Color(0xFFE58A00)
                      : FlutterFlowTheme.of(context).secondaryText,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    title,
                    style: FlutterFlowTheme.of(context).titleMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleMediumFamily,
                          color: FlutterFlowTheme.of(context).primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleMediumIsCustom,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            ...bullets.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Text(
                  '• $item',
                  style: FlutterFlowTheme.of(context).bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _durationChip({
    required int value,
    required String label,
  }) {
    final selected = _days == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: _type == null ? null : (_) => setState(() => _days = value),
      selectedColor: const Color(0xFFFFD9A3),
      backgroundColor: const Color(0xFFF1F3F4),
      side: BorderSide(
        color: selected ? const Color(0xFFE58A00) : const Color(0xFFD7DCE0),
        width: selected ? 1.2 : 1.0,
      ),
      labelStyle: FlutterFlowTheme.of(context).bodyMedium.override(
            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
            color: selected ? const Color(0xFF8A4B00) : const Color(0xFF4B5563),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.0,
            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
          ),
    );
  }

  String _durationLabel(
    String planType,
    int days, {
    bool onlinePricing = false,
  }) {
    final type = _type ?? 'normal';
    final price = businessHighlightPriceAud(
      planType: planType,
      type: type,
      days: days,
    );
    return _t(
      '$days dias — ${onlinePricing ? 'AUD ' : ''}\$${price.toStringAsFixed(2)}',
      '$days days — ${onlinePricing ? 'AUD ' : ''}\$${price.toStringAsFixed(2)}',
    );
  }

  Future<void> _continue() async {
    if (widget.businessRef == null) return;
    if (_type == null || _days == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t(
            'Selecione o tipo de destaque e a duração da campanha.',
            'Select placement type and campaign duration.',
          )),
        ),
      );
      return;
    }
    if (_type == 'banner' && _uploadedPromoImageUrl.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t(
            'Envie uma imagem de banner da homepage antes de continuar.',
            'Upload a homepage banner image before continuing.',
          )),
        ),
      );
      return;
    }
    context.pushNamed(
      ResumoImpulsionamentoWidget.routeName,
      queryParameters: {
        'businessRef': serializeParam(
          widget.businessRef,
          ParamType.DocumentReference,
        ),
        'homepageType': serializeParam(_type, ParamType.String),
        'homepageDays': serializeParam(_days, ParamType.int),
        'uploadedPromoImage': serializeParam(
          _type == 'banner' ? _uploadedPromoImageUrl : '',
          ParamType.String,
        ),
        'creativeOffsetX': serializeParam(
          _type == 'banner' ? _promoOffsetX : 0.0,
          ParamType.double,
        ),
        'creativeOffsetY': serializeParam(
          _type == 'banner' ? _promoOffsetY : 0.0,
          ParamType.double,
        ),
        'creativeScale': serializeParam(
          _type == 'banner' ? _promoScale : 1.0,
          ParamType.double,
        ),
      }.withoutNulls,
    );
  }

  @override
  Widget build(BuildContext context) {
    final homepageBannerAspectRatio =
        (MediaQuery.sizeOf(context).width / 210.0).clamp(1.4, 2.4).toDouble();

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        leading: IconButton(
          onPressed: () => context.safePop(),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: FlutterFlowTheme.of(context).primary,
          ),
        ),
        title: Text(
          _pageTitle(widget.onlinePresentation),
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
        child: StreamBuilder<ProfissionaisRecord>(
          stream: widget.businessRef == null
              ? null
              : ProfissionaisRecord.getDocument(widget.businessRef!),
          builder: (context, snapshot) {
            if (widget.businessRef != null && !snapshot.hasData) {
              return Center(
                child: SizedBox(
                  width: 42.0,
                  height: 42.0,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      FlutterFlowTheme.of(context).primary,
                    ),
                  ),
                ),
              );
            }
            final planType = snapshot.hasData
                ? normalizeBusinessPlanType(
                    (snapshot.data!.snapshotData['planType'] ?? '').toString(),
                  )
                : kBusinessPlanLocal;
            final currentBusiness = snapshot.data;
            final useOnlinePresentation =
                widget.onlinePresentation || isOnlineBusinessPlan(planType);
            final coverageSummary = currentBusiness != null
                ? _coverageSummary(currentBusiness)
                : '';
            return ListView(
              padding: EdgeInsets.fromLTRB(
                16.0,
                16.0,
                16.0,
                120.0 + MediaQuery.of(context).padding.bottom,
              ),
              children: [
                Text(
                  _headline(useOnlinePresentation),
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).headlineSmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).headlineSmallFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).headlineSmallIsCustom,
                      ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  _intro(useOnlinePresentation),
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodyMediumFamily,
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                      ),
                ),
                const SizedBox(height: 16.0),
                if (useOnlinePresentation && currentBusiness != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: AppCardStyles.highlightedCard(
                      context,
                      color: const Color(0xFFF6FAF7),
                    ).copyWith(
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('Plano online atual', 'Current online plan'),
                          style: FlutterFlowTheme.of(context)
                              .titleMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleMediumFamily,
                                color: FlutterFlowTheme.of(context).primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleMediumIsCustom,
                              ),
                        ),
                        const SizedBox(height: 10.0),
                        Text(
                          '${_t('Plano', 'Plan')}: ${_planTitle(planType)}',
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          '${_t('Cobertura', 'Coverage')}: $coverageSummary',
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          _t(
                            'Os valores abaixo já estão ajustados para o seu business online.',
                            'The prices below are already adjusted for your online business.',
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
                    ),
                  ),
                  const SizedBox(height: 16.0),
                ],
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: AppCardStyles.highlightedCard(context).copyWith(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _headline(useOnlinePresentation),
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 10.0),
                      _planCard(
                        typeKey: 'normal',
                        title: _t(
                          'Divulgação na página principal',
                          'Home page promotion',
                        ),
                        icon: Icons.auto_awesome_outlined,
                        bullets: _normalBullets(useOnlinePresentation),
                      ),
                      const SizedBox(height: 14.0),
                      _planCard(
                        typeKey: 'banner',
                        title: _t('Banner Principal da Plataforma 🔥',
                            'Homepage banner 🔥'),
                        icon: Icons.campaign_outlined,
                        bullets: _bannerBullets(useOnlinePresentation),
                      ),
                      const SizedBox(height: 16.0),
                      Text(
                        _t('Duração', 'Duration'),
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 10.0),
                      Wrap(
                        spacing: 10.0,
                        runSpacing: 8.0,
                        children: [
                          _durationChip(
                            value: 4,
                            label: _durationLabel(
                              planType,
                              4,
                              onlinePricing: useOnlinePresentation,
                            ),
                          ),
                          _durationChip(
                            value: 7,
                            label: _durationLabel(
                              planType,
                              7,
                              onlinePricing: useOnlinePresentation,
                            ),
                          ),
                        ],
                      ),
                      if (useOnlinePresentation) ...[
                        const SizedBox(height: 10.0),
                        Text(
                          _t(
                            'Esses valores são específicos para o plano online do seu business.',
                            'These prices are specific to your business online plan.',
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
                      if (_type == 'banner') ...[
                        const SizedBox(height: 16.0),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12.0),
                          decoration: AppCardStyles.highlightedCard(
                            context,
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                          ).copyWith(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t('Imagem do banner', 'Banner image'),
                                style: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .titleSmallFamily,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .titleSmallIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 6.0),
                              Text(
                                _t(
                                  'Envie uma imagem horizontal para o banner da homepage.',
                                  'Upload a horizontal image for the homepage banner.',
                                ),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                _t(
                                  'Formato recomendado: 1500 x 500 px ou proporção próxima de 3:1.',
                                  'Recommended format: 1500 x 500 px or a ratio close to 3:1.',
                                ),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              Text(
                                _t('Proporção ideal: 3:1', 'Ideal ratio: 3:1'),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              Text(
                                _t(
                                  'Para melhores resultados, mantenha textos e elementos importantes centralizados.',
                                  'For best results, keep important text and elements centered.',
                                ),
                                style: FlutterFlowTheme.of(context)
                                    .bodySmall
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodySmallFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryText,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodySmallIsCustom,
                                    ),
                              ),
                              const SizedBox(height: 10.0),
                              if (_uploadedPromoImageUrl.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.0),
                                  child: AspectRatio(
                                    aspectRatio: homepageBannerAspectRatio,
                                    child: BusinessBannerFrame(
                                      imageProvider: NetworkImage(
                                        _uploadedPromoImageUrl,
                                      ),
                                      offsetX: _promoOffsetX,
                                      offsetY: _promoOffsetY,
                                      scale:
                                          clampBusinessBannerScale(_promoScale),
                                      aspectRatio: homepageBannerAspectRatio,
                                      backgroundColor:
                                          FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                    ),
                                  ),
                                ),
                              if (_uploadedPromoImageUrl.isNotEmpty) ...[
                                const SizedBox(height: 8.0),
                                Text(
                                  _t(
                                    'A imagem será ajustada automaticamente para o formato de banner. Para evitar cortes ou distorções, use uma imagem horizontal e mantenha textos e elementos importantes centralizados. O resultado final depende da imagem enviada.',
                                    'The image will be automatically adjusted to banner format. To avoid cropping or distortion, use a horizontal image and keep important text and elements centered. Final result depends on the uploaded image.',
                                  ),
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodySmallFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryText,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodySmallIsCustom,
                                      ),
                                ),
                              ],
                              if (_promoImageWidth != null &&
                                  _promoImageHeight != null) ...[
                                const SizedBox(height: 8.0),
                                Text(
                                  _t(
                                    'Dimensões detectadas: ${_promoImageWidth!.round()} x ${_promoImageHeight!.round()} px',
                                    'Detected dimensions: ${_promoImageWidth!.round()} x ${_promoImageHeight!.round()} px',
                                  ),
                                  style: FlutterFlowTheme.of(context).bodySmall,
                                ),
                              ],
                              if (_promoImageValidationMessage != null) ...[
                                const SizedBox(height: 6.0),
                                Text(
                                  _promoImageValidationMessage!,
                                  style: FlutterFlowTheme.of(context)
                                      .bodySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodySmallFamily,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodySmallIsCustom,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 10.0),
                              FFButtonWidget(
                                onPressed: _isUploadingPromoImage
                                    ? null
                                    : () async {
                                        await _pickPromoBannerImage();
                                      },
                                text: _uploadedPromoImageUrl.isEmpty
                                    ? _t('Enviar imagem do banner',
                                        'Upload banner image')
                                    : _t('Trocar imagem do banner',
                                        'Change banner image'),
                                icon: const Icon(Icons.cloud_upload_outlined,
                                    size: 18.0),
                                options: FFButtonOptions(
                                  width: double.infinity,
                                  height: 44.0,
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  textStyle: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                  borderSide: BorderSide(
                                    color:
                                        FlutterFlowTheme.of(context).alternate,
                                  ),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              FFButtonWidget(
                                onPressed: () async {
                                  await _editPromoBanner();
                                },
                                text: _t('Ajustar banner', 'Adjust banner'),
                                icon: const Icon(
                                  Icons.tune_rounded,
                                  size: 18.0,
                                ),
                                options: FFButtonOptions(
                                  width: double.infinity,
                                  height: 42.0,
                                  color: FlutterFlowTheme.of(context)
                                      .primaryBackground,
                                  textStyle: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                  elevation: 0.0,
                                  borderSide: BorderSide(
                                    color:
                                        FlutterFlowTheme.of(context).alternate,
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: AppCardStyles.highlightedCard(context).copyWith(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t('Como funciona o agendamento da campanha',
                            'How campaign scheduling works'),
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  color: FlutterFlowTheme.of(context).primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        _scheduleDescription(useOnlinePresentation),
                        style: FlutterFlowTheme.of(context).bodyMedium.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodyMediumFamily,
                              color: FlutterFlowTheme.of(context).secondaryText,
                              letterSpacing: 0.0,
                              lineHeight: 1.4,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodyMediumIsCustom,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),
                FFButtonWidget(
                  onPressed: _continue,
                  text: _t('Continuar', 'Continue'),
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
            );
          },
        ),
      ),
    );
  }
}
