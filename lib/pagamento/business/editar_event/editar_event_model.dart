import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'editar_event_widget.dart' show EditarEventWidget;
import 'package:flutter/material.dart';

class EditarEventModel extends FlutterFlowModel<EditarEventWidget> {
  ///  State fields for stateful widgets in this page.

  bool isDataUploading_uploadDataUmddg = false;
  FFUploadedFile uploadedLocalFile_uploadDataUmddg =
      FFUploadedFile(bytes: Uint8List.fromList([]));
  String uploadedFileUrl_uploadDataUmddg = '';

  // State field(s) for data widget.
  FocusNode? dataFocusNode;
  TextEditingController? dataTextController;
  String? Function(BuildContext, String?)? dataTextControllerValidator;
  // State field(s) for horario widget.
  FocusNode? horarioFocusNode;
  TextEditingController? horarioTextController;
  String? Function(BuildContext, String?)? horarioTextControllerValidator;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode1;
  TextEditingController? textController3;
  String? Function(BuildContext, String?)? textController3Validator;
  // State field(s) for Local widget.
  FocusNode? localFocusNode;
  TextEditingController? localTextController;
  String? Function(BuildContext, String?)? localTextControllerValidator;
  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();
  // State field(s) for preco widget.
  FocusNode? precoFocusNode;
  TextEditingController? precoTextController;
  String? Function(BuildContext, String?)? precoTextControllerValidator;
  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode2;
  TextEditingController? textController6;
  String? Function(BuildContext, String?)? textController6Validator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    dataFocusNode?.dispose();
    dataTextController?.dispose();

    horarioFocusNode?.dispose();
    horarioTextController?.dispose();

    textFieldFocusNode1?.dispose();
    textController3?.dispose();

    localFocusNode?.dispose();
    localTextController?.dispose();

    precoFocusNode?.dispose();
    precoTextController?.dispose();

    textFieldFocusNode2?.dispose();
    textController6?.dispose();
  }
}
