import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';

class ExpandableDescriptionText extends StatefulWidget {
  const ExpandableDescriptionText({
    super.key,
    required this.text,
    required this.seeMoreText,
    required this.seeLessText,
    this.style,
    this.textAlign = TextAlign.start,
    this.collapsedMaxLines = 3,
  });

  final String text;
  final String seeMoreText;
  final String seeLessText;
  final TextStyle? style;
  final TextAlign textAlign;
  final int collapsedMaxLines;

  @override
  State<ExpandableDescriptionText> createState() =>
      _ExpandableDescriptionTextState();
}

class _ExpandableDescriptionTextState extends State<ExpandableDescriptionText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final trimmed = widget.text.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final textStyle = widget.style ?? FlutterFlowTheme.of(context).bodyMedium;

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: trimmed, style: textStyle),
          textDirection: Directionality.of(context),
          textAlign: widget.textAlign,
          maxLines: widget.collapsedMaxLines,
        )..layout(maxWidth: constraints.maxWidth);

        final exceedsCollapsedLines = painter.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trimmed,
              textAlign: widget.textAlign,
              style: textStyle,
              maxLines: _isExpanded ? null : widget.collapsedMaxLines,
              overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (exceedsCollapsedLines) ...[
              const SizedBox(height: 6.0),
              InkWell(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isExpanded ? widget.seeLessText : widget.seeMoreText,
                      style: FlutterFlowTheme.of(context).bodySmall.override(
                            fontFamily:
                                FlutterFlowTheme.of(context).bodySmallFamily,
                            color: const Color(0xFF7A7A7A),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.0,
                            useGoogleFonts: !FlutterFlowTheme.of(context)
                                .bodySmallIsCustom,
                          ),
                    ),
                    const SizedBox(width: 2.0),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 16.0,
                      color: const Color(0xFF7A7A7A),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
