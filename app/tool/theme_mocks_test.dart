import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/design/theme_directions.dart';
import 'package:scoreflow/features/design/theme_preview.dart';

Future<void> _loadPreviewFont() async {
  final bytes = await File(
    '/usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf',
  ).readAsBytes();
  final loader = FontLoader('DroidSansFallback')
    ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  await loader.load();

  final latin = await File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf')
      .readAsBytes();
  final latinLoader = FontLoader('DejaVuSans')
    ..addFont(Future<ByteData>.value(ByteData.view(latin.buffer)));
  await latinLoader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render M0 theme direction boards', (tester) async {
    await tester.runAsync(_loadPreviewFont);

    tester.view.physicalSize = const Size(1200, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final direction in themeDirections) {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: ThemePreview(direction: direction),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) {
          throw StateError('Failed to encode ${direction.id}');
        }
        await File('../docs/design/${direction.id}.png')
            .writeAsBytes(png.buffer.asUint8List(), flush: true);
        image.dispose();
      });
    }
  });
}
