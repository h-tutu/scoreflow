import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class ImportedPage {
  const ImportedPage({
    required this.key,
    required this.sourceName,
    required this.filePath,
    required this.thumbnailPath,
    required this.width,
    required this.height,
    required this.bytes,
  });

  final String key;
  final String sourceName;
  final String filePath;
  final String thumbnailPath;
  final int width;
  final int height;
  final int bytes;
}

/// M0 import pipeline: pick images, hash/dedupe, store original + thumbnail,
/// decode dimensions. This deliberately avoids UI-side image processing; the
/// full pipeline lands in M2.
class ImportService {
  ImportService({this.decodeWidth = 1600});

  final int decodeWidth;

  Future<List<ImportedPage>> pickAndImport() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return const <ImportedPage>[];

    final support = await getApplicationSupportDirectory();
    final filesDir = Directory('${support.path}/scoreflow/files');
    final thumbsDir = Directory('${support.path}/scoreflow/thumbs');
    await filesDir.create(recursive: true);
    await thumbsDir.create(recursive: true);

    final imported = <ImportedPage>[];
    for (final picked in result) {
      final bytes = await _readBytes(picked);
      if (bytes == null || bytes.isEmpty) continue;

      final digest = sha256.convert(bytes).toString();
      final extension = _safeExtension(picked.name);
      final originalPath = '${filesDir.path}/$digest.$extension';
      final originalFile = File(originalPath);
      if (!await originalFile.exists()) {
        await originalFile.writeAsBytes(bytes, flush: true);
      }

      final decoded = await _decode(bytes, targetWidth: decodeWidth);
      final thumb = await _decode(bytes, targetWidth: 480);
      final thumbBytes = await thumb.toByteData(format: ui.ImageByteFormat.png);
      final thumbnailPath = '${thumbsDir.path}/$digest.png';
      if (thumbBytes != null) {
        await File(thumbnailPath)
            .writeAsBytes(thumbBytes.buffer.asUint8List(), flush: true);
      }

      imported.add(
        ImportedPage(
          key: digest,
          sourceName: picked.name,
          filePath: originalPath,
          thumbnailPath: thumbnailPath,
          width: decoded.width,
          height: decoded.height,
          bytes: bytes.length,
        ),
      );

      decoded.dispose();
      thumb.dispose();
    }
    return imported;
  }

  Future<Uint8List?> _readBytes(PlatformFile picked) async {
    try {
      return await picked.readAsBytes();
    } on Object {
      return null;
    }
  }

  Future<ui.Image> _decode(Uint8List bytes, {int? targetWidth}) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetWidth,
    );
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  String _safeExtension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return 'jpg';
    final ext = name.substring(dot + 1).toLowerCase();
    const allowed = <String>{'jpg', 'jpeg', 'png', 'webp', 'heic'};
    return allowed.contains(ext) ? ext : 'jpg';
  }
}
