import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/index.dart';
import 'cadastrar_evento_widget.dart' show CadastrarEventoWidget;
import 'package:flutter/material.dart';

class CadastrarEventoModel extends FlutterFlowModel<CadastrarEventoWidget> {
  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  // State field(s) for NomedoEvento widget.
  FocusNode? nomedoEventoFocusNode;
  TextEditingController? nomedoEventoTextController;
  String? Function(BuildContext, String?)? nomedoEventoTextControllerValidator;
  String? _nomedoEventoTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  // State field(s) for OrganizerName widget.
  FocusNode? organizerNameFocusNode;
  TextEditingController? organizerNameTextController;
  String? Function(BuildContext, String?)? organizerNameTextControllerValidator;

  // State field(s) for OrganizerInstagram widget.
  FocusNode? organizerInstagramFocusNode;
  TextEditingController? organizerInstagramTextController;
  String? Function(BuildContext, String?)?
      organizerInstagramTextControllerValidator;

  bool isDataUploading_uploadData69f = false;
  FFUploadedFile uploadedLocalFile_uploadData69f =
      FFUploadedFile(bytes: Uint8List.fromList([]));
  String uploadedFileUrl_uploadData69f = '';

  DateTime? datePicked;
  // State field(s) for CategorialList widget.
  FormFieldController<String>? categorialListValueController;
  // State field(s) for horario widget.
  FocusNode? horarioFocusNode;
  TextEditingController? horarioTextController;
  String? Function(BuildContext, String?)? horarioTextControllerValidator;
  String? _horarioTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

  // State field(s) for PalavraChave widget.
  FocusNode? palavraChaveFocusNode;
  TextEditingController? palavraChaveTextController;
  String? Function(BuildContext, String?)? palavraChaveTextControllerValidator;
  // State field(s) for Website widget.
  FocusNode? websiteFocusNode;
  TextEditingController? websiteTextController;
  String? Function(BuildContext, String?)? websiteTextControllerValidator;
  // State field(s) for Endereco widget.
  FocusNode? enderecoFocusNode;
  TextEditingController? enderecoTextController;
  String? Function(BuildContext, String?)? enderecoTextControllerValidator;
  String? _enderecoTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Field is required';
    }

    return null;
  }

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

  // State field(s) for MAps widget.
  FFPlace mApsValue = FFPlace();
  // State field(s) for SwitchListTile widget.
  bool? switchListTileValue;
  // State field(s) for valor widget.
  FocusNode? valorFocusNode;
  TextEditingController? valorTextController;
  String? Function(BuildContext, String?)? valorTextControllerValidator;
  // State field(s) for Checkbox widget.
  bool? checkboxValue;

  @override
  void initState(BuildContext context) {
    nomedoEventoTextControllerValidator = _nomedoEventoTextControllerValidator;
    horarioTextControllerValidator = _horarioTextControllerValidator;
    enderecoTextControllerValidator = _enderecoTextControllerValidator;
    descricaoTextControllerValidator = _descricaoTextControllerValidator;
  }

  @override
  void dispose() {
    nomedoEventoFocusNode?.dispose();
    nomedoEventoTextController?.dispose();
    organizerNameFocusNode?.dispose();
    organizerNameTextController?.dispose();
    organizerInstagramFocusNode?.dispose();
    organizerInstagramTextController?.dispose();

    horarioFocusNode?.dispose();
    horarioTextController?.dispose();

    palavraChaveFocusNode?.dispose();
    palavraChaveTextController?.dispose();

    websiteFocusNode?.dispose();
    websiteTextController?.dispose();

    enderecoFocusNode?.dispose();
    enderecoTextController?.dispose();

    descricaoFocusNode?.dispose();
    descricaoTextController?.dispose();

    valorFocusNode?.dispose();
    valorTextController?.dispose();
  }

  /// Additional helper methods.
  String? get categorialListValue => categorialListValueController?.value;
}
