import 'dart:math' as math;

/// A time/content anchor. `t` is seconds, `c` is content coordinate.
class TimeAnchor {
  const TimeAnchor({required this.t, required this.c});

  final double t;
  final double c;
}

/// Monotone cubic Hermite (PCHIP) interpolation over sorted anchors.
///
/// Implements `docs/05-scroll-engine.md` §5.4.4. Values outside the anchor
/// range are clamped to the first/last content point.
double contentAtTime(List<TimeAnchor> anchors, double t) {
  if (anchors.isEmpty) {
    throw ArgumentError.value(anchors, 'anchors', 'must not be empty');
  }
  if (!t.isFinite) {
    throw ArgumentError.value(t, 't', 'must be finite');
  }

  final sorted = List<TimeAnchor>.of(anchors)
    ..sort((a, b) => a.t.compareTo(b.t));

  final xs = <double>[];
  final ys = <double>[];
  for (final anchor in sorted) {
    if (!anchor.t.isFinite || !anchor.c.isFinite) {
      throw ArgumentError('anchor t/c must be finite: $anchor');
    }
    if (xs.isNotEmpty && (anchor.t - xs.last).abs() < 1e-9) {
      // Keep the last value for duplicate timestamps.
      ys[ys.length - 1] = anchor.c;
    } else {
      xs.add(anchor.t);
      ys.add(anchor.c);
    }
  }

  if (xs.length == 1) return ys.first;
  if (t <= xs.first) return ys.first;
  if (t >= xs.last) return ys.last;

  var interval = 0;
  while (interval < xs.length - 2 && t > xs[interval + 1]) {
    interval++;
  }

  final h = xs[interval + 1] - xs[interval];
  final u = (t - xs[interval]) / h;
  final slopes = _pchipSlopes(xs, ys);
  final m0 = slopes[interval];
  final m1 = slopes[interval + 1];

  final h00 = 2 * u * u * u - 3 * u * u + 1;
  final h10 = u * u * u - 2 * u * u + u;
  final h01 = -2 * u * u * u + 3 * u * u;
  final h11 = u * u * u - u * u;

  return h00 * ys[interval] +
      h10 * h * m0 +
      h01 * ys[interval + 1] +
      h11 * h * m1;
}

/// Fritsch–Carlson monotone slopes.
List<double> _pchipSlopes(List<double> xs, List<double> ys) {
  final n = xs.length;
  final deltas = List<double>.generate(
    n - 1,
    (i) => (ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i]),
  );
  final slopes = List<double>.filled(n, 0);

  if (n == 2) {
    final slope = deltas.first;
    return <double>[slope, slope];
  }

  slopes[0] = deltas.first;
  slopes[n - 1] = deltas.last;

  for (var i = 1; i < n - 1; i++) {
    final before = deltas[i - 1];
    final after = deltas[i];
    if (before * after <= 0) {
      slopes[i] = 0;
      continue;
    }
    final hBefore = xs[i] - xs[i - 1];
    final hAfter = xs[i + 1] - xs[i];
    final w1 = 2 * hAfter + hBefore;
    final w2 = hAfter + 2 * hBefore;
    slopes[i] = (w1 + w2) / (w1 / before + w2 / after);
  }

  return slopes;
}

/// Convenience wrapper for a session timeline.
class ScoreTimeline {
  ScoreTimeline(List<TimeAnchor> anchors)
      : anchors = List<TimeAnchor>.unmodifiable(
          List<TimeAnchor>.of(anchors)..sort((a, b) => a.t.compareTo(b.t)),
        );

  final List<TimeAnchor> anchors;

  double contentAt(double t) => contentAtTime(anchors, t);

  double durationSeconds() {
    if (anchors.length < 2) return 0;
    return math.max(0.0, anchors.last.t - anchors.first.t);
  }
}
