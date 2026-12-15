import 'package:scoreflow_core/scoreflow_core.dart';
import 'package:test/test.dart';

void main() {
  const samplePage = PageSpec(
    width: 1080,
    height: 1527,
    trimTop: 0.07,
    trimBottom: 0.09,
  );

  group('layoutScore', () {
    test('matches the 05 sample calculation', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: List<PageSpec>.filled(4, samplePage),
      );

      final scale = 390 / 1080;
      final displayHeight = 1527 * 0.84 * scale;
      final expectedTotal = 4 * displayHeight + 3 * 24;

      expect(layout.pages, hasLength(4));
      expect(layout.totalHeight, closeTo(expectedTotal, 0.01));
      expect(layout.pages.first.top, 0);
      expect(layout.pages.first.displayHeight, closeTo(displayHeight, 0.01));
      expect(layout.pages[1].top, closeTo(displayHeight + 24, 0.01));
      expect(layout.invalidPageIndices, isEmpty);
    });

    test('keeps original indexes when skipping invalid pages', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: const <PageSpec>[
          samplePage,
          PageSpec(width: 0, height: 100),
          samplePage,
        ],
      );

      expect(layout.pages.map((p) => p.index), <int>[0, 2]);
      expect(layout.invalidPageIndices, <int>[1]);
      expect(layout.pages[1].top, greaterThan(0));
    });

    test('rejects invalid viewport width', () {
      expect(
        () =>
            layoutScore(viewportWidth: 0, pages: const <PageSpec>[samplePage]),
        throwsA(isA<LayoutException>()),
      );
    });

    test('page gap can be overridden per page and can be negative', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: List<PageSpec>.filled(3, samplePage),
        config: const LayoutConfig(
          gap: 24,
          pageGaps: <int, double>{1: 10, 2: -12},
        ),
      );

      final first = layout.pages[0];
      final second = layout.pages[1];
      final third = layout.pages[2];

      expect(second.top, closeTo(first.bottom + 10, 0.01));
      expect(third.top, closeTo(second.bottom - 12, 0.01));
    });

    test('pageForContent finds the visible page', () {
      final layout = layoutScore(
        viewportWidth: 390,
        pages: List<PageSpec>.filled(2, samplePage),
      );

      expect(layout.pageForContent(0)?.index, 0);
      expect(layout.pageForContent(layout.pages.first.bottom)?.index, 0);
      expect(layout.pageForContent(layout.pages.last.top)?.index, 1);
      expect(layout.pageForContent(layout.totalHeight)?.index, 1);
    });
  });
}
