import 'dart:math' as math;

import 'models.dart';

/// Thrown when layout input is structurally invalid (not page-level trim).
class LayoutException implements Exception {
  const LayoutException(this.message);

  final String message;

  @override
  String toString() => 'LayoutException: $message';
}

/// Lays pages out as one continuous vertical strip.
///
/// Implements `docs/05-scroll-engine.md` §5.2:
///
/// ```text
/// scale_i   = W / effectiveWidth_i
/// dispH_i   = effectiveHeight_i * scale_i
/// top_i     = (first valid ? 0 : cursor + gap_i)
/// cursor    = top_i + dispH_i
/// T         = cursor
/// ```
ScoreLayout layoutScore({
  required double viewportWidth,
  required List<PageSpec> pages,
  LayoutConfig config = const LayoutConfig(),
}) {
  if (!viewportWidth.isFinite || viewportWidth <= 0) {
    throw const LayoutException('viewportWidth must be finite and > 0');
  }

  final laidOut = <PageLayout>[];
  final invalid = <int>[];
  var cursor = 0.0;

  for (var index = 0; index < pages.length; index++) {
    final page = pages[index];
    if (!page.isValid) {
      invalid.add(index);
      continue;
    }

    final effectiveWidth = page.effectiveWidth;
    final effectiveHeight = page.effectiveHeight;
    final scale = viewportWidth / effectiveWidth;
    final displayHeight = effectiveHeight * scale;

    if (!scale.isFinite ||
        scale <= 0 ||
        !displayHeight.isFinite ||
        displayHeight <= 0) {
      invalid.add(index);
      continue;
    }

    final gap = config.gapBefore(index);
    if (!gap.isFinite) {
      throw LayoutException('gap for page $index must be finite');
    }

    final top = laidOut.isEmpty ? 0.0 : cursor + gap;
    final sourceLeft = page.trimLeft * page.width;
    final sourceTop = page.trimTop * page.height;
    final sourceWidth = page.width * (1.0 - page.trimLeft - page.trimRight);
    final sourceHeight = page.height * (1.0 - page.trimTop - page.trimBottom);

    laidOut.add(
      PageLayout(
        index: index,
        top: top,
        displayHeight: displayHeight,
        scale: scale,
        sourceLeft: sourceLeft,
        sourceTop: sourceTop,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
      ),
    );

    cursor = top + displayHeight;
  }

  return ScoreLayout(
    viewportWidth: viewportWidth,
    pages: List<PageLayout>.unmodifiable(laidOut),
    totalHeight: math.max(0.0, cursor),
    invalidPageIndices: List<int>.unmodifiable(invalid),
  );
}
