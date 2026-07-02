import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_theme.dart';
import '/widgets/business_banner_frame.dart';
import '/widgets/business_banner_utils.dart';

class BannerAdjustmentResult {
  const BannerAdjustmentResult({
    required this.offsetX,
    required this.offsetY,
    required this.scale,
  });

  final double offsetX;
  final double offsetY;
  final double scale;
}

class AdjustBannerWidget extends StatefulWidget {
  const AdjustBannerWidget({
    super.key,
    required this.imageProvider,
    this.initialOffsetX = 0.0,
    this.initialOffsetY = 0.0,
    this.initialScale = 1.0,
  });

  final ImageProvider imageProvider;
  final double initialOffsetX;
  final double initialOffsetY;
  final double initialScale;

  @override
  State<AdjustBannerWidget> createState() => _AdjustBannerWidgetState();
}

class _AdjustBannerWidgetState extends State<AdjustBannerWidget> {
  Size? _imageSize;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  Offset _normalizedOffset = Offset.zero;
  double _scale = 1.0;
  Offset _gestureStartFocal = Offset.zero;
  Offset _gestureStartPixelOffset = Offset.zero;
  double _gestureStartScale = 1.0;
  Size? _lastFrameSize;

  String _t(String pt, String en) {
    final lang = Localizations.localeOf(context).languageCode.toLowerCase();
    return lang.startsWith('pt') ? pt : en;
  }

  @override
  void initState() {
    super.initState();
    _normalizedOffset = Offset(
      widget.initialOffsetX.clamp(-1.0, 1.0),
      widget.initialOffsetY.clamp(-1.0, 1.0),
    );
    _scale = clampBusinessBannerScale(widget.initialScale);
    _resolveImage();
  }

  @override
  void didUpdateWidget(covariant AdjustBannerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageProvider != widget.imageProvider) {
      _resolveImage();
    }
  }

  @override
  void dispose() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    super.dispose();
  }

  void _resolveImage() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    final stream = widget.imageProvider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      setState(() {
        _imageSize = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
      });
    });
    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  void _reset() {
    setState(() {
      _normalizedOffset = Offset.zero;
      _scale = 1.0;
    });
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _gestureStartFocal = details.focalPoint;
    _gestureStartScale = _scale;

    if (_imageSize == null || _lastFrameSize == null) {
      _gestureStartPixelOffset = Offset.zero;
      return;
    }

    final layout = computeBusinessBannerLayout(
      imageSize: _imageSize!,
      frameSize: _lastFrameSize!,
      scale: _scale,
    );
    _gestureStartPixelOffset = businessBannerPixelOffsetFromNormalized(
      layout: layout,
      offsetX: _normalizedOffset.dx,
      offsetY: _normalizedOffset.dy,
    );
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (_imageSize == null || _lastFrameSize == null) return;

    final nextScale =
        clampBusinessBannerScale(_gestureStartScale * details.scale);
    final layout = computeBusinessBannerLayout(
      imageSize: _imageSize!,
      frameSize: _lastFrameSize!,
      scale: nextScale,
    );
    final delta = details.focalPoint - _gestureStartFocal;
    final unclamped = _gestureStartPixelOffset + delta;
    final clamped = clampBusinessBannerPixelOffset(
      layout: layout,
      pixelOffset: unclamped,
    );
    final normalized = businessBannerNormalizedOffsetFromPixel(
      layout: layout,
      pixelOffset: clamped,
    );

    setState(() {
      _scale = nextScale;
      _normalizedOffset = normalized;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        title: Text(_t('Ajustar banner', 'Adjust Banner')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 18.0, 16.0, 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _t('Adjust your banner to fit', 'Adjust your banner to fit'),
                textAlign: TextAlign.center,
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                      fontFamily: FlutterFlowTheme.of(context).bodyMediumFamily,
                      color: FlutterFlowTheme.of(context).secondaryText,
                      letterSpacing: 0.0,
                      useGoogleFonts:
                          !FlutterFlowTheme.of(context).bodyMediumIsCustom,
                    ),
              ),
              const SizedBox(height: 18.0),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final frameWidth = constraints.maxWidth;
                        final frameHeight =
                            frameWidth / kBusinessProfileBannerAspectRatio;
                        _lastFrameSize = Size(frameWidth, frameHeight);

                        return GestureDetector(
                          onScaleStart: _handleScaleStart,
                          onScaleUpdate: _handleScaleUpdate,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: const Color(0xFFDFB23C).withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 10.0,
                                      color: Color(0x16000000),
                                      offset: Offset(0.0, 4.0),
                                    ),
                                  ],
                                ),
                                child: BusinessBannerFrame(
                                  imageProvider: widget.imageProvider,
                                  offsetX: _normalizedOffset.dx,
                                  offsetY: _normalizedOffset.dy,
                                  scale: _scale,
                                  aspectRatio:
                                      kBusinessProfileBannerAspectRatio,
                                  borderRadius: BorderRadius.circular(20.0),
                                  backgroundColor: FlutterFlowTheme.of(context)
                                      .secondaryBackground,
                                ),
                              ),
                              const SizedBox(height: 18.0),
                              Text(
                                _t(
                                  'Arraste para reposicionar e use pinça para zoom.',
                                  'Drag to reposition and pinch to zoom.',
                                ),
                                textAlign: TextAlign.center,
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
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(_t('Cancelar', 'Cancel')),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: Text(_t('Resetar', 'Reset')),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(
                        BannerAdjustmentResult(
                          offsetX: _normalizedOffset.dx,
                          offsetY: _normalizedOffset.dy,
                          scale: _scale,
                        ),
                      ),
                      child: Text(_t('Salvar', 'Save')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
