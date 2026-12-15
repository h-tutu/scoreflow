import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/benchmark/benchmark_page.dart';
import 'package:scoreflow/features/home/home_page.dart';
import 'package:scoreflow/features/import/import_demo_page.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';

Future<void> _loadFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont(
    'DroidSansFallback',
    '/usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf',
  );
  await _loadFont(
    'DejaVuSans',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
  );
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      (Directory('../.tooling/flutter-sdk').existsSync()
          ? Directory('../.tooling/flutter-sdk').absolute.path
          : '');
  await _loadFont(
    'MaterialIcons',
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

ThemeData _theme() {
  final base = AppTheme.dark;
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'DroidSansFallback',
      fontFamilyFallback: const <String>['DejaVuSans'],
    ),
    primaryTextTheme: base.primaryTextTheme.apply(
      fontFamily: 'DroidSansFallback',
      fontFamilyFallback: const <String>['DejaVuSans'],
    ),
  );
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey key,
  String filename,
) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) throw StateError('encode failed: $filename');
    await File('../docs/screenshots/m0/$filename')
        .writeAsBytes(png.buffer.asUint8List(), flush: true);
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render M0 app screens', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final homeKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: RepaintBoundary(key: homeKey, child: const HomePage()),
      ),
    );
    await _capture(tester, homeKey, 'home.png');

    await tester.pumpWidget(const SizedBox());
    final benchKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: RepaintBoundary(key: benchKey, child: const BenchmarkPage()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await _capture(tester, benchKey, 'benchmark.png');

    await tester.pumpWidget(const SizedBox());
    final importKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: RepaintBoundary(key: importKey, child: const ImportDemoPage()),
      ),
    );
    await _capture(tester, importKey, 'import.png');

    await tester.pumpWidget(const SizedBox());
  });
}
