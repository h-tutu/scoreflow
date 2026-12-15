import 'dart:math' as math;

import 'models.dart';

/// Continuous scroll engine using the `屏/分钟` model.
///
/// `v = speed * viewportHeight / 60` px/s, matching
/// `docs/05-scroll-engine.md` §5.4.2.
class ScrollEngine {
  ScrollEngine({
    required this.layout,
    required this.viewportHeight,
    double readingLine = 0.35,
    double speedScreensPerMinute = 1.0,
    double initialY = 0,
    bool playing = false,
  })  : speed = speedScreensPerMinute,
        _playing = playing {
    if (!viewportHeight.isFinite || viewportHeight <= 0) {
      throw ArgumentError.value(viewportHeight, 'viewportHeight');
    }
    this.readingLine = readingLine.clamp(0.2, 0.55).toDouble();
    y = initialY.clamp(0.0, maxY).toDouble();
  }

  final ScoreLayout layout;
  final double viewportHeight;

  /// Reading-line ratio (0.2–0.55); `L = readingLine * viewportHeight`.
  late double readingLine;

  /// Speed in screens per minute.
  late double speed;

  /// Content offset: how far the strip has scrolled up.
  late double y;

  bool _playing;
  bool completed = false;

  bool get playing => _playing;

  double get readingLineY => readingLine * viewportHeight;

  /// Content point currently on the reading line.
  double get content => y + readingLineY;

  /// Maximum scroll offset. If the strip is shorter than the reading line,
  /// there is nowhere to scroll.
  double get maxY => math.max(0.0, layout.totalHeight - readingLineY);

  /// Progress in `[0, 1]`.
  double get progress =>
      maxY <= 0 ? 1.0 : (y / maxY).clamp(0.0, 1.0).toDouble();

  /// Velocity in pixels per second.
  double get pixelsPerSecond => speed * viewportHeight / 60.0;

  void play() {
    if (y >= maxY) return;
    _playing = true;
    completed = false;
  }

  void pause() => _playing = false;

  /// Advances by [dtSeconds]; clamps large gaps after backgrounding.
  void update(double dtSeconds) {
    if (!_playing) return;
    if (!dtSeconds.isFinite || dtSeconds <= 0) return;
    final dt = dtSeconds.clamp(0.0, 0.05).toDouble();
    y += pixelsPerSecond * dt;
    if (y >= maxY) {
      y = maxY;
      _playing = false;
      completed = true;
    }
  }

  void seekContent(double contentCoordinate) {
    y = (contentCoordinate - readingLineY).clamp(0.0, maxY).toDouble();
    completed = y >= maxY && maxY > 0;
  }

  /// Changes reading line while keeping the current content point fixed.
  void setReadingLine(double ratio) {
    final currentContent = content;
    readingLine = ratio.clamp(0.2, 0.55).toDouble();
    y = (currentContent - readingLineY).clamp(0.0, maxY).toDouble();
  }

  void advanceScreen([double fraction = 0.9]) {
    y = (y + fraction * viewportHeight).clamp(0.0, maxY).toDouble();
    completed = y >= maxY;
  }

  void backScreen([double fraction = 0.9]) {
    y = (y - fraction * viewportHeight).clamp(0.0, maxY).toDouble();
    completed = false;
  }

  void reset() {
    y = 0;
    completed = false;
    _playing = false;
  }
}
