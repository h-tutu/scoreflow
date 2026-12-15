import 'package:scoreflow_core/scoreflow_core.dart';
import 'package:test/test.dart';

void main() {
  group('contentAtTime', () {
    final anchors = <TimeAnchor>[
      const TimeAnchor(t: 0, c: 0),
      const TimeAnchor(t: 10, c: 100),
      const TimeAnchor(t: 20, c: 300),
    ];

    test('hits anchors exactly', () {
      expect(contentAtTime(anchors, 0), closeTo(0, 0.001));
      expect(contentAtTime(anchors, 10), closeTo(100, 0.001));
      expect(contentAtTime(anchors, 20), closeTo(300, 0.001));
    });

    test('clamps outside the anchor range', () {
      expect(contentAtTime(anchors, -5), closeTo(0, 0.001));
      expect(contentAtTime(anchors, 99), closeTo(300, 0.001));
    });

    test('is monotone on a monotone input', () {
      var previous = contentAtTime(anchors, 0);
      for (var t = 0.5; t <= 20; t += 0.5) {
        final value = contentAtTime(anchors, t);
        expect(value, greaterThanOrEqualTo(previous - 1e-9));
        previous = value;
      }
    });

    test('single anchor is constant', () {
      expect(
        contentAtTime(const <TimeAnchor>[TimeAnchor(t: 5, c: 42)], 100),
        42,
      );
    });

    test('duplicate timestamps keep the last value', () {
      final duplicated = <TimeAnchor>[
        const TimeAnchor(t: 0, c: 0),
        const TimeAnchor(t: 10, c: 100),
        const TimeAnchor(t: 10, c: 140),
        const TimeAnchor(t: 20, c: 200),
      ];
      expect(contentAtTime(duplicated, 10), closeTo(140, 0.001));
    });

    test('empty anchors throw', () {
      expect(
        () => contentAtTime(const <TimeAnchor>[], 0),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  test('ScoreTimeline duration', () {
    final timeline = ScoreTimeline(const <TimeAnchor>[
      TimeAnchor(t: 0, c: 0),
      TimeAnchor(t: 12.5, c: 500),
    ]);
    expect(timeline.durationSeconds(), 12.5);
    expect(timeline.contentAt(0), 0);
  });
}
