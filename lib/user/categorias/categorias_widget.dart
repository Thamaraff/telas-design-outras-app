import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/location_display_utils.dart';
import '/utils/region_utils.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class CategoriasWidget extends StatefulWidget {
  const CategoriasWidget({super.key});

  static String routeName = 'Categorias';
  static String routePath = '/categorias';

  @override
  State<CategoriasWidget> createState() => _CategoriasWidgetState();
}

class _CategoriasWidgetState extends State<CategoriasWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {
      'title': 'Alimentação',
      'icon': Icons.restaurant_rounded,
      'desc': 'Restaurantes, marmitas, doces',
      'image':
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Beleza & Estética',
      'icon': Icons.face_retouching_natural,
      'desc': 'Cabelo, unhas, estética',
      'image':
          'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Saúde & Fitness',
      'icon': Icons.fitness_center,
      'desc': 'Personal, fisio, bem-estar',
      'image':
          'https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Serviços Gerais',
      'icon': Icons.build_rounded,
      'desc': 'Limpeza, mudanças, manutenção',
      'image':
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Educação',
      'icon': Icons.school,
      'desc': 'Cursos, aulas, consultorias',
      'image':
          'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Profissional',
      'icon': Icons.work_outline,
      'desc': 'Advogados, contadores, etc',
      'image':
          'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Acomodação',
      'icon': Icons.home_work_outlined,
      'desc': 'Quartos, aluguel, vagas',
      'image':
          'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&q=80',
    },
    {
      'title': 'Outros',
      'icon': Icons.category_outlined,
      'desc': 'Outros serviços',
      'image':
          'https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1200&q=80',
    },
  ];

  List<Map<String, dynamic>> _filteredCategories() {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return _categories;
    }

    return _categories.where((category) {
      final title = (category['title'] as String).toLowerCase();
      final desc = (category['desc'] as String).toLowerCase();
      return title.contains(query) || desc.contains(query);
    }).toList();
  }

  String _localizedCategoryTitle(String ptTitle) {
    if (FFAppState().selectedLanguage != 'en') return ptTitle;
    const map = {
      'Alimentação': 'Food',
      'Beleza & Estética': 'Beauty & Aesthetics',
      'Saúde & Fitness': 'Health & Fitness',
      'Serviços Gerais': 'General Services',
      'Educação': 'Education',
      'Profissional': 'Professional',
      'Acomodação': 'Accommodation',
      'Outros': 'Others',
    };
    return map[ptTitle] ?? ptTitle;
  }

  String _localizedCategoryDesc(String ptDesc) {
    if (FFAppState().selectedLanguage != 'en') return ptDesc;
    const map = {
      'Restaurantes, marmitas, doces': 'Restaurants, meal prep, desserts',
      'Cabelo, unhas, estética': 'Hair, nails, aesthetics',
      'Personal, fisio, bem-estar': 'Personal training, physio, wellness',
      'Limpeza, mudanças, manutenção': 'Cleaning, moving, maintenance',
      'Cursos, aulas, consultorias': 'Courses, classes, consulting',
      'Advogados, contadores, etc': 'Lawyers, accountants, and more',
      'Quartos, aluguel, vagas': 'Rooms, rentals, vacancies',
      'Outros serviços': 'Other services',
    };
    return map[ptDesc] ?? ptDesc;
  }

  bool _matchesServiceSearch(ProfissionaisRecord item) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;

    return item.nome.toLowerCase().contains(query) ||
        item.descricao.toLowerCase().contains(query) ||
        item.local.toLowerCase().contains(query) ||
        item.palavraschave.toLowerCase().contains(query) ||
        item.categoria.toLowerCase().contains(query);
  }

  Future<void> _toggleFavoriteBusiness(
      DocumentReference profRef, bool isFavorited) async {
    if (currentUserReference == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Faça login para salvar favoritos.',
              enText: 'Please log in to save favorites.',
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

  void _goToCategory(String categoria) {
    context.pushNamed(
      ListaServicosCategoriaWidget.routeName,
      queryParameters: {
        'categoria': categoria,
      },
    );
  }

  double _bottomContentPadding(BuildContext context) {
    return 98.0 + MediaQuery.viewPaddingOf(context).bottom;
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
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
          onChanged: (_) => safeSetState(() {}),
          decoration: InputDecoration(
            hintText: FFLocalizations.of(context).getVariableText(
              ptText: 'Buscar serviços',
              enText: 'Search services',
            ),
            prefixIcon: Icon(
              Icons.search,
              color: FlutterFlowTheme.of(context).secondaryText,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? InkWell(
                    onTap: () {
                      _searchController.clear();
                      safeSetState(() {});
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
              borderRadius: BorderRadius.circular(14),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.transparent,
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            filled: true,
            fillColor: FlutterFlowTheme.of(context).secondaryBackground,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(List<Map<String, dynamic>> filteredCategories) {
    if (filteredCategories.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            FFLocalizations.of(context).getVariableText(
              ptText: 'Nenhuma categoria encontrada para sua busca.',
              enText: 'No categories found for your search.',
            ),
            textAlign: TextAlign.center,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        16.0,
        16.0,
        16.0,
        _bottomContentPadding(context),
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.1,
      ),
      itemCount: filteredCategories.length,
      itemBuilder: (context, index) {
        final category = filteredCategories[index];

        return InkWell(
          onTap: () => _goToCategory(category['title']),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFDFB23C),
                width: 0.07,
              ),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 8,
                  color: Color(0x567A7A7A),
                  offset: Offset(0, 2),
                ),
              ],
              image: DecorationImage(
                image: NetworkImage(category['image']),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.white.withValues(alpha: 0.68),
                  BlendMode.lighten,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  category['icon'],
                  size: 30,
                  color: FlutterFlowTheme.of(context).primary,
                ),
                const Spacer(),
                Text(
                  _localizedCategoryTitle(category['title']),
                  style: FlutterFlowTheme.of(context).titleMedium.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).titleMediumFamily,
                        color: FlutterFlowTheme.of(context).primaryText,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.0,
                        shadows: [
                          Shadow(
                            blurRadius: 2,
                            color: Colors.white.withValues(alpha: 0.7),
                            offset: const Offset(0, 1),
                          ),
                        ],
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).titleMediumIsCustom,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  _localizedCategoryDesc(category['desc']),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        fontFamily:
                            FlutterFlowTheme.of(context).bodySmallFamily,
                        color: const Color(0xFF5A5A5A),
                        fontSize: 13.0,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.0,
                        shadows: [
                          Shadow(
                            blurRadius: 2,
                            color: Colors.white.withValues(alpha: 0.6),
                            offset: const Offset(0, 1),
                          ),
                        ],
                        useGoogleFonts:
                            !FlutterFlowTheme.of(context).bodySmallIsCustom,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceCard(ProfissionaisRecord item) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 14.0),
      child: InkWell(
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
            borderRadius: BorderRadius.circular(18.0),
            border: Border.all(
              color: FlutterFlowTheme.of(context).alternate,
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8.0,
                color: Color(0x14000000),
                offset: Offset(0.0, 3.0),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120.0,
                height: 120.0,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18.0),
                    bottomLeft: Radius.circular(18.0),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18.0),
                    bottomLeft: Radius.circular(18.0),
                  ),
                  child: item.imagem.isNotEmpty
                      ? Image.network(
                          item.imagem,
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

  Widget _buildSearchResults() {
    return StreamBuilder<List<ProfissionaisRecord>>(
      stream: queryProfissionaisRecord(
        queryBuilder: (profissionaisRecord) => profissionaisRecord.where(
          'publico',
          isEqualTo: true,
        ),
        limit: 120,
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

        final selectedRegion = normalizeRegionSlug(FFAppState().selectedRegion);
        final results = snapshot.data!
            .where((e) {
              final status = (e.snapshotData['status'] as String?);
              return e.publico &&
                  isPublicBusinessStatus(status) &&
                  regionMatches(e.snapshotData, selectedRegion);
            })
            .where(_matchesServiceSearch)
            .toList();

        if (results.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                FFLocalizations.of(context).getVariableText(
                  ptText: 'Nenhum serviço encontrado para sua busca.',
                  enText: 'No services found for your search.',
                ),
                textAlign: TextAlign.center,
                style: FlutterFlowTheme.of(context).bodyMedium,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.only(
            top: 8.0,
            bottom: _bottomContentPadding(context),
          ),
          itemCount: results.length,
          itemBuilder: (context, index) {
            return _buildServiceCard(results[index]);
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = _filteredCategories();
    final isSearching = _searchController.text.trim().isNotEmpty;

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
          onPressed: () {
            context.goNamed(PrimeirapagWidget.routeName);
          },
        ),
        title: Text(
          FFLocalizations.of(context).getVariableText(
            ptText: 'Serviços',
            enText: 'Services',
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
        child: Column(
          children: [
            _buildSearchField(),
            Expanded(
              child: isSearching
                  ? _buildSearchResults()
                  : _buildCategoryGrid(filteredCategories),
            ),
          ],
        ),
      ),
    );
  }
}
