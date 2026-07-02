import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import '/flutter_flow/permissions_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'editar_perfil_model.dart';
export 'editar_perfil_model.dart';

class EditarPerfilWidget extends StatefulWidget {
  const EditarPerfilWidget({super.key});

  static String routeName = 'EditarPerfil';
  static String routePath = '/editarPerfil';

  @override
  State<EditarPerfilWidget> createState() => _EditarPerfilWidgetState();
}

class _EditarPerfilWidgetState extends State<EditarPerfilWidget> {
  late EditarPerfilModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isDeletingAccount = false;

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  static const Set<String> _blockingBusinessStatuses = {
    'active',
    'approved',
    'trialing',
    'cancel_scheduled',
    'paused_payment_issue',
    'pending',
    'scheduled',
  };

  static const Set<String> _blockingEventStatuses = {
    'active',
    'approved',
    'pending',
    'scheduled',
    'cancel_scheduled',
    'pause_scheduled',
  };

  bool _isBlockingBusiness(ProfissionaisRecord business) {
    final status = ((business.snapshotData['status'] as String?) ?? '')
        .toLowerCase()
        .trim();
    if (_blockingBusinessStatuses.contains(status)) return true;
    if (business.publico) return true;
    return false;
  }

  bool _isBlockingEvent(EventosRecord event) {
    final status =
        ((event.snapshotData['status'] as String?) ?? '').toLowerCase().trim();
    if (_blockingEventStatuses.contains(status)) return true;
    if (event.publico) return true;
    return false;
  }

  bool _hasActiveStripeSubscription(ProfissionaisRecord business) {
    final subscriptionStatus =
        ((business.snapshotData['subscriptionStatus'] as String?) ?? '')
            .toLowerCase()
            .trim();
    final stripeSubscriptionId =
        ((business.snapshotData['stripeSubscriptionId'] as String?) ?? '')
            .trim();
    return stripeSubscriptionId.isNotEmpty &&
        (subscriptionStatus == 'active' || subscriptionStatus == 'trialing');
  }

  Future<void> _showDeleteBlockedDialog({
    required String message,
  }) async {
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          FFLocalizations.of(context).getVariableText(
            ptText: 'Não foi possível deletar sua conta',
            enText: 'Could not delete your account',
          ),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.pushNamed(MeusservicosWidget.routeName);
            },
            child: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Ir para Meus anúncios',
                enText: 'Go to My Listings',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Fechar',
                enText: 'Close',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          FFLocalizations.of(context).getVariableText(
            ptText: 'Excluir Conta',
            enText: 'Delete Account',
          ),
        ),
        content: Text(
          FFLocalizations.of(context).getVariableText(
            ptText:
                'Tem certeza de que deseja excluir sua conta? Essa ação removerá permanentemente seus dados e não poderá ser desfeita.',
            enText:
                'Are you sure you want to delete your account? This action will permanently remove your data and cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Cancelar',
                enText: 'Cancel',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              FFLocalizations.of(context).getVariableText(
                ptText: 'Excluir Conta',
                enText: 'Delete Account',
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _handleDeleteAccount() async {
    await _dismissKeyboard();
    if (_isDeletingAccount) return;
    final userRef = currentUserReference;
    if (userRef == null) return;

    safeSetState(() => _isDeletingAccount = true);
    try {
      final results = await Future.wait([
        queryProfissionaisRecordOnce(
          queryBuilder: (profissionaisRecord) =>
              profissionaisRecord.where('userref', isEqualTo: userRef),
        ),
        queryEventosRecordOnce(
          queryBuilder: (eventosRecord) =>
              eventosRecord.where('userRef', isEqualTo: userRef),
        ),
      ]);

      final businesses = results[0] as List<ProfissionaisRecord>;
      final events = results[1] as List<EventosRecord>;

      final hasBlockingBusiness = businesses.any(_isBlockingBusiness);
      final hasBlockingEvent = events.any(_isBlockingEvent);
      final hasActiveStripe = businesses.any(_hasActiveStripeSubscription);

      if (hasActiveStripe) {
        await _showDeleteBlockedDialog(
          message: FFLocalizations.of(context).getVariableText(
            ptText:
                'Sua conta não pode ser excluída enquanto houver assinatura ativa vinculada aos seus anúncios.\n\nPara continuar, primeiro cancele ou encerre a assinatura e desative os anúncios ativos.',
            enText:
                'Your account cannot be deleted while there is an active subscription linked to your listings.\n\nTo continue, first cancel or end the subscription and deactivate active listings.',
          ),
        );
        return;
      }

      if (hasBlockingBusiness || hasBlockingEvent) {
        await _showDeleteBlockedDialog(
          message: FFLocalizations.of(context).getVariableText(
            ptText:
                'Sua conta não pode ser excluída enquanto houver business ou eventos ativos vinculados a ela.\n\nPara continuar, primeiro desative ou encerre todos os anúncios e eventos ativos.',
            enText:
                'Your account cannot be deleted while there are active businesses or events linked to it.\n\nTo continue, first deactivate or end all active listings and events.',
          ),
        );
        return;
      }

      final confirmDelete = await _showDeleteConfirmationDialog();
      if (!confirmDelete) return;

      final router = GoRouter.of(context);
      router.prepareAuthEvent();
      final deletedFromAuth = await authManager.deleteUser(context);
      if (!deletedFromAuth) {
        router.appState.updateNotifyOnAuthChange(true);
        return;
      }

      if (!mounted) return;
      router.clearRedirectLocation();
      context.goNamedAuth(
        PrimeirapagWidget.routeName,
        mounted,
        ignoreRedirect: true,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FFLocalizations.of(context).getVariableText(
              ptText:
                  'Não foi possível deletar a conta agora. Tente novamente. ($e)',
              enText: 'Could not delete the account right now. Try again. ($e)',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        safeSetState(() => _isDeletingAccount = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EditarPerfilModel());

    _model.textController ??=
        TextEditingController(text: currentUserDisplayName);
    _model.textFieldFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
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
            FFLocalizations.of(context).getVariableText(
              ptText: 'Editar Perfil',
              enText: 'Edit Profile',
            ),
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  fontSize: 22.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          actions: [],
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom + 24.0,
            ),
            child: Align(
              alignment: AlignmentDirectional(0.0, 0.0),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      Align(
                        alignment: AlignmentDirectional(0.02, 0.14),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 46.0, 0.0, 0.0),
                          child: AuthUserStreamWidget(
                            builder: (context) => InkWell(
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () async {
                                await requestPermission(photoLibraryPermission);
                                final selectedMedia =
                                    await selectMediaWithSourceBottomSheet(
                                  context: context,
                                  maxWidth: 300.00,
                                  maxHeight: 300.00,
                                  imageQuality: 70,
                                  allowPhoto: true,
                                );
                                if (selectedMedia != null &&
                                    selectedMedia.every((m) =>
                                        validateFileFormat(
                                            m.storagePath, context))) {
                                  safeSetState(() => _model
                                      .isDataUploading_uploadDataCgc = true);
                                  var selectedUploadedFiles =
                                      <FFUploadedFile>[];

                                  var downloadUrls = <String>[];
                                  try {
                                    selectedUploadedFiles = selectedMedia
                                        .map((m) => FFUploadedFile(
                                              name:
                                                  m.storagePath.split('/').last,
                                              bytes: m.bytes,
                                              height: m.dimensions?.height,
                                              width: m.dimensions?.width,
                                              blurHash: m.blurHash,
                                            ))
                                        .toList();

                                    downloadUrls = (await Future.wait(
                                      selectedMedia.map(
                                        (m) async => await uploadData(
                                            m.storagePath, m.bytes),
                                      ),
                                    ))
                                        .where((u) => u != null)
                                        .map((u) => u!)
                                        .toList();
                                  } finally {
                                    _model.isDataUploading_uploadDataCgc =
                                        false;
                                  }
                                  if (selectedUploadedFiles.length ==
                                          selectedMedia.length &&
                                      downloadUrls.length ==
                                          selectedMedia.length) {
                                    safeSetState(() {
                                      _model.uploadedLocalFile_uploadDataCgc =
                                          selectedUploadedFiles.first;
                                      _model.uploadedFileUrl_uploadDataCgc =
                                          downloadUrls.first;
                                    });
                                  } else {
                                    safeSetState(() {});
                                    return;
                                  }
                                }

                                await currentUserReference!
                                    .update(createUsersRecordData(
                                  photoUrl:
                                      _model.uploadedFileUrl_uploadDataCgc,
                                ));
                              },
                              child: Container(
                                width: 140.0,
                                height: 140.0,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                ),
                                child: Image.network(
                                  _model.uploadedFileUrl_uploadDataCgc
                                          .isNotEmpty
                                      ? _model.uploadedFileUrl_uploadDataCgc
                                      : valueOrDefault<String>(
                                          currentUserPhoto,
                                          'https://cdn-icons-png.flaticon.com/512/1946/1946429.png',
                                        ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              90.0, 120.0, 0.0, 0.0),
                          child: FlutterFlowIconButton(
                            borderColor:
                                FlutterFlowTheme.of(context).primaryBackground,
                            borderRadius: 20.0,
                            borderWidth: 1.0,
                            buttonSize: 50.0,
                            fillColor: FlutterFlowTheme.of(context).alternate,
                            icon: Icon(
                              Icons.cloud_upload,
                              color: FlutterFlowTheme.of(context)
                                  .primaryBackground,
                              size: 27.0,
                            ),
                            onPressed: () async {
                              appLog('1 clicou no botão');
                              if (!kIsWeb) {
                                await requestPermission(photoLibraryPermission);
                              }

                              final selectedMedia = await selectMedia(
                                mediaSource: MediaSource.photoGallery,
                                multiImage: false,
                              );
                              appLog('selecionou foto');
                              if (selectedMedia == null ||
                                  selectedMedia.isEmpty) {
                                return;
                              }

                              if (!selectedMedia.every((m) =>
                                  validateFileFormat(m.storagePath, context))) {
                                return;
                              }

                              safeSetState(() =>
                                  _model.isDataUploading_uploadDataCgc = true);

                              var selectedUploadedFiles = <FFUploadedFile>[];
                              var downloadUrls = <String>[];

                              try {
                                selectedUploadedFiles = selectedMedia
                                    .map((m) => FFUploadedFile(
                                          name: m.storagePath.split('/').last,
                                          bytes: m.bytes,
                                          height: m.dimensions?.height,
                                          width: m.dimensions?.width,
                                          blurHash: m.blurHash,
                                        ))
                                    .toList();

                                downloadUrls = (await Future.wait(
                                  selectedMedia.map(
                                    (m) async => await uploadData(
                                        m.storagePath, m.bytes),
                                  ),
                                ))
                                    .where((u) => u != null)
                                    .map((u) => u!)
                                    .toList();
                              } finally {
                                _model.isDataUploading_uploadDataCgc = false;
                              }

                              if (selectedUploadedFiles.length ==
                                      selectedMedia.length &&
                                  downloadUrls.length == selectedMedia.length) {
                                safeSetState(() {
                                  _model.uploadedLocalFile_uploadDataCgc =
                                      selectedUploadedFiles.first;
                                  _model.uploadedFileUrl_uploadDataCgc =
                                      downloadUrls.first;
                                });
                              } else {
                                safeSetState(() {});
                                return;
                              }

                              await currentUserReference!
                                  .update(createUsersRecordData(
                                photoUrl: _model.uploadedFileUrl_uploadDataCgc,
                              ));
                              safeSetState(() {});
                              appLog(_model.uploadedFileUrl_uploadDataCgc);
                            },
                          ),
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                              0.0, 16.0, 0.0, 0.0),
                          child: Text(
                            FFLocalizations.of(context).getVariableText(
                              ptText: 'Atualizar foto de Perfil',
                              enText: 'Update profile photo',
                            ),
                            style: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .bodyMediumFamily,
                                  fontSize: 16.0,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .bodyMediumIsCustom,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(8.0, 12.0, 8.0, 0.0),
                    child: AuthUserStreamWidget(
                      builder: (context) => Container(
                        width: 330.0,
                        child: TextFormField(
                          controller: _model.textController,
                          focusNode: _model.textFieldFocusNode,
                          autofocus: true,
                          obscureText: false,
                          decoration: InputDecoration(
                            labelText:
                                FFLocalizations.of(context).getVariableText(
                              ptText: 'Atualizar Nome',
                              enText: 'Update name',
                            ),
                            labelStyle: FlutterFlowTheme.of(context)
                                .labelMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .labelMediumFamily,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .labelMediumIsCustom,
                                ),
                            hintStyle: FlutterFlowTheme.of(context)
                                .labelMedium
                                .override(
                                  fontFamily: FlutterFlowTheme.of(context)
                                      .labelMediumFamily,
                                  letterSpacing: 0.0,
                                  useGoogleFonts: !FlutterFlowTheme.of(context)
                                      .labelMediumIsCustom,
                                ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).alternate,
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).primary,
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).error,
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).error,
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodyMediumFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodyMediumIsCustom,
                              ),
                          validator: _model.textControllerValidator
                              .asValidator(context),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 16.0, 0.0, 0.0),
                    child: Text(
                      currentUserEmail,
                      style: FlutterFlowTheme.of(context).bodyMedium.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodyMediumFamily,
                            fontSize: 16.0,
                            letterSpacing: 0.0,
                            fontWeight: FontWeight.w500,
                            useGoogleFonts: !FlutterFlowTheme.of(context)
                                .bodyMediumIsCustom,
                          ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 60.0, 0.0, 0.0),
                    child: FFButtonWidget(
                      onPressed: () async {
                        await currentUserReference!
                            .update(createUsersRecordData(
                          displayName: _model.textController.text,
                        ));
                        await showDialog(
                          context: context,
                          builder: (alertDialogContext) {
                            return AlertDialog(
                              title: Text(
                                FFLocalizations.of(context).getVariableText(
                                  ptText: 'Feito!',
                                  enText: 'Done!',
                                ),
                              ),
                              content: Text(
                                FFLocalizations.of(context).getVariableText(
                                  ptText:
                                      'Seu perfil foi atualizado com sucesso.',
                                  enText:
                                      'Your profile was updated successfully.',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(alertDialogContext),
                                  child: Text(
                                    FFLocalizations.of(context).getVariableText(
                                      ptText: 'Ok',
                                      enText: 'OK',
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                        if (Navigator.of(context).canPop()) {
                          context.pop();
                        }
                        context.pushNamed(
                          PerfilWidget.routeName,
                          extra: <String, dynamic>{
                            kTransitionInfoKey: TransitionInfo(
                              hasTransition: true,
                              transitionType: PageTransitionType.leftToRight,
                            ),
                          },
                        );
                      },
                      text: FFLocalizations.of(context).getVariableText(
                        ptText: 'Atualizar',
                        enText: 'Update',
                      ),
                      options: FFButtonOptions(
                        width: 300.0,
                        height: 50.0,
                        padding: EdgeInsets.all(0.0),
                        iconPadding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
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
                        elevation: 3.0,
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 16.0, 0.0, 30.0),
                    child: FFButtonWidget(
                      onPressed:
                          _isDeletingAccount ? null : _handleDeleteAccount,
                      text: FFLocalizations.of(context).getVariableText(
                        ptText: 'Excluir Conta',
                        enText: 'Delete Account',
                      ),
                      options: FFButtonOptions(
                        width: 300.0,
                        height: 50.0,
                        padding: EdgeInsets.all(0.0),
                        iconPadding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                        color: FlutterFlowTheme.of(context).secondaryText,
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
                        elevation: 3.0,
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                        disabledColor:
                            FlutterFlowTheme.of(context).secondaryText,
                        disabledTextColor: Colors.white70,
                      ),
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
