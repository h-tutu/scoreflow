import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/import/import_service.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';

class ImportDemoPage extends StatefulWidget {
  const ImportDemoPage({super.key});

  @override
  State<ImportDemoPage> createState() => _ImportDemoPageState();
}

class _ImportDemoPageState extends State<ImportDemoPage> {
  final ImportService _service = ImportService();
  final List<ImportedPage> _pages = <ImportedPage>[];
  String? _error;
  bool _importing = false;
  Duration? _lastDuration;

  Future<void> _pick() async {
    if (_importing) return;
    setState(() {
      _importing = true;
      _error = null;
    });
    final stopwatch = Stopwatch()..start();
    try {
      final pages = await _service.pickAndImport();
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _pages
          ..clear()
          ..addAll(pages);
        _lastDuration = stopwatch.elapsed;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('导入管线 · M0')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Text(
            '选择 20 张 1080×1527 图片，验证解码、哈希去重、原图/缩略图落盘和耗时。'
            '结果写入应用支持目录，不修改原图。',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              FilledButton.icon(
                onPressed: _importing ? null : _pick,
                icon: _importing
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined),
                label: Text(_importing ? '导入中…' : '选择图片'),
              ),
              const SizedBox(width: 12),
              if (_lastDuration != null)
                Text(
                  '耗时 ${_lastDuration!.inMilliseconds} ms',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.warning)),
          ],
          const SizedBox(height: 20),
          if (_pages.isEmpty) _EmptyImportState() else ..._pages.map(_pageTile),
        ],
      ),
    );
  }

  Widget _pageTile(ImportedPage page) {
    final thumb = File(page.thumbnailPath);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 54,
                height: 72,
                child: thumb.existsSync()
                    ? Image.file(thumb, fit: BoxFit.cover)
                    : const ColoredBox(
                        color: AppColors.surfaceHigh,
                        child: Icon(Icons.image_outlined, size: 20),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    page.sourceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${page.width}×${page.height} · ${(page.bytes / 1024).toStringAsFixed(0)} KB · ${page.key.substring(0, 10)}…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyImportState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.photo_library_outlined,
            size: 32,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text('还没有导入图片', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'M0 只验证管线；完整导入向导在 M2。',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
