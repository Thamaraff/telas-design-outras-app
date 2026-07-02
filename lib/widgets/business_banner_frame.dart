import 'package:flutter/material.dart';

import '/widgets/business_banner_utils.dart';

class BusinessBannerFrame extends StatefulWidget {
  const BusinessBannerFrame({
    super.key,
    required this.imageProvider,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.scale = 1.0,
    this.aspectRatio,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.loadingWidget,
    this.errorWidget,
  }) : assert(
          aspectRatio != null || height != null,
          'Provide either aspectRatio or height.',
        );

  final ImageProvider imageProvider;
  final double offsetX;
  final double offsetY;
  final double scale;
  final double? aspectRatio;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  @override
  State<BusinessBannerFrame> createState() => _BusinessBannerFrameState();
}

class _BusinessBannerFrameState extends State<BusinessBannerFrame> {
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  Size? _imageSize;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _resolveImage();
  }

  @override
  void didUpdateWidget(covariant BusinessBannerFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageProvider != widget.imageProvider) {
      _resolveImage();
    }
  }

  @override
  void dispose() {
    _removeImageListener();
    super.dispose();
  }

  void _removeImageListener() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
  }

  void _resolveImage() {
    _removeImageListener();
    _imageSize = null;
    _loadError = null;

    final stream = widget.imageProvider.resolve(const ImageConfiguration());
    final listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        setState(() {
          _imageSize = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          );
          _loadError = null;
        });
      },
      onError: (error, _) {
        if (!mounted) return;
        setState(() {
          _loadError = error;
        });
      },
    );
    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.height != null
        ? SizedBox(
            width: double.infinity,
            height: widget.height,
            child: _buildFrame(context),
          )
        : AspectRatio(
            aspectRatio:
                widget.aspectRatio ?? kBusinessProfileBannerAspectRatio,
            child: _buildFrame(context),
          );

    if (widget.borderRadius == null) return content;

    return ClipRRect(
      borderRadius: widget.borderRadius!,
      child: content,
    );
  }

  Widget _buildFrame(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final frameSize = Size(
          constraints.maxWidth,
          constraints.maxHeight,
        );
        final backgroundColor = widget.backgroundColor ??
            Theme.of(context).colorScheme.surfaceContainerHighest;

        if (_loadError != null) {
          return Container(
            color: backgroundColor,
            child: widget.errorWidget ??
                Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Theme.of(context).hintColor,
                  ),
                ),
          );
        }

        if (_imageSize == null) {
          return Container(
            color: backgroundColor,
            child: widget.loadingWidget ??
                const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
          );
        }

        final layout = computeBusinessBannerLayout(
          imageSize: _imageSize!,
          frameSize: frameSize,
          scale: widget.scale,
        );
        final pixelOffset = businessBannerPixelOffsetFromNormalized(
          layout: layout,
          offsetX: widget.offsetX,
          offsetY: widget.offsetY,
        );

        return ColoredBox(
          color: backgroundColor,
          child: ClipRect(
            child: Transform.translate(
              offset: pixelOffset,
              child: Center(
                child: OverflowBox(
                  minWidth: layout.renderedSize.width,
                  maxWidth: layout.renderedSize.width,
                  minHeight: layout.renderedSize.height,
                  maxHeight: layout.renderedSize.height,
                  child: SizedBox(
                    width: layout.renderedSize.width,
                    height: layout.renderedSize.height,
                    child: Image(
                      image: widget.imageProvider,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                    ),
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
