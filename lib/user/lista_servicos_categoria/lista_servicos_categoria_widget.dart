import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/location_display_utils.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/utils/business_category_utils.dart';
import '/widgets/app_network_image.dart';
import '/utils/region_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'lista_servicos_categoria_model.dart';
export 'lista_servicos_categoria_model.dart';

class ListaServicosCategoriaWidget extends StatefulWidget {
  const ListaServicosCategoriaWidget({
    super.key,
    this.categoria,
  });

  final String? categoria;

  static String routeName = 'listaServicosCategoria';
  static String routePath = '/listaServicosCategoria';

  @override
  State<ListaServicosCategoriaWidget> createState() =>
      _ListaServicosCategoriaWidgetState();
}

class _ListaServicosCategoriaWidgetState
    extends State<ListaServicosCategoriaWidget> {
  late ListaServicosCategoriaModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  String _localizedCategoryLabel(String categoriaPt) {
    if (FFAppState().selectedLanguage != 'en') return categoriaPt;
    const map = {
      'Alimentação': 'Food',
      'Beleza & Estética': 'Beauty & Aesthetics',
      'Saúde & Fitness': 'Health & Fitness',
      'Educação': 'Education',
      'Serviços Gerais': 'General Services',
      'Profissional': 'Professional',
      'Acomodação': 'Accommodation',
      'Outros': 'Others',
    };
    return map[categoriaPt] ?? categoriaPt;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ListaServicosCategoriaModel());

    _searchController.addListener(() {
      safeSetState(() {
        _searchText = _searchController.text.trim().toLowerCase();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _model.dispose();
    super.dispose();
  }

  bool _matchesSearch(ProfissionaisRecord item) {
    if (_searchText.isEmpty) return true;

    final nome = item.nome.toLowerCase();
    final descricao = item.descricao.toLowerCase();
    final local = item.local.toLowerCase();
    final palavras = item.palavraschave.toLowerCase();

    return nome.contains(_searchText) ||
        descricao.contains(_searchText) ||
        local.contains(_searchText) ||
        palavras.contains(_searchText);
  }

  Future<void> _toggleFavoriteBusiness(
      DocumentReference profRef, bool isFavorited) async {
    if (currentUserReference == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Faça login para salvar favoritos.',
              enText: 'Log in to save favorites.',
            ),
          ),
        ),
      );
      return;
    }

    final favRef =
        currentUserReference!.collection('favorites').doc(profRef.id);

    try {
      if (isFavorited) {
        await favRef.delete();
      } else {
        await favRef.set({
          'type': 'business',
          'businessRef': profRef,
          'profRef': profRef,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Erro ao favoritar: $e',
              enText: 'Error while saving favorite: $e',
            ),
          ),
        ),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorited
              ? FFLocalizations.of(context).getVariableText(
                  ptText: 'Removido dos favoritos',
                  enText: 'Removed from favorites',
                )
              : FFLocalizations.of(context).getVariableText(
                  ptText: 'Adicionado aos favoritos',
                  enText: 'Added to favorites',
                ),
        ),
      ),
    );
  }

  Future<void> _shareBusiness(ProfissionaisRecord item) async {
    final t = FFLocalizations.of(context);
    final parts = <String>[
      t.getVariableText(
        ptText: 'Confira este serviço no meuBR:',
        enText: 'Check out this service on meuBR:',
      ),
      item.nome,
      if (item.local.trim().isNotEmpty)
        '${t.getVariableText(ptText: 'Local', enText: 'Location')}: ${item.local}',
      if (item.descricao.trim().isNotEmpty) item.descricao,
      if (item.website.trim().isNotEmpty) item.website,
      if (item.instagram.trim().isNotEmpty) item.instagram,
    ];

    await SharePlus.instance.share(
      ShareParams(text: parts.join('\n')),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8.0,
              color: Color(0x12000000),
              offset: Offset(0.0, 3.0),
            ),
          ],
        ),
        child: TextFormField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: FFLocalizations.of(context).getVariableText(
              ptText: 'Buscar nesta categoria',
              enText: 'Search in this category',
            ),
            prefixIcon: Icon(
              Icons.search,
              color: FlutterFlowTheme.of(context).secondaryText,
            ),
            suffixIcon: _searchText.isNotEmpty
                ? InkWell(
                    onTap: () {
                      _searchController.clear();
                      safeSetState(() => _searchText = '');
                    },
                    child: Icon(
                      Icons.close,
                      color: FlutterFlowTheme.of(context).secondaryText,
                    ),
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(16.0),
            ),
            filled: true,
            fillColor: FlutterFlowTheme.of(context).secondaryBackground,
          ),
          style: FlutterFlowTheme.of(context).bodyMedium,
        ),
      ),
    );
  }

  Widget _buildServiceCard(ProfissionaisRecord item) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.0),
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () async {
          context.pushNamed(
            SobreWidget.routeName,
            queryParameters: {
              'profRef': serializeParam(
                item.reference,
                ParamType.DocumentReference,
              ),
            }.withoutNulls,
          );
        },
        child: Container(
          height: 132.0,
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: const Color(0xFFDFB23C),
              width: 0.07,
            ),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8.0,
                color: Color(0x567A7A7A),
                offset: Offset(0.0, 2.0),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10.0),
                  bottomLeft: Radius.circular(10.0),
                ),
                child: Container(
                  width: 120.0,
                  height: 120.0,
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  child: item.imagem.isNotEmpty
                      ? AppNetworkImage(
                          imageUrl: item.imagem,
                          width: 120.0,
                          height: 120.0,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.image_outlined,
                          color: FlutterFlowTheme.of(context).secondaryText,
                          size: 30.0,
                        ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14.0, 3.0, 14.0, 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: StreamBuilder(
                            stream: currentUserReference == null
                                ? const Stream.empty()
                                : currentUserReference!
                                    .collection('favorites')
                                    .doc(item.reference.id)
                                    .snapshots(),
                            builder: (context, favoriteSnapshot) {
                              final isFavorited =
                                  favoriteSnapshot.data?.exists ?? false;

                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      await _toggleFavoriteBusiness(
                                          item.reference, isFavorited);
                                    },
                                    borderRadius: BorderRadius.circular(999.0),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2.0),
                                      child: Icon(
                                        isFavorited
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 20.0,
                                        color: isFavorited
                                            ? Colors.red
                                            : FlutterFlowTheme.of(context)
                                                .primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6.0),
                                  InkWell(
                                    onTap: () async {
                                      await _shareBusiness(item);
                                    },
                                    borderRadius: BorderRadius.circular(999.0),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2.0),
                                      child: Icon(
                                        Icons.share_outlined,
                                        size: 20.0,
                                        color: FlutterFlowTheme.of(context)
                                            .primary,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        item.nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FlutterFlowTheme.of(context)
                            .titleMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .titleMediumFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 16.0,
                              color: FlutterFlowTheme.of(context).primaryText,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleMediumIsCustom,
                            ),
                      ),
                      const SizedBox(height: 7.0),
                      if (item.descricao.isNotEmpty)
                        Text(
                          item.descricao,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                      const SizedBox(height: 9.0),
                      if (item.local.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.place_outlined,
                              size: 16.0,
                              color: FlutterFlowTheme.of(context).secondaryText,
                            ),
                            const SizedBox(width: 4.0),
                            Expanded(
                              child: Text(
                                extractNeighborhood(
                                  fullAddress: item.local,
                                  extraData: item.snapshotData,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FlutterFlowTheme.of(context).bodySmall,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 40.0, 24.0, 0.0),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 44.0,
            color: FlutterFlowTheme.of(context).secondaryText,
          ),
          const SizedBox(height: 12.0),
          Text(
            _searchText.isEmpty
                ? FFLocalizations.of(context).getVariableText(
                    ptText: 'Nenhum serviço encontrado nesta categoria.',
                    enText: 'No services found in this category.',
                  )
                : FFLocalizations.of(context).getVariableText(
                    ptText: 'Nenhum resultado encontrado para sua busca.',
                    enText: 'No results found for your search.',
                  ),
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoria = widget.categoria ?? '';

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
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
              size: 30.0,
            ),
            onPressed: () async {
              context.safePop();
            },
          ),
          title: Text(
            _localizedCategoryLabel(categoria),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).titleLargeFamily,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).titleLargeIsCustom,
                ),
          ),
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            children: [
              _buildSearchBar(),
              Expanded(
                child: StreamBuilder<List<ProfissionaisRecord>>(
                  stream: queryProfissionaisRecord(
                    queryBuilder: (profissionaisRecord) =>
                        profissionaisRecord.where(
                      'categoria',
                      whereIn: businessCategoryQueryVariants(categoria),
                    ),
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Center(
                        child: SizedBox(
                          width: 50.0,
                          height: 50.0,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              FlutterFlowTheme.of(context).primary,
                            ),
                          ),
                        ),
                      );
                    }

                    final selectedRegion =
                        normalizeRegionSlug(FFAppState().selectedRegion);
                    final items = snapshot.data!
                        .where((e) {
                          final status = e.snapshotData['status'] as String?;
                          return e.publico &&
                              isPublicBusinessStatus(status) &&
                              regionMatches(e.snapshotData, selectedRegion);
                        })
                        .where(_matchesSearch)
                        .toList();

                    if (items.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 4.0, bottom: 24.0),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        return _buildServiceCard(items[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
