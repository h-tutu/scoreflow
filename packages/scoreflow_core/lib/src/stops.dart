import 'dart:math' as math;

import 'models.dart';

/// Default bottom safe area for page turns: keep the page bottom above the
/// control bar. Mirrors `docs/05-scroll-engine.md` §5.4.3.
double bottomSafeFor({
  required double viewportHeight,
  double controlBarHeight = 0,
  double inset = 18,
}) {
  if (!viewportHeight.isFinite || viewportHeight <= 0) {
    throw ArgumentError.value(viewportHeight, 'viewportHeight');
  }
  final raw = viewportHeight - controlBarHeight - inset;
  return raw.clamp(0.6 * viewportHeight, 0.94 * viewportHeight).toDouble();
}

/// Builds monotonic page-turn stops for the page engine.
///
/// A stop is added at each page top (unless it is effectively the current
/// stop). If a page is taller than [fullPageRatio] of the viewport, a second
/// stop is added so its bottom lands inside [bottomSafe].
List<double> buildStops({
  required ScoreLayout layout,
  required double viewportHeight,
  required double bottomSafe,
  double minGap = 12,
  double fullPageRatio = 0.72,
  double halfPageMinRatio = 0.25,
}) {
  if (!viewportHeight.isFinite || viewportHeight <= 0) {
    throw ArgumentError.value(viewportHeight, 'viewportHeight');
  }
  if (!bottomSafe.isFinite) {
    throw ArgumentError.value(bottomSafe, 'bottomSafe');
  }

  final halfPageMin = halfPageMinRatio * viewportHeight;
  final fullPageMin = fullPageRatio * viewportHeight;
  final stops = <double>[0];

  for (final page in layout.pages) {
    final pageTop = page.top;
    if (pageTop > stops.last + minGap) {
      stops.add(pageTop);
    }

    if (page.displayHeight > fullPageMin) {
      final second = pageTop + page.displayHeight - bottomSafe;
      if (second > pageTop + halfPageMin && second > stops.last + minGap) {
        stops.add(second);
      }
    }
  }

  final monotonic = <double>[];
  for (final stop in stops) {
    if (monotonic.isEmpty || (stop - monotonic.last).abs() > 0.01) {
      monotonic.add(stop);
    }
  }
  return List<double>.unmodifiable(monotonic);
}

/// Stop index that best matches a content-coordinate position.
int nearestStopIndex(List<double> stops, double y) {
  if (stops.isEmpty) return 0;
  var best = 0;
  var bestDistance = (stops.first - y).abs();
  for (var index = 1; index < stops.length; index++) {
    final distance = (stops[index] - y).abs();
    if (distance < bestDistance) {
      best = index;
      bestDistance = distance;
    }
  }
  return best;
}

/// Clamps a page-stop index to a valid range.
int clampStopIndex(List<double> stops, int index) =>
    index.clamp(0, math.max(0, stops.length - 1)).toInt();
