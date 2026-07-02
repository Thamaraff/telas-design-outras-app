import 'dart:math' as math;

import 'package:flutter/material.dart';

const double kBusinessProfileBannerAspectRatio = 3 / 2;
const double kBusinessBannerMinScale = 1.0;
const double kBusinessBannerMaxScale = 2.4;

double clampBusinessBannerScale(double value) {
  if (!value.isFinite) return kBusinessBannerMinScale;
  return value
      .clamp(
        kBusinessBannerMinScale,
        kBusinessBannerMaxScale,
      )
      .toDouble();
}

class BusinessBannerLayout {
  const BusinessBannerLayout({
    required this.renderedSize,
    required this.maxDx,
    required this.maxDy,
  });

  final Size renderedSize;
  final double maxDx;
  final double maxDy;
}

BusinessBannerLayout computeBusinessBannerLayout({
  required Size imageSize,
  required Size frameSize,
  required double scale,
}) {
  final safeScale = clampBusinessBannerScale(scale);
  final fitted = applyBoxFit(BoxFit.cover, imageSize, frameSize);
  final renderedSize = Size(
    fitted.destination.width * safeScale,
    fitted.destination.height * safeScale,
  );
  final maxDx = math.max((renderedSize.width - frameSize.width) / 2, 0.0);
  final maxDy = math.max((renderedSize.height - frameSize.height) / 2, 0.0);
  return BusinessBannerLayout(
    renderedSize: renderedSize,
    maxDx: maxDx,
    maxDy: maxDy,
  );
}

Offset businessBannerPixelOffsetFromNormalized({
  required BusinessBannerLayout layout,
  required double offsetX,
  required double offsetY,
}) {
  return Offset(
    offsetX.clamp(-1.0, 1.0) * layout.maxDx,
    offsetY.clamp(-1.0, 1.0) * layout.maxDy,
  );
}

Offset clampBusinessBannerPixelOffset({
  required BusinessBannerLayout layout,
  required Offset pixelOffset,
}) {
  return Offset(
    pixelOffset.dx.clamp(-layout.maxDx, layout.maxDx).toDouble(),
    pixelOffset.dy.clamp(-layout.maxDy, layout.maxDy).toDouble(),
  );
}

Offset businessBannerNormalizedOffsetFromPixel({
  required BusinessBannerLayout layout,
  required Offset pixelOffset,
}) {
  return Offset(
    layout.maxDx <= 0
        ? 0.0
        : (pixelOffset.dx / layout.maxDx).clamp(-1.0, 1.0).toDouble(),
    layout.maxDy <= 0
        ? 0.0
        : (pixelOffset.dy / layout.maxDy).clamp(-1.0, 1.0).toDouble(),
  );
}
