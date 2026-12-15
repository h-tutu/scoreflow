import 'dart:math' as math;

import 'models.dart';
import 'stops.dart';

/// Page-turn engine: advances between precomputed stops, staying at each stop
/// for a dwell time derived from speed.
class PageTurnEngine {
  PageTurnEngine({
    required this.layout,
    required this.viewportHeight,
    double? bottomSafe,
    double speedScreensPerMinute = 1.0,
    int initialStop = 0,
    this.minDwellSeconds = 1.5,
    this.maxDwellSeconds = 180,
  })  : speed = speedScreensPerMinute,
        stops = buildStops(
          layout: layout,
          viewportHeight: viewportHeight,
          bottomSafe:
              bottomSafe ?? bottomSafeFor(viewportHeight: viewportHeight),
        ) {
    _stopIndex = clampStopIndex(stops, initialStop);
  }

  final ScoreLayout layout;
  final double viewportHeight;
  final List<double> stops;

  late double speed;
  late int _stopIndex;

  final double minDwellSeconds;
  final double maxDwellSeconds;

  bool _playing = false;
  bool completed = false;
  double _elapsed = 0;

  bool get playing => _playing;

  int get stopIndex => _stopIndex;

  int get stopCount => stops.length;

  double get y => stops[_stopIndex];

  double get progress {
    if (stops.length <= 1) return 1.0;
    return (_stopIndex / (stops.length - 1)).clamp(0.0, 1.0).toDouble();
  }

  bool get isLast => _stopIndex >= stops.length - 1;

  double pixelsPerSecond() => speed * viewportHeight / 60.0;

  double get dwellSeconds {
    if (isLast) return 0;
    final distance = stops[_stopIndex + 1] - stops[_stopIndex];
    final pxPerSecond = pixelsPerSecond();
    if (pxPerSecond <= 0) return maxDwellSeconds;
    return (distance / pxPerSecond)
        .clamp(minDwellSeconds, maxDwellSeconds)
        .toDouble();
  }

  void start() {
    if (isLast) return;
    _playing = true;
    completed = false;
    _elapsed = 0;
  }

  void pause() => _playing = false;

  /// Advances by [dtSeconds]. When dwell expires, jumps to the next stop.
  void update(double dtSeconds) {
    if (!_playing) return;
    if (!dtSeconds.isFinite || dtSeconds <= 0) return;
    if (isLast) {
      _playing = false;
      completed = true;
      return;
    }
    _elapsed += dtSeconds.clamp(0.0, 0.05).toDouble();
    if (_elapsed >= dwellSeconds) {
      _elapsed = 0;
      next();
    }
  }

  void next() {
    if (isLast) {
      _playing = false;
      completed = true;
      return;
    }
    _stopIndex++;
    _elapsed = 0;
    if (isLast) {
      _playing = false;
      completed = true;
    }
  }

  void previous() {
    if (_stopIndex == 0) return;
    _stopIndex--;
    _elapsed = 0;
    completed = false;
  }

  void seekStop(int index) {
    _stopIndex = clampStopIndex(stops, index);
    _elapsed = 0;
    completed = isLast;
  }

  void seekContent(double content) {
    _stopIndex = nearestStopIndex(stops, content);
    _elapsed = 0;
    completed = isLast;
  }

  void reset() {
    _stopIndex = 0;
    _elapsed = 0;
    _playing = false;
    completed = false;
  }

  /// Approximate progress within the current dwell (for countdown UI).
  double get dwellProgress {
    if (isLast || dwellSeconds <= 0) return 1.0;
    return (_elapsed / dwellSeconds).clamp(0.0, 1.0).toDouble();
  }

  /// Remaining time before the next turn, seconds.
  double get remainingSeconds =>
      math.max(0.0, dwellSeconds - _elapsed).toDouble();
}
