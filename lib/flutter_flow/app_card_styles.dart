import 'package:flutter/material.dart';
import 'flutter_flow_theme.dart';

/// Global card style helper for future UI cards.
/// This file is intentionally additive-only to avoid impacting existing screens.
class AppCardStyles {
  static const double radius = 10.0;
  static const Color borderColor = Color(0xFFDFB23C);
  static const double borderWidth = 0.7;
  static const Color shadowColor = Color(0x337A7A7A);
  static const Offset shadowOffset = Offset(0.0, 2.0);
  static const double shadowBlur = 0.0;

  /// Primary style requested for profile/menu/listing/notification cards.
  static BoxDecoration highlightedCard(BuildContext context, {Color? color}) {
    return BoxDecoration(
      color: color ?? FlutterFlowTheme.of(context).secondaryBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor,
        width: borderWidth,
      ),
      boxShadow: const [
        BoxShadow(
          color: shadowColor,
          offset: shadowOffset,
          blurRadius: shadowBlur,
        ),
      ],
    );
  }

  static TextStyle cardTitleStyle(BuildContext context) =>
      FlutterFlowTheme.of(context).titleMedium.override(
            fontFamily: FlutterFlowTheme.of(context).titleMediumFamily,
            color: FlutterFlowTheme.of(context).primaryText,
            useGoogleFonts: !FlutterFlowTheme.of(context).titleMediumIsCustom,
          );

  static TextStyle cardBodyStyle(BuildContext context) =>
      FlutterFlowTheme.of(context).bodyMedium.override(
            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
            color: FlutterFlowTheme.of(context).primaryText,
            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
          );

  static TextStyle cardLabelStyle(BuildContext context) =>
      FlutterFlowTheme.of(context).bodyMedium.override(
            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
            color: FlutterFlowTheme.of(context).primaryText,
            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
          );

  static TextStyle cardActionStyle(BuildContext context) =>
      FlutterFlowTheme.of(context).bodyMedium.override(
            fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
            color: FlutterFlowTheme.of(context).primaryText,
            fontWeight: FontWeight.w600,
            useGoogleFonts: !FlutterFlowTheme.of(context).bodyMediumIsCustom,
          );
}
