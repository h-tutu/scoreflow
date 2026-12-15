import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/benchmark/benchmark_page.dart';
import 'package:scoreflow/features/import/import_demo_page.dart';
import 'package:scoreflow/features/midi/midi_spike_page.dart';
import 'package:scoreflow/ui/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '谱',
                    style: TextStyle(
                      color: AppColors.accentInk,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '谱流 ScoreFlow',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'M0 · 技术验证',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Text(
                    '原生 · Flutter',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _HeroCard(
              onBenchmark: () => _open(context, const BenchmarkPage()),
              onImport: () => _open(context, const ImportDemoPage()),
              onMidi: () => _open(context, const MidiSpikePage()),
            ),
            const SizedBox(height: 16),
            const _StatusCard(),
            const SizedBox(height: 16),
            const _NextCard(),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.onBenchmark,
    required this.onImport,
    required this.onMidi,
  });

  final VoidCallback onBenchmark;
  final VoidCallback onImport;
  final VoidCallback onMidi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('先验证载体，再铺 UI', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'M0 只做三件事：20 页虚拟卷、导入管线、踏板/MIDI 可行性。'
            '不通过就重评，不先做完整资料库和拼谱台。',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: onBenchmark,
                  icon: const Icon(Icons.speed),
                  label: const Text('20 页基准'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onImport,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('导入管线'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onMidi,
              icon: const Icon(Icons.cable),
              label: const Text('MIDI 设备 spike'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('工程状态', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const _StatusRow(
              label: 'scoreflow_core',
              value: '布局 / 停靠点 / 滚动 / 锚点 · 测试通过',
              ok: true,
            ),
            const _StatusRow(
              label: 'Flutter 工程',
              value: 'iOS / Android / Windows / macOS runner',
              ok: true,
            ),
            const _StatusRow(
              label: '真机矩阵',
              value: 'Android 手机 + Windows 已就绪；iOS/iPad/Mac 待借',
              ok: false,
            ),
            const _StatusRow(label: '账号/备案', value: '未申请；M0 期间启动', ok: false),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.ok,
  });

  final String label;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Icon(
            ok ? Icons.check_circle_outline : Icons.pending_outlined,
            size: 18,
            color: ok ? AppColors.accent : AppColors.warning,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 112,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('下一步', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            '1. Android/Windows 实测 20 页基准并记录帧率/内存\n'
            '2. 导入 20 张真实样本，记录耗时\n'
            '3. 借到 iPhone/iPad/Mac 后补 iOS/macOS 验证\n'
            '4. 3 套主题方向 mock 并行',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
