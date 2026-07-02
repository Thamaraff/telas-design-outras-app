import '/backend/backend.dart';
import '/pagamento/business/impulsionar_anuncio/impulsionar_anuncio_widget.dart';
import 'package:flutter/material.dart';

class ImpulsionarAnuncioOnlineWidget extends StatelessWidget {
  const ImpulsionarAnuncioOnlineWidget({
    super.key,
    required this.businessRef,
  });

  final DocumentReference? businessRef;

  @override
  Widget build(BuildContext context) {
    return ImpulsionarAnuncioWidget(
      businessRef: businessRef,
      onlinePresentation: true,
    );
  }
}
