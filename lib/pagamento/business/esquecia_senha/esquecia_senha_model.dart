import '/flutter_flow/flutter_flow_util.dart';
import 'esquecia_senha_widget.dart' show EsqueciaSenhaWidget;
import 'package:flutter/material.dart';

class EsqueciaSenhaModel extends FlutterFlowModel<EsqueciaSenhaWidget> {
  ///  State fields for stateful widgets in this component.

  // State field(s) for emailAddress_Login widget.
  FocusNode? emailAddressLoginFocusNode;
  TextEditingController? emailAddressLoginTextController;
  String? Function(BuildContext, String?)?
      emailAddressLoginTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    emailAddressLoginFocusNode?.dispose();
    emailAddressLoginTextController?.dispose();
  }
}
