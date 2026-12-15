import 'dart:math' as math;

/// A source page after rotation, before layout.
///
/// [width] / [height] are the effective (rotated) pixel dimensions. Trim
/// values are fractions in `[0, 1)` of the effective page dimensions, matching
/// `docs/05-scroll-engine.md` §5.2.1.
class PageSpec {
  const PageSpec({
    required this.width,
    required this.height,
    this.trimTop = 0,
    this.trimRight = 0,
    this.trimBottom = 0,
    this.trimLeft = 0,
  });

  final double width;
  final double height;
  final double trimTop;
  final double trimRight;
  final double trimBottom;
  final double trimLeft;

  double get effectiveWidth => width * (1.0 - trimLeft - trimRight);
  double get effectiveHeight => height * (1.0 - trimTop - trimBottom);

  bool get hasValidDimensions =>
      width.isFinite && height.isFinite && width > 0 && height > 0;

  bool get hasValidTrim =>
      trimTop >= 0 &&
      trimTop <= 0.4 &&
      trimRight >= 0 &&
      trimRight <= 0.4 &&
      trimBottom >= 0 &&
      trimBottom <= 0.4 &&
      trimLeft >= 0 &&
      trimLeft <= 0.4 &&
      trimTop + trimBottom < 1.0 &&
      trimLeft + trimRight < 1.0;

  bool get isValid => hasValidDimensions && hasValidTrim;
}

/// Global/page-level gap configuration. Indexes are original page indexes.
class LayoutConfig {
  const LayoutConfig({
    this.gap = 24,
    this.pageGaps = const <int, double>{},
  });

  final double gap;
  final Map<int, double> pageGaps;

  double gapBefore(int pageIndex) {
    if (pageIndex == 0) return 0;
    return pageGaps[pageIndex] ?? gap;
  }
}

/// A laid-out page in content coordinates.
class PageLayout {
  const PageLayout({
    required this.index,
    required this.top,
    required this.displayHeight,
    required this.scale,
    required this.sourceTop,
    required this.sourceLeft,
    required this.sourceWidth,
    required this.sourceHeight,
  });

  /// Original page index (skipped pages keep their original index).
  final int index;

  /// Content-coordinate top.
  final double top;

  /// Rendered display height.
  final double displayHeight;

  /// Source-to-display scale.
  final double scale;

  /// Source rect inside the original image, in image pixels.
  final double sourceTop;
  final double sourceLeft;
  final double sourceWidth;
  final double sourceHeight;

  double get bottom => top + displayHeight;
}

/// Result of [layoutScore].
class ScoreLayout {
  ScoreLayout({
    required this.viewportWidth,
    required this.pages,
    required this.totalHeight,
    required this.invalidPageIndices,
  });

  final double viewportWidth;
  final List<PageLayout> pages;

  /// Content height `T` (sum of display heights and gaps).
  final double totalHeight;

  /// Pages skipped because of invalid dimensions/trim.
  final List<int> invalidPageIndices;

  bool get isEmpty => pages.isEmpty;

  PageLayout? pageForContent(double content) {
    for (final page in pages) {
      if (content < page.top) return null;
      if (content <= page.bottom) return page;
    }
    return pages.isEmpty ? null : pages.last;
  }

  double clampContent(double content) =>
      content.clamp(0.0, math.max(0.0, totalHeight)).toDouble();
}
