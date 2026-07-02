import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportRequestDetalhesWidget extends StatefulWidget {
  const SupportRequestDetalhesWidget({
    super.key,
    required this.supportRequestRef,
  });

  static String routeName = 'supportRequestDetalhes';
  static String routePath = '/supportRequestDetalhes';

  final DocumentReference? supportRequestRef;

  @override
  State<SupportRequestDetalhesWidget> createState() =>
      _SupportRequestDetalhesWidgetState();
}

class _SupportRequestDetalhesWidgetState
    extends State<SupportRequestDetalhesWidget> {
  bool _isSaving = false;
  static const String _statusPending = 'pending';
  static const String _statusAnswered = 'answered';
  static const String _statusClosed = 'closed';

  DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  String _statusLabel(String status) {
    switch (_normalizedStatus(status)) {
      case _statusPending:
        return 'Em andamento';
      case _statusAnswered:
        return 'Respondida';
      case _statusClosed:
        return 'Resolvida';
      default:
        return 'Em andamento';
    }
  }

  Color _statusColor(String status) {
    switch (_normalizedStatus(status)) {
      case _statusPending:
        return const Color(0xFFCC8A00);
      case _statusAnswered:
        return FlutterFlowTheme.of(context).primary;
      case _statusClosed:
        return FlutterFlowTheme.of(context).success;
      default:
        return const Color(0xFF1B8E3E);
    }
  }

  String _normalizedStatus(String rawStatus) {
    final status = rawStatus.toLowerCase().trim();
    switch (status) {
      case 'open':
      case 'in_progress':
        return _statusPending;
      case 'responded':
      case 'awaiting_user':
        return _statusAnswered;
      case 'closed':
      case 'resolved':
        return _statusClosed;
      default:
        return status;
    }
  }

  Future<void> _updateRequestStatus(String status) async {
    if (_isSaving || widget.supportRequestRef == null) return;
    safeSetState(() => _isSaving = true);
    try {
      final normalized = _normalizedStatus(status);
      await widget.supportRequestRef!.update({
        'status': normalized,
        'readByAdmin': true,
        if (normalized == _statusClosed) 'hasNewAdminReply': false,
        if (normalized == _statusClosed) 'hasUnreadReply': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensagem atualizada com sucesso.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao atualizar mensagem: $e')),
      );
    } finally {
      if (mounted) safeSetState(() => _isSaving = false);
    }
  }

  Future<void> _markAsRead() async {
    if (_isSaving || widget.supportRequestRef == null) return;
    safeSetState(() => _isSaving = true);
    try {
      await widget.supportRequestRef!.update({
        'readByAdmin': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensagem marcada como lida.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao marcar como lida: $e')),
      );
    } finally {
      if (mounted) safeSetState(() => _isSaving = false);
    }
  }

  Future<void> _openReplySheet({
    required String currentReply,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _AdminReplyPage(
          supportRequestRef: widget.supportRequestRef,
          initialReply: currentReply,
        ),
      ),
    );
    if (!mounted || saved != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resposta enviada com sucesso.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!currentUserIsAdmin) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Center(
          child: Text(
            'Acesso restrito.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    if (widget.supportRequestRef == null) {
      return Scaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
          title: const Text('Mensagem de suporte'),
        ),
        body: Center(
          child: Text(
            'Mensagem não encontrada.',
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.supportRequestRef!
          .withConverter<Map<String, dynamic>>(
            fromFirestore: (snapshot, _) =>
                snapshot.data() ?? <String, dynamic>{},
            toFirestore: (value, _) => value,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!.data();
        if (data == null || data.isEmpty) {
          return Scaffold(
            backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
            appBar: AppBar(
              backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
              title: const Text('Mensagem de suporte'),
            ),
            body: Center(
              child: Text(
                'Mensagem não encontrada.',
                style: FlutterFlowTheme.of(context).bodyMedium,
              ),
            ),
          );
        }

        final subject = (data['subject'] ?? '').toString().trim();
        final message = (data['message'] ?? '').toString().trim();
        final userName = (data['userName'] ?? '').toString().trim();
        final userEmail = (data['userEmail'] ?? '').toString().trim();
        final attachmentUrl = (data['attachmentUrl'] ?? '').toString().trim();
        final adminReply = (data['adminReply'] ?? '').toString().trim();
        final adminReplyBy = (data['adminReplyBy'] ?? '').toString().trim();
        final adminReplyAt = _toDate(data['adminReplyAt']);
        final status = _normalizedStatus((data['status'] ?? '').toString());
        final createdAt = _toDate(data['createdAt']);
        final updatedAt = _toDate(data['updatedAt']);
        final readByAdmin = data['readByAdmin'] == true;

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
                onPressed: () async {
                  context.safePop();
                },
              ),
              title: Text(
                'Mensagem de suporte',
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
                padding: EdgeInsets.fromLTRB(
                  16.0,
                  16.0,
                  16.0,
                  120.0 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18.0),
                  decoration: BoxDecoration(
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: FlutterFlowTheme.of(context).alternate,
                      width: 1.0,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 10.0,
                        color: Color(0x14000000),
                        offset: Offset(0.0, 4.0),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10.0,
                        runSpacing: 10.0,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  _statusColor(status).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Text(
                              _statusLabel(status),
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    color: _statusColor(status),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodySmallIsCustom,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color: readByAdmin
                                  ? const Color(0xFF1B8E3E)
                                      .withValues(alpha: 0.12)
                                  : const Color(0xFFCC8A00)
                                      .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Text(
                              readByAdmin ? 'Lida pelo admin' : 'Não lida',
                              style: FlutterFlowTheme.of(context)
                                  .bodySmall
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodySmallFamily,
                                    color: readByAdmin
                                        ? const Color(0xFF1B8E3E)
                                        : const Color(0xFFCC8A00),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodySmallIsCustom,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      Text(
                        subject.isEmpty ? 'Sem assunto' : subject,
                        style: FlutterFlowTheme.of(context)
                            .titleMedium
                            .override(
                              fontFamily: FlutterFlowTheme.of(context)
                                  .titleMediumFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleMediumIsCustom,
                            ),
                      ),
                      const SizedBox(height: 14.0),
                      Text(
                        'Usuário',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        userName.isEmpty ? '-' : userName,
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        'Email',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        userEmail.isEmpty ? '-' : userEmail,
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        'Criada em',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        createdAt == null
                            ? '-'
                            : DateFormat('dd/MM/yyyy HH:mm').format(createdAt),
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        'Atualizada em',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        updatedAt == null
                            ? '-'
                            : DateFormat('dd/MM/yyyy HH:mm').format(updatedAt),
                        style: FlutterFlowTheme.of(context).bodyMedium,
                      ),
                      const SizedBox(height: 16.0),
                      Text(
                        'Mensagem',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 6.0),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14.0),
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context).primaryBackground,
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(
                            color: FlutterFlowTheme.of(context).alternate,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          message.isEmpty ? '-' : message,
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      Text(
                        'Conversa',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 6.0),
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: widget.supportRequestRef!
                            .collection('messages')
                            .orderBy('createdAt', descending: false)
                            .snapshots(),
                        builder: (context, conversationSnapshot) {
                          final docs =
                              conversationSnapshot.data?.docs ?? const [];
                          if (docs.isEmpty) {
                            return Text(
                              'Sem histórico adicional.',
                              style: FlutterFlowTheme.of(context).bodySmall,
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: docs.map((doc) {
                              final messageData = doc.data();
                              final text =
                                  (messageData['text'] ?? '').toString().trim();
                              if (text.isEmpty) return const SizedBox.shrink();
                              final sender = (messageData['sender'] ?? 'user')
                                  .toString()
                                  .toLowerCase()
                                  .trim();
                              final isAdminMessage = sender == 'admin';
                              final created = _toDate(messageData['createdAt']);
                              final displayName =
                                  (messageData['displayName'] ?? '')
                                      .toString()
                                      .trim();
                              return Align(
                                alignment: isAdminMessage
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 8.0),
                                  padding: const EdgeInsets.all(12.0),
                                  decoration: BoxDecoration(
                                    color: isAdminMessage
                                        ? const Color(0xFFF9F4E8)
                                        : FlutterFlowTheme.of(context)
                                            .primaryBackground,
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(
                                      color: FlutterFlowTheme.of(context)
                                          .alternate,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (isAdminMessage)
                                        Text(
                                          'Resposta do meuBR',
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall
                                              .override(
                                                fontFamily:
                                                    FlutterFlowTheme.of(context)
                                                        .bodySmallFamily,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.0,
                                                useGoogleFonts:
                                                    !FlutterFlowTheme.of(
                                                            context)
                                                        .bodySmallIsCustom,
                                              ),
                                        ),
                                      if (isAdminMessage)
                                        const SizedBox(height: 6.0),
                                      Text(
                                        text,
                                        style: FlutterFlowTheme.of(context)
                                            .bodyMedium,
                                      ),
                                      if (displayName.isNotEmpty ||
                                          created != null) ...[
                                        const SizedBox(height: 6.0),
                                        Text(
                                          [
                                            if (isAdminMessage &&
                                                displayName.isNotEmpty)
                                              displayName,
                                            if (created != null)
                                              DateFormat('dd/MM/yyyy HH:mm')
                                                  .format(created),
                                          ].join(' • '),
                                          style: FlutterFlowTheme.of(context)
                                              .bodySmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(growable: false),
                          );
                        },
                      ),
                      const SizedBox(height: 16.0),
                      if (adminReply.isNotEmpty) ...[
                        Text(
                          'Resposta do meuBR',
                          style: FlutterFlowTheme.of(context).labelMedium,
                        ),
                        const SizedBox(height: 6.0),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14.0),
                          decoration: BoxDecoration(
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).alternate,
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                adminReply,
                                style: FlutterFlowTheme.of(context).bodyMedium,
                              ),
                              if (adminReplyBy.isNotEmpty ||
                                  adminReplyAt != null) ...[
                                const SizedBox(height: 10.0),
                                Text(
                                  [
                                    if (adminReplyBy.isNotEmpty) adminReplyBy,
                                    if (adminReplyAt != null)
                                      DateFormat('dd/MM/yyyy HH:mm')
                                          .format(adminReplyAt),
                                  ].join(' • '),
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 16.0),
                      ],
                      const SizedBox(height: 6.0),
                      Text(
                        'Anexo',
                        style: FlutterFlowTheme.of(context).labelMedium,
                      ),
                      const SizedBox(height: 6.0),
                      if (attachmentUrl.isEmpty)
                        Text(
                          'Sem anexo.',
                          style: FlutterFlowTheme.of(context).bodyMedium,
                        )
                      else
                        FFButtonWidget(
                          onPressed: () async {
                            final uri = Uri.tryParse(attachmentUrl);
                            if (uri == null) return;
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          text: 'Abrir anexo',
                          icon: const Icon(Icons.attach_file, size: 18.0),
                          options: FFButtonOptions(
                            width: double.infinity,
                            height: 46.0,
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            textStyle: FlutterFlowTheme.of(context).bodyMedium,
                            elevation: 0.0,
                            borderSide: BorderSide(
                              color: FlutterFlowTheme.of(context).alternate,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                      const SizedBox(height: 22.0),
                      Text(
                        'Ações administrativas',
                        style: FlutterFlowTheme.of(context).titleSmall.override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).titleSmallFamily,
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .titleSmallIsCustom,
                            ),
                      ),
                      const SizedBox(height: 12.0),
                      Wrap(
                        spacing: 10.0,
                        runSpacing: 10.0,
                        children: [
                          FFButtonWidget(
                            onPressed:
                                _isSaving || readByAdmin ? null : _markAsRead,
                            text: 'Marcar como lida',
                            options: FFButtonOptions(
                              height: 46.0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              color: FlutterFlowTheme.of(context)
                                  .secondaryBackground,
                              textStyle:
                                  FlutterFlowTheme.of(context).bodyMedium,
                              elevation: 0.0,
                              borderSide: BorderSide(
                                color: FlutterFlowTheme.of(context).alternate,
                                width: 1.0,
                              ),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          FFButtonWidget(
                            onPressed: _isSaving
                                ? null
                                : () => _updateRequestStatus('pending'),
                            text: 'Em andamento',
                            options: FFButtonOptions(
                              height: 46.0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              color: const Color(0xFFCC8A00),
                              textStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyMediumFamily,
                                    color: Colors.white,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyMediumIsCustom,
                                  ),
                              elevation: 0.0,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          FFButtonWidget(
                            onPressed: _isSaving
                                ? null
                                : () => _updateRequestStatus('closed'),
                            text: 'Resolvida',
                            options: FFButtonOptions(
                              height: 46.0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              color: FlutterFlowTheme.of(context).primary,
                              textStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyMediumFamily,
                                    color: Colors.white,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyMediumIsCustom,
                                  ),
                              elevation: 0.0,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          FFButtonWidget(
                            onPressed: _isSaving
                                ? null
                                : () async {
                                    await _openReplySheet(
                                      currentReply: adminReply,
                                    );
                                  },
                            text: adminReply.isNotEmpty
                                ? 'Editar resposta'
                                : 'Responder usuário',
                            options: FFButtonOptions(
                              height: 46.0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              color: const Color(0xFF1B8E3E),
                              textStyle: FlutterFlowTheme.of(context)
                                  .bodyMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .bodyMediumFamily,
                                    color: Colors.white,
                                    letterSpacing: 0.0,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .bodyMediumIsCustom,
                                  ),
                              elevation: 0.0,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AdminReplyPage extends StatefulWidget {
  const _AdminReplyPage({
    required this.supportRequestRef,
    required this.initialReply,
  });

  final DocumentReference? supportRequestRef;
  final String initialReply;

  @override
  State<_AdminReplyPage> createState() => _AdminReplyPageState();
}

class _AdminReplyPageState extends State<_AdminReplyPage> {
  late final TextEditingController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialReply);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite uma resposta para o usuário.')),
      );
      return;
    }
    if (_isSaving || widget.supportRequestRef == null) return;

    setState(() => _isSaving = true);
    try {
      final adminName = currentUserDisplayName.isNotEmpty
          ? currentUserDisplayName
          : (currentUserEmail.isNotEmpty ? currentUserEmail : 'Admin');
      await widget.supportRequestRef!.collection('messages').add({
        'text': trimmed,
        'sender': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
        'displayName': adminName,
      });
      await widget.supportRequestRef!.update({
        'adminReply': trimmed,
        'adminReplyAt': FieldValue.serverTimestamp(),
        'adminReplyBy': adminName,
        'status': 'answered',
        'readByAdmin': true,
        'hasNewAdminReply': true,
        'hasUnreadReply': true,
        'lastMessageText': trimmed,
        'lastMessageBy': 'admin',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar resposta: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    return Scaffold(
      backgroundColor: theme.primaryBackground,
      appBar: AppBar(
        backgroundColor: theme.secondaryBackground,
        elevation: 1.0,
        title: const Text('Resposta do meuBR'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Digite a resposta para o usuário:',
                style: theme.bodyMedium,
              ),
              const SizedBox(height: 10.0),
              Expanded(
                child: TextFormField(
                  controller: _controller,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  minLines: 10,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'Escreva aqui...',
                    alignLabelWithHint: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: theme.alternate,
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: theme.primary,
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              FFButtonWidget(
                onPressed: _isSaving ? null : _submit,
                text: _isSaving ? 'Enviando...' : 'Enviar resposta',
                options: FFButtonOptions(
                  width: double.infinity,
                  height: 48.0,
                  color: theme.primary,
                  textStyle: theme.titleSmall.override(
                    fontFamily: theme.titleSmallFamily,
                    color: Colors.white,
                    letterSpacing: 0.0,
                    useGoogleFonts: !theme.titleSmallIsCustom,
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
