import 'package:scoreflow_core/scoreflow_core.dart';
import 'package:test/test.dart';

void main() {
  const samplePage = PageSpec(
    width: 1080,
    height: 1527,
    trimTop: 0.07,
    trimBottom: 0.09,
  );

  group('buildStops', () {
    test('uses page tops for short pages', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: List<PageSpec>.filled(4, samplePage),
      );
      final stops = buildStops(
        layout: layout,
        viewportHeight: 844,
        bottomSafe: 844 * 0.8,
      );

      expect(stops.first, 0);
      expect(stops, hasLength(4));
      for (var i = 1; i < stops.length; i++) {
        expect(stops[i], greaterThan(stops[i - 1]));
      }
      expect(stops.last, closeTo(layout.pages.last.top, 0.01));
    });

    test('adds a second stop for tall pages', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: const <PageSpec>[
          PageSpec(width: 1000, height: 3000),
        ],
      );
      final stops = buildStops(
        layout: layout,
        viewportHeight: 844,
        bottomSafe: 675,
      );

      expect(stops, hasLength(2));
      expect(stops[1], closeTo(layout.pages.first.bottom - 675, 0.01));
    });

    test('bottomSafeFor clamps to 60%–94% of viewport', () {
      expect(
        bottomSafeFor(viewportHeight: 844, controlBarHeight: 150),
        closeTo(844 * 0.8, 1),
      );
      expect(
        bottomSafeFor(viewportHeight: 844, controlBarHeight: 1000),
        closeTo(844 * 0.6, 0.01),
      );
      expect(
        bottomSafeFor(viewportHeight: 844, controlBarHeight: -1000),
        closeTo(844 * 0.94, 0.01),
      );
    });

    test('nearestStopIndex picks closest stop', () {
      final stops = <double>[0, 100, 250, 400];
      expect(nearestStopIndex(stops, 10), 0);
      expect(nearestStopIndex(stops, 180), 2);
      expect(nearestStopIndex(stops, 999), 3);
    });
  });
}
