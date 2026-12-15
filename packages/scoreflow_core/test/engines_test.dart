import 'package:scoreflow_core/scoreflow_core.dart';
import 'package:test/test.dart';

void main() {
  const samplePage = PageSpec(
    width: 1080,
    height: 1527,
    trimTop: 0.07,
    trimBottom: 0.09,
  );

  ScoreLayout buildSampleLayout({int pages = 4}) => layoutScore(
        viewportWidth: 390,
        pages: List<PageSpec>.filled(pages, samplePage),
      );

  group('ScrollEngine', () {
    test('content coordinate, progress and clamping', () {
      final engine = ScrollEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
        readingLine: 0.35,
        speedScreensPerMinute: 1.5,
      );

      expect(engine.readingLineY, closeTo(295.4, 0.01));
      expect(engine.y, 0);
      expect(engine.content, closeTo(295.4, 0.01));
      expect(engine.progress, 0);
      expect(engine.maxY, closeTo(1924.76 - 295.4, 0.1));

      engine.update(0.05);
      expect(engine.y, 0);

      engine.play();
      engine.update(0.05);
      expect(engine.y, closeTo(1.5 * 844 / 60 * 0.05, 0.001));

      engine.seekContent(2000);
      expect(engine.y, closeTo(engine.maxY, 0.001));
      expect(engine.completed, isTrue);
      expect(engine.progress, 1);
    });

    test('setReadingLine keeps content point stable', () {
      final engine = ScrollEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
        readingLine: 0.35,
      )..seekContent(1000);

      final before = engine.content;
      engine.setReadingLine(0.5);
      expect(engine.content, closeTo(before, 0.001));
      expect(engine.readingLine, 0.5);
    });

    test('advance and back move by 0.9 viewport', () {
      final engine = ScrollEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
      );

      engine.advanceScreen();
      expect(engine.y, closeTo(844 * 0.9, 0.001));
      engine.backScreen();
      expect(engine.y, 0);
    });

    test('pause stops updates', () {
      final engine = ScrollEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
      )..play();
      engine.pause();
      engine.update(1);
      expect(engine.y, 0);
    });
  });

  group('PageTurnEngine', () {
    test('auto-advances after dwell', () {
      final engine = PageTurnEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
        speedScreensPerMinute: 1.5,
        bottomSafe: 844 * 0.8,
      );

      expect(engine.stopCount, 4);
      expect(engine.stopIndex, 0);
      expect(engine.dwellSeconds, greaterThan(1.5));

      engine.start();
      for (var i = 0; i < 500; i++) {
        engine.update(0.05);
      }
      expect(engine.stopIndex, 1);
    });

    test('next at last stop completes', () {
      final engine = PageTurnEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
        bottomSafe: 844 * 0.8,
      )..seekStop(3);

      expect(engine.isLast, isTrue);
      engine.next();
      expect(engine.completed, isTrue);
      expect(engine.playing, isFalse);
    });

    test('seekContent picks the nearest stop', () {
      final engine = PageTurnEngine(
        layout: buildSampleLayout(),
        viewportHeight: 844,
        bottomSafe: 844 * 0.8,
      );

      engine.seekContent(engine.stops[2] + 5);
      expect(engine.stopIndex, 2);
    });
  });
}
