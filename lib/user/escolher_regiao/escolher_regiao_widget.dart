import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import '/utils/region_utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EscolherRegiaoWidget extends StatefulWidget {
  const EscolherRegiaoWidget({super.key, this.initialFlow = false});

  final bool initialFlow;

  static String routeName = 'escolherRegiao';
  static String routePath = '/escolherRegiao';

  @override
  State<EscolherRegiaoWidget> createState() => _EscolherRegiaoWidgetState();
}

class _EscolherRegiaoWidgetState extends State<EscolherRegiaoWidget> {
  String? _selected;
  String _selectedLanguage = 'pt';
  bool _saving = false;
  bool _loadingRemote = false;
  late final List<RegionOption> _availableRegions;
  late final List<RegionOption> _previewRegions;

  @override
  void initState() {
    super.initState();
    _availableRegions = selectableRegionOptions;
    _previewRegions = previewRegionOptions;
    final persisted = FFAppState().selectedRegion.trim();
    final persistedSlug =
        persisted.isEmpty ? null : normalizeRegionSlug(persisted);
    if (persistedSlug != null && isSelectableRegion(persistedSlug)) {
      _selected = persistedSlug;
    } else if (_availableRegions.length == 1) {
      _selected = _availableRegions.first.slug;
    } else {
      _selected = null;
    }
    _selectedLanguage = FFAppState.normalizeLanguageCode(
      FFAppState().selectedLanguage,
    );
    _tryHydrateFromUser();
  }

  Future<void> _tryHydrateFromUser() async {
    if (!widget.initialFlow) return;
    if (FFAppState().hasCompletedInitialSelection) {
      context.goNamed(PrimeirapagWidget.routeName);
      return;
    }
    if (currentUserReference == null) return;

    setState(() => _loadingRemote = true);
    try {
      final appState = FFAppState();
      await appState.syncSelectedRegionFromUser();
      if (!appState.hasPersistedLanguageSelection) {
        final remoteLanguage = await appState.syncSelectedLanguageFromUser();
        if (remoteLanguage != null && remoteLanguage.trim().isNotEmpty) {
          _selectedLanguage = FFAppState.normalizeLanguageCode(remoteLanguage);
          setAppLanguage(context, _selectedLanguage);
        }
      } else {
        _selectedLanguage = FFAppState.normalizeLanguageCode(
          appState.selectedLanguage,
        );
        setAppLanguage(context, _selectedLanguage);
      }
      if (!mounted) return;
      final rawSynced = appState.selectedRegion.trim();
      if (rawSynced.isNotEmpty) {
        final synced = normalizeRegionSlug(rawSynced);
        if (isSelectableRegion(synced)) {
          _selected = synced;
        }
      }
      if (appState.hasCompletedInitialSelection) {
        if (mounted) {
          context.goNamed(PrimeirapagWidget.routeName);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _loadingRemote = false);
      }
    }
  }

  Future<void> _continue() async {
    if (_selected == null || _selected!.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      setAppLanguage(context, _selectedLanguage);
      await FFAppState().setSelectedLanguage(_selectedLanguage);
      await FFAppState().setSelectedRegion(_selected!);
      if (!mounted) return;
      if (widget.initialFlow) {
        context.goNamed(PrimeirapagWidget.routeName);
      } else {
        context.safePop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _regionCard({
    required FFLocalizations t,
    required RegionOption option,
    required bool enabled,
    required bool selected,
  }) {
    final theme = FlutterFlowTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: enabled ? () => setState(() => _selected = option.slug) : null,
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: enabled ? 1.0 : 0.78,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: selected
                  ? theme.primary.withValues(alpha: 0.10)
                  : theme.secondaryBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? theme.primary : Colors.transparent,
                width: selected ? 1.4 : 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    option.label,
                    style: theme.titleMedium.override(
                      fontFamily: theme.titleMediumFamily,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? theme.primary
                          : enabled
                              ? theme.primaryText
                              : theme.secondaryText,
                      letterSpacing: 0.0,
                      useGoogleFonts: !theme.titleMediumIsCustom,
                    ),
                  ),
                ),
                if (enabled)
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? theme.primary : theme.secondaryText,
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      t.getVariableText(
                        ptText: 'Em breve',
                        enText: 'Coming soon',
                      ),
                      style: theme.bodySmall.override(
                        fontFamily: theme.bodySmallFamily,
                        fontWeight: FontWeight.w700,
                        color: theme.secondaryText,
                        letterSpacing: 0.0,
                        useGoogleFonts: !theme.bodySmallIsCustom,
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

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final t = FFLocalizations.of(context);
    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: widget.initialFlow
          ? null
          : AppBar(
              backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: FlutterFlowTheme.of(context).primary,
                ),
                onPressed: () => context.safePop(),
              ),
              title: Text(
                t.getVariableText(
                  ptText: 'Escolha sua região',
                  enText: 'Choose your region',
                ),
                style: FlutterFlowTheme.of(context).titleLarge,
              ),
              centerTitle: true,
            ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: _loadingRemote
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 18),
                      Center(
                        child: Container(
                          width: 230,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Image.asset(
                            'assets/images/Arapey_(13).png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        t.getVariableText(
                          ptText: 'Bem-vindo ao meuBR',
                          enText: 'Welcome to meuBR',
                        ),
                        style:
                            FlutterFlowTheme.of(context).headlineSmall.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .headlineSmallFamily,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .headlineSmallIsCustom,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.getVariableText(
                          ptText:
                              'O meuBR conecta você a negócios, eventos e oportunidades da comunidade brasileira na sua região.',
                          enText:
                              'meuBR connects you with businesses, events, and opportunities from the Brazilian community in your area.',
                        ),
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        t.getVariableText(
                          ptText: 'Escolha o idioma',
                          enText: 'Choose language',
                        ),
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      FlutterFlowTheme.of(context).primaryText,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ChoiceChip(
                            label: const Text('Português'),
                            selected: _selectedLanguage == 'pt',
                            backgroundColor: Colors.transparent,
                            selectedColor: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            side: _selectedLanguage == 'pt'
                                ? BorderSide(
                                    color: FlutterFlowTheme.of(context).primary,
                                    width: 1.2,
                                  )
                                : BorderSide.none,
                            elevation: _selectedLanguage == 'pt' ? 6.0 : 0.0,
                            shadowColor: _selectedLanguage == 'pt'
                                ? const Color(0x33000000)
                                : Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            onSelected: (_) {
                              setState(() => _selectedLanguage = 'pt');
                              setAppLanguage(context, 'pt');
                            },
                          ),
                          ChoiceChip(
                            label: const Text('English'),
                            selected: _selectedLanguage == 'en',
                            backgroundColor: Colors.transparent,
                            selectedColor: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            side: _selectedLanguage == 'en'
                                ? BorderSide(
                                    color: FlutterFlowTheme.of(context).primary,
                                    width: 1.2,
                                  )
                                : BorderSide.none,
                            elevation: _selectedLanguage == 'en' ? 6.0 : 0.0,
                            shadowColor: _selectedLanguage == 'en'
                                ? const Color(0x33000000)
                                : Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            onSelected: (_) {
                              setState(() => _selectedLanguage = 'en');
                              setAppLanguage(context, 'en');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        t.getVariableText(
                          ptText: 'Escolha sua região',
                          enText: 'Choose your region',
                        ),
                        style:
                            FlutterFlowTheme.of(context).titleMedium.override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .titleMediumFamily,
                                  fontWeight: FontWeight.w700,
                                  color: FlutterFlowTheme.of(context).primary,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .titleMediumIsCustom,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.getVariableText(
                          ptText:
                              'No momento, o meuBR está disponível em Sydney. Em breve chegaremos a outras regiões.',
                          enText:
                              'meuBR is currently available in Sydney. More regions are coming soon.',
                        ),
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      ..._availableRegions.map(
                        (option) => _regionCard(
                          t: t,
                          option: option,
                          enabled: true,
                          selected: _selected == option.slug,
                        ),
                      ),
                      if (_previewRegions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          t.getVariableText(
                            ptText: 'Próximas regiões',
                            enText: 'Upcoming regions',
                          ),
                          style:
                              FlutterFlowTheme.of(context).titleSmall.override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleSmallFamily,
                                    fontWeight: FontWeight.w700,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleSmallIsCustom,
                                  ),
                        ),
                        const SizedBox(height: 10),
                        ..._previewRegions.map(
                          (option) => _regionCard(
                            t: t,
                            option: option,
                            enabled: false,
                            selected: false,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        t.getVariableText(
                          ptText:
                              'Você poderá alterar essa região depois nas configurações do app.',
                          enText:
                              'You can change this region later in app settings.',
                        ),
                        style: FlutterFlowTheme.of(context).bodySmall,
                      ),
                      const SizedBox(height: 28),
                      FFButtonWidget(
                        onPressed: _saving ? null : _continue,
                        text: _saving
                            ? t.getVariableText(
                                ptText: 'Salvando...',
                                enText: 'Saving...',
                              )
                            : t.getVariableText(
                                ptText: 'Continuar',
                                enText: 'Continue',
                              ),
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 50,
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
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
