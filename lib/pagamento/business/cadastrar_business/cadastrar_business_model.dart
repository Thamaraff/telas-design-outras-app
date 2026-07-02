import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/index.dart';
import 'cadastrar_business_widget.dart' show CadastrarBusinessWidget;
import 'package:flutter/material.dart';

class CadastrarBusinessModel extends FlutterFlowModel<CadastrarBusinessWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for Nome widget.
  FocusNode? nomeFocusNode;
  TextEditingController? nomeTextController;
  String? Function(BuildContext, String?)? nomeTextControllerValidator;
  String? _nomeTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  bool isDataUploading_uploadData69f3 = false;
  FFUploadedFile uploadedLocalFile_uploadData69f3 =
      FFUploadedFile(bytes: Uint8List.fromList([]));
  String uploadedFileUrl_uploadData69f3 = '';

  // State field(s) for Categoria widget.
  FormFieldController<String>? categoriaValueController;
  // State field(s) for Descricao widget.
  FocusNode? descricaoFocusNode;
  TextEditingController? descricaoTextController;
  String? Function(BuildContext, String?)? descricaoTextControllerValidator;
  String? _descricaoTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  // State field(s) for palavraschaves widget.
  FocusNode? palavraschavesFocusNode;
  TextEditingController? palavraschavesTextController;
  String? Function(BuildContext, String?)?
      palavraschavesTextControllerValidator;
  String? _palavraschavesTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  // State field(s) for website widget.
  FocusNode? websiteFocusNode;
  TextEditingController? websiteTextController;
  String? Function(BuildContext, String?)? websiteTextControllerValidator;
  // State field(s) for URLinsta widget.
  FocusNode? uRLinstaFocusNode;
  TextEditingController? uRLinstaTextController;
  String? Function(BuildContext, String?)? uRLinstaTextControllerValidator;
  // State field(s) for telefone widget.
  FocusNode? telefoneFocusNode;
  TextEditingController? telefoneTextController;
  String? Function(BuildContext, String?)? telefoneTextControllerValidator;
  // State field(s) for Endereco widget.
  FocusNode? enderecoFocusNode;
  TextEditingController? enderecoTextController;
  String? Function(BuildContext, String?)? enderecoTextControllerValidator;
  // State field(s) for SwitchListTile widget.
  bool? switchListTileValue;
  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();

  @override
  void initState(BuildContext context) {
    nomeTextControllerValidator = _nomeTextControllerValidator;
    descricaoTextControllerValidator = _descricaoTextControllerValidator;
    palavraschavesTextControllerValidator =
        _palavraschavesTextControllerValidator;
  }

  @override
  void dispose() {
    nomeFocusNode?.dispose();
    nomeTextController?.dispose();

    descricaoFocusNode?.dispose();
    descricaoTextController?.dispose();

    palavraschavesFocusNode?.dispose();
    palavraschavesTextController?.dispose();

    websiteFocusNode?.dispose();
    websiteTextController?.dispose();

    uRLinstaFocusNode?.dispose();
    uRLinstaTextController?.dispose();

    telefoneFocusNode?.dispose();
    telefoneTextController?.dispose();

    enderecoFocusNode?.dispose();
    enderecoTextController?.dispose();
  }

  /// Additional helper methods.
  String? get categoriaValue => categoriaValueController?.value;
}
