import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';

class PausarAnuncioWidget extends StatefulWidget {
  const PausarAnuncioWidget({
    super.key,
    required this.businessRef,
    this.eventRef,
    this.isCancel = false,
  });

  final DocumentReference? businessRef;
  final DocumentReference? eventRef;
  final bool isCancel;

  static String routeName = 'PausarAnuncio';
  static String routePath = '/pausarAnuncio';

  @override
  State<PausarAnuncioWidget> createState() => _PausarAnuncioWidgetState();
}

class _PausarAnuncioWidgetState extends State<PausarAnuncioWidget> {
  static const Color _cardBorderColor = Color(0xFFDFB23C);
  static const double _cardBorderWidth = 0.075;
  static const Color _cardShadowColor = Color(0x567A7A7A);
  static const Offset _cardShadowOffset = Offset(0.0, 2.0);

  final TextEditingController _noteController = TextEditingController();
  String? _selectedReason;
  bool _isSaving = false;

  bool get _isEventFlow => widget.eventRef != null;
  DocumentReference? get _targetRef => widget.businessRef ?? widget.eventRef;

  String _t(String pt, String en) {
    final lang = FFLocalizations.of(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  Future<void> _dismissKeyboard() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  String _targetSingularLabel() =>
      _isEventFlow ? _t('evento', 'event') : _t('anúncio', 'listing');

  String _targetPluralArea() => _isEventFlow
      ? _t('Meus eventos', 'My events')
      : _t('Meus anúncios', 'My ads');

  List<String> _reasons() => [
        _t(
          'Estou recebendo muitos contatos no momento',
          'I am receiving too many contacts right now',
        ),
        _t('Quero ajustar meu anúncio', 'I want to adjust my ad'),
        _t('Vou parar temporariamente', 'I will pause temporarily'),
        _t('Outro motivo', 'Other reason'),
      ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _confirmPause() async {
    if (_isSaving) return;
    if (_targetRef == null) return;

    if (_selectedReason == null || _selectedReason!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Selecione um motivo para continuar.',
              'Select a reason to continue.',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final snapshot = await _targetRef!.get();
      if (!snapshot.exists) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t(
                '${_targetSingularLabel().substring(0, 1).toUpperCase()}${_targetSingularLabel().substring(1)} não encontrado.',
                '${_targetSingularLabel().substring(0, 1).toUpperCase()}${_targetSingularLabel().substring(1)} not found.',
              ),
            ),
          ),
        );
        return;
      }
      final snapshotData = (snapshot.data() as Map<String, dynamic>? ?? {});
      final ownerRef = snapshotData['userRef'] is DocumentReference
          ? snapshotData['userRef'] as DocumentReference
          : (snapshotData['userref'] is DocumentReference
              ? snapshotData['userref'] as DocumentReference
              : null);

      final updateData = <String, dynamic>{
        if (widget.isCancel) 'cancelRequested': true,
        if (!widget.isCancel) 'pauseRequested': true,
        'pauseReason': _selectedReason,
        if (!widget.isCancel) 'pauseRequestedAt': FieldValue.serverTimestamp(),
        if (widget.isCancel) 'cancelRequestedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final note = _noteController.text.trim();
      if (note.isNotEmpty) {
        updateData['pauseNote'] = note;
      }

      await _targetRef!.update(updateData);
      await FirebaseFirestore.instance.collection('admin_requests').add({
        'type': widget.isCancel ? 'cancel_request' : 'pause_request',
        if (widget.businessRef != null) 'businessRef': widget.businessRef,
        if (widget.eventRef != null) 'eventRef': widget.eventRef,
        'userRef': currentUserReference ?? ownerRef,
        'status': widget.isCancel ? 'cancel_pending' : 'pause_pending',
        'createdAt': FieldValue.serverTimestamp(),
        'reason': _selectedReason,
        if (note.isNotEmpty) 'pauseNote': note,
        'seenByAdmin': false,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isCancel
                ? _t(
                    'Sua solicitação de cancelamento enviada.',
                    'Your ancellation request was sent.',
                  )
                : _t(
                    'Sua solicitação de suspensão enviada.',
                    'Your pause request was sent.',
                  ),
          ),
        ),
      );
      context.goNamed(MeusservicosWidget.routeName);
    } catch (e) {
      appLog(_t('Erro ao pausar anúncio: $e', 'Error pausing ad: $e'));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              'Não foi possível enviar a solicitação: $e',
              'Could not send the request: $e',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    BoxDecoration cardDecoration({
      Color? backgroundColor,
      double radius = 16.0,
    }) {
      return BoxDecoration(
        color:
            backgroundColor ?? FlutterFlowTheme.of(context).secondaryBackground,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _cardBorderColor,
          width: _cardBorderWidth,
        ),
        boxShadow: const [
          BoxShadow(
            color: _cardShadowColor,
            offset: _cardShadowOffset,
            blurRadius: 2.0,
          ),
        ],
      );
    }

    BoxDecoration fieldDecoration() => BoxDecoration(
          color: FlutterFlowTheme.of(context).primaryBackground,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: _cardBorderColor,
            width: _cardBorderWidth,
          ),
          boxShadow: const [
            BoxShadow(
              color: _cardShadowColor,
              offset: _cardShadowOffset,
              blurRadius: 2.0,
            ),
          ],
        );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          elevation: 2.0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primary,
            ),
            onPressed: () => context.safePop(),
          ),
          title: Text(
            widget.isCancel
                ? _t('Cancelar anúncio', 'Cancel Ad')
                : _t('Pausar anúncio', 'Pause Ad'),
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
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isCancel
                        ? _t(
                            'Seu pedido de cancelamento foi enviado. Quando approvado o ${_targetSingularLabel()} sairá do app e cobranças futuras serão encerradas.',
                            'Your cancellation request was sent. Once approved, the ${_targetSingularLabel()} will be removed from the app and future billing will be stopped.',
                          )
                        : _t(
                            'Você está prestes a solicitar a suspensão do seu ${_targetSingularLabel()}.\n\nQuando aprovada, seu anúncio ficará pausado, sairá das listas públicas e a cobrança recorrente será interrompida até futura reativação.',
                            'You are about to request a pause for your ${_targetSingularLabel()}.\n\nOnce approved, the add will be paused, removed from public listings, and recurring billing will stop until future reactivation.',
                          ),
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).bodyMediumFamily,
                          letterSpacing: 0.0,
                          lineHeight: 1.4,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                        ),
                  ),
                  if (!widget.isCancel) ...[
                    const SizedBox(height: 12.0),
                    Text(
                      _t(
                        'A solicitação não remove o item imediatamente. Se ainda houver dias pagos, ele continuará ativo até o final do período. Para cancelamento imediato e reembolso dos dias pagos restantes, entre em contato com nossoo suporte.',
                        'This request does not remove the item immediately. If there are remaining paid days, the ad will stay active until the end of the period. For immediate cancellation and to request a refund for any remaining paid days, please contact our support team.',
                      ),
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            letterSpacing: 0.0,
                            lineHeight: 1.35,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                          ),
                    ),
                    const SizedBox(height: 10.0),
                    Text(
                      _t(
                        "Você poderá reativar o item futuramente pela seção '${_targetPluralArea()}'.",
                        "You can reactivate the item later from '${_targetPluralArea()}'.",
                      ),
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.0,
                            lineHeight: 1.35,
                            useGoogleFonts:
                                !FlutterFlowTheme.of(context).bodySmallIsCustom,
                          ),
                    ),
                  ],
                  const SizedBox(height: 18.0),
                  Text(
                    widget.isCancel
                        ? _t('Motivo do Cancelamento', 'Cancellation Reason')
                        : _t('Motivo da Pausa', 'Pause Reason'),
                    style: FlutterFlowTheme.of(context).titleSmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleSmallFamily,
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleSmallIsCustom,
                        ),
                  ),
                  const SizedBox(height: 8.0),
                  Container(
                    decoration: fieldDecoration(),
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                      ),
                      hint: Text(_t('Selecione um motivo', 'Select a reason')),
                      items: _reasons()
                          .map(
                            (reason) => DropdownMenuItem<String>(
                              value: reason,
                              child: Text(reason),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedReason = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    _t('Observação Adicional (opcional)',
                        'Additional Note (optional)'),
                    style: FlutterFlowTheme.of(context).titleSmall.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleSmallFamily,
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleSmallIsCustom,
                        ),
                  ),
                  const SizedBox(height: 8.0),
                  Container(
                    decoration: fieldDecoration(),
                    child: TextFormField(
                      controller: _noteController,
                      maxLines: 4,
                      minLines: 3,
                      decoration: InputDecoration(
                        hintText: _t('Escreva aqui, se desejar.',
                            'Write here if you want.'),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18.0),
                  FFButtonWidget(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            await _dismissKeyboard();
                            await _confirmPause();
                          },
                    text: _isSaving
                        ? _t('Salvando...', 'Saving...')
                        : widget.isCancel
                            ? _t('Confirmar cancelamento',
                                'Confirm cancellation')
                            : _t('Confirmar pausa', 'Confirm pause'),
                    options: FFButtonOptions(
                      width: double.infinity,
                      height: 50.0,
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
                      borderRadius: BorderRadius.circular(12.0),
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
