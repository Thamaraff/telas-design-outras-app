import '/flutter_flow/flutter_flow_util.dart';
import 'duvidas_sugestoes_widget.dart' show DuvidasSugestoesWidget;
import 'package:flutter/material.dart';

class DuvidasSugestoesModel extends FlutterFlowModel<DuvidasSugestoesWidget> {
  FocusNode? assuntoFocusNode;
  TextEditingController? assuntoTextController;
  String? Function(BuildContext, String?)? assuntoTextControllerValidator;

  FocusNode? mensagemFocusNode;
  TextEditingController? mensagemTextController;
  String? Function(BuildContext, String?)? mensagemTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    assuntoFocusNode?.dispose();
    assuntoTextController?.dispose();
    mensagemFocusNode?.dispose();
    mensagemTextController?.dispose();
  }
}
