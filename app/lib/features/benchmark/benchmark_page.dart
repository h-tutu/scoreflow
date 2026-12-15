import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:scoreflow/features/benchmark/strip_painter.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';
import 'package:scoreflow_core/scoreflow_core.dart';

class BenchmarkStats {
  const BenchmarkStats({
    required this.fps,
    required this.y,
    required this.content,
    required this.progress,
    required this.rssMb,
  });

  static const BenchmarkStats empty = BenchmarkStats(
    fps: 0,
    y: 0,
    content: 0,
    progress: 0,
    rssMb: 0,
  );

  final double fps;
  final double y;
  final double content;
  final double progress;
  final double rssMb;
}

class BenchmarkPage extends StatefulWidget {
  const BenchmarkPage({super.key});

  @override
  State<BenchmarkPage> createState() => _BenchmarkPageState();
}

class _BenchmarkPageState extends State<BenchmarkPage>
    with TickerProviderStateMixin {
  static const int pageCount = 20;
  static const PageSpec _page = PageSpec(
    width: 1080,
    height: 1527,
    trimTop: 0.07,
    trimBottom: 0.09,
  );

  final ValueNotifier<double> _scrollY = ValueNotifier<double>(0);
  final ValueNotifier<BenchmarkStats> _stats = ValueNotifier<BenchmarkStats>(
    BenchmarkStats.empty,
  );

  late final Ticker _ticker;
  Duration? _lastTick;
  Duration _statsWindow = Duration.zero;
  int _frames = 0;

  ScoreLayout? _layout;
  ScrollEngine? _engine;
  Size _size = Size.zero;
  double _speed = 2.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _ticker.dispose();
    _scrollY.dispose();
    _stats.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final engine = _engine;
    if (engine == null) return;

    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) return;

    final dt = (elapsed - last).inMicroseconds / 1e6;
    engine.update(dt);
    _scrollY.value = engine.y;

    _frames++;
    _statsWindow += Duration(microseconds: (dt * 1e6).round());
    if (_statsWindow >= const Duration(milliseconds: 500)) {
      final seconds = _statsWindow.inMicroseconds / 1e6;
      _stats.value = BenchmarkStats(
        fps: seconds <= 0 ? 0 : _frames / seconds,
        y: engine.y,
        content: engine.content,
        progress: engine.progress,
        rssMb: ProcessInfo.currentRss / (1024 * 1024),
      );
      _frames = 0;
      _statsWindow = Duration.zero;
    }
  }

  void _ensureLayout(Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    if (size == _size && _engine != null) return;
    _size = size;
    _layout = layoutScore(
      viewportWidth: size.width,
      pages: List<PageSpec>.filled(pageCount, _page),
    );
    _engine = ScrollEngine(
      layout: _layout!,
      viewportHeight: size.height,
      readingLine: 0.35,
      speedScreensPerMinute: _speed,
    )..play();
    _scrollY.value = 0;
    _stats.value = BenchmarkStats.empty;
  }

  bool _handleKey(KeyEvent event) {
    if (event is KeyUpEvent) return false;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      _togglePlay();
      return true;
    }
    if (key == LogicalKeyboardKey.home) {
      _reset();
      return true;
    }
    if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowRight) {
      _engine?.advanceScreen();
      _scrollY.value = _engine?.y ?? 0;
      return true;
    }
    if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowLeft) {
      _engine?.backScreen();
      _scrollY.value = _engine?.y ?? 0;
      return true;
    }
    return false;
  }

  void _togglePlay() {
    final engine = _engine;
    if (engine == null) return;
    if (engine.playing) {
      engine.pause();
    } else {
      engine.play();
    }
    setState(() {});
  }

  void _reset() {
    final engine = _engine;
    if (engine == null) return;
    engine
      ..reset()
      ..play();
    _scrollY.value = 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('虚拟卷基准 · M0'),
        actions: <Widget>[
          IconButton(
            tooltip: '重置',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _ensureLayout(
                  Size(constraints.maxWidth, constraints.maxHeight),
                );
                final layout = _layout;
                final engine = _engine;
                if (layout == null || engine == null) {
                  return const ColoredBox(color: AppColors.background);
                }
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: StripPainter(
                            layout: layout,
                            scrollY: _scrollY,
                            readingLine: engine.readingLine,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      right: 12,
                      child: _StatsCard(
                        stats: _stats,
                        pageCount: pageCount,
                        totalHeight: layout.totalHeight,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          _Controls(
            playing: _engine?.playing ?? false,
            speed: _speed,
            onTogglePlay: _togglePlay,
            onSpeed: (value) {
              setState(() {
                _speed = value;
                _engine?.speed = value;
              });
            },
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.stats,
    required this.pageCount,
    required this.totalHeight,
  });

  final ValueListenable<BenchmarkStats> stats;
  final int pageCount;
  final double totalHeight;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: ValueListenableBuilder<BenchmarkStats>(
          valueListenable: stats,
          builder: (context, value, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.speed, size: 16, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      '$pageCount 页 · 合成版式 · T ${totalHeight.toStringAsFixed(0)} px',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      value.fps.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                        fontFeatures: <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text('fps', style: Theme.of(context).textTheme.bodyMedium),
                    const Spacer(),
                    _Metric(
                      label: '内存',
                      value: '${value.rssMb.toStringAsFixed(0)} MB',
                    ),
                    const SizedBox(width: 14),
                    _Metric(
                      label: '进度',
                      value: '${(value.progress * 100).toStringAsFixed(0)}%',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: value.progress.clamp(0.0, 1.0).toDouble(),
                    minHeight: 4,
                    backgroundColor: AppColors.outline,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.playing,
    required this.speed,
    required this.onTogglePlay,
    required this.onSpeed,
  });

  final bool playing;
  final double speed;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSpeed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 48,
                  height: 48,
                  child: IconButton.filled(
                    onPressed: onTogglePlay,
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                    tooltip: playing ? '暂停' : '播放',
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${speed.toStringAsFixed(1)} 屏/分',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Expanded(
                  child: Slider(
                    value: speed,
                    min: 0.5,
                    max: 4,
                    divisions: 35,
                    onChanged: onSpeed,
                  ),
                ),
                Text('20 页', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            Text(
              'M0 合成版式：只验证布局/绘制/滚动；真实图片解码在 M2 接入。\n'
              '键盘：空格播放/暂停，PageUp/PageDown 前后一屏，Home 回到开头。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
