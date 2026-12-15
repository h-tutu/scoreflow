import 'package:material_ui/material_ui.dart';
import 'package:scoreflow/features/design/theme_directions.dart';

/// A 1200×820 design board used to compare the three M0 visual directions.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Theme(
      data: d.theme(),
      child: DefaultTextStyle.merge(
        style: const TextStyle(
          fontFamily: 'DroidSansFallback',
          fontFamilyFallback: <String>['DejaVuSans'],
          decoration: TextDecoration.none,
        ),
        child: Container(
          width: 1200,
          height: 820,
          color: d.background,
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _Header(direction: d),
              const SizedBox(height: 18),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(width: 270, child: _LibraryPanel(direction: d)),
                    const SizedBox(width: 16),
                    Expanded(child: _StitchPanel(direction: d)),
                    const SizedBox(width: 16),
                    SizedBox(width: 330, child: _PerformPanel(direction: d)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Footer(direction: d),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: d.accent,
            borderRadius: BorderRadius.circular(d.radius),
          ),
          child: Text(
            '谱',
            style: TextStyle(
              color: d.isDark ? const Color(0xFF1A1510) : d.paper,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '谱流 ScoreFlow',
              style: TextStyle(
                color: d.text,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '把一叠谱图片，拼成一条会自己走的谱带。',
              style: TextStyle(color: d.muted, fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: d.accent.withValues(alpha: d.isDark ? 0.14 : 0.10),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: d.accent.withValues(alpha: 0.4)),
          ),
          child: Text(
            'M0 · 视觉方向 ${d.name.substring(0, 1)}',
            style: TextStyle(
              color: d.accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                d.name,
                style: TextStyle(
                  color: d.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                d.tagline,
                style: TextStyle(
                  color: d.muted,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.direction,
    required this.title,
    required this.trailing,
    required this.child,
  });

  final ThemeDirection direction;
  final String title;
  final String trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      decoration: BoxDecoration(
        color: d.surface,
        borderRadius: BorderRadius.circular(d.radius),
        border: Border.all(color: d.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  color: d.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(trailing, style: TextStyle(color: d.muted, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _LibraryPanel extends StatelessWidget {
  const _LibraryPanel({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return _Panel(
      direction: d,
      title: '资料库',
      trailing: '12 首',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: d.surfaceAlt,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: d.border),
            ),
            child: Row(
              children: <Widget>[
                Text(
                  'S',
                  style: TextStyle(
                    color: d.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Text('搜索曲目…', style: TextStyle(color: d.muted, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _LibraryTile(
            direction: d,
            title: '小宇',
            meta: '4 页 · 1.5 屏/分',
            selected: true,
            page: '1',
          ),
          _LibraryTile(
            direction: d,
            title: '卡农',
            meta: '6 页 · 2.0 屏/分',
            page: '2',
          ),
          _LibraryTile(
            direction: d,
            title: '晴天',
            meta: '5 页 · 1.8 屏/分',
            page: '3',
          ),
          const Spacer(),
          Text('最近演奏', style: TextStyle(color: d.muted, fontSize: 10)),
          const SizedBox(height: 4),
          Text('今天 20:41 · 小宇', style: TextStyle(color: d.text, fontSize: 10)),
        ],
      ),
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.direction,
    required this.title,
    required this.meta,
    required this.page,
    this.selected = false,
  });

  final ThemeDirection direction;
  final String title;
  final String meta;
  final String page;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: selected
            ? d.accent.withValues(alpha: d.isDark ? 0.10 : 0.07)
            : d.surfaceAlt.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected ? d.accent.withValues(alpha: 0.45) : d.border,
        ),
      ),
      child: Row(
        children: <Widget>[
          _PageThumb(direction: d, label: page, width: 36, height: 48),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    color: d.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(meta, style: TextStyle(color: d.muted, fontSize: 9)),
              ],
            ),
          ),
          Text(
            selected ? '>' : '',
            style: TextStyle(color: d.accent, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _StitchPanel extends StatelessWidget {
  const _StitchPanel({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return _Panel(
      direction: d,
      title: '拼谱台 · 4 页',
      trailing: '接缝检查',
      child: Column(
        children: <Widget>[
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 64,
                  child: Column(
                    children: <Widget>[
                      for (var i = 0; i < 4; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _PageThumb(
                            direction: d,
                            label: '${i + 1}',
                            width: 56,
                            height: 70,
                            selected: i == 1,
                          ),
                        ),
                      const Spacer(),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: d.surfaceAlt,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: d.border),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Center(
                      child: SizedBox(
                        width: 310,
                        height: 420,
                        child: _ScoreStrip(direction: d),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _Chip(direction: d, text: '页间距 24 px'),
              const SizedBox(width: 6),
              _Chip(direction: d, text: '上裁 7%'),
              const SizedBox(width: 6),
              _Chip(direction: d, text: '下裁 9%'),
              const Spacer(),
              Text(
                '试奏 >',
                style: TextStyle(
                  color: d.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreStrip extends StatelessWidget {
  const _ScoreStrip({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      decoration: BoxDecoration(
        color: d.paper,
        border: Border.all(color: d.ink.withValues(alpha: 0.25)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: d.ink.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          for (var page = 0; page < 4; page++)
            Expanded(
              child: _PaperPage(
                direction: d,
                pageNumber: page + 1,
                systems: 4,
                showCrop: page == 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _PaperPage extends StatelessWidget {
  const _PaperPage({
    required this.direction,
    required this.pageNumber,
    required this.systems,
    this.showCrop = false,
  });

  final ThemeDirection direction;
  final int pageNumber;
  final int systems;
  final bool showCrop;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Column(
            children: <Widget>[
              for (var i = 0; i < systems; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 3,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (var line = 0; line < 5; line++)
                          Container(
                            height: 0.6,
                            margin: const EdgeInsets.symmetric(vertical: 0.8),
                            color: d.ink.withValues(alpha: 0.62),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          right: 8,
          top: 4,
          child: Text(
            '$pageNumber',
            style: TextStyle(
              color: d.ink.withValues(alpha: 0.45),
              fontSize: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (showCrop) ...<Widget>[
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              height: 14,
              color: d.accent.withValues(alpha: 0.18),
              alignment: Alignment.center,
              child: Text(
                '页眉 · 建议裁切',
                style: TextStyle(
                  color: d.accent,
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 14,
              color: d.accent.withValues(alpha: 0.13),
            ),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(height: 0.8, color: d.ink.withValues(alpha: 0.25)),
        ),
      ],
    );
  }
}

class _PerformPanel extends StatelessWidget {
  const _PerformPanel({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return _Panel(
      direction: d,
      title: '演奏台',
      trailing: '3 / 12',
      child: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: d.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: d.border),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 42,
                    child: _HotZone(direction: d, label: '后\n退'),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 42,
                    child: _HotZone(direction: d, label: '前\n进'),
                  ),
                  Positioned.fill(
                    left: 48,
                    right: 48,
                    top: 6,
                    bottom: 6,
                    child: _PerformPaper(direction: d),
                  ),
                  Positioned(
                    left: 48,
                    right: 48,
                    top: 178,
                    child: Container(height: 1.4, color: d.accent),
                  ),
                  Positioned(
                    left: 56,
                    top: 163,
                    child: Text(
                      'READ 35%',
                      style: TextStyle(
                        color: d.accent,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: d.surfaceAlt,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: d.border),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: d.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '>',
                    style: TextStyle(
                      color: d.isDark ? const Color(0xFF17130D) : d.paper,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '1.5 屏/分',
                      style: TextStyle(
                        color: d.text,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '夜间 · 常亮',
                      style: TextStyle(color: d.muted, fontSize: 8),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: d.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: d.border),
                  ),
                  child: Text(
                    '锁 LOCK',
                    style: TextStyle(
                      color: d.accent,
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformPaper extends StatelessWidget {
  const _PerformPaper({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      decoration: BoxDecoration(
        color: d.paper,
        border: Border.all(color: d.ink.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < 6; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (var line = 0; line < 5; line++)
                      Container(
                        height: 0.6,
                        margin: const EdgeInsets.symmetric(vertical: 0.8),
                        color: d.ink.withValues(alpha: 0.55),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HotZone extends StatelessWidget {
  const _HotZone({required this.direction, required this.label});

  final ThemeDirection direction;
  final String label;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: d.accent.withValues(alpha: 0.18), width: 0.8),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: d.muted.withValues(alpha: 0.7),
          fontSize: 8,
          height: 1.5,
        ),
      ),
    );
  }
}

class _PageThumb extends StatelessWidget {
  const _PageThumb({
    required this.direction,
    required this.label,
    required this.width,
    required this.height,
    this.selected = false,
  });

  final ThemeDirection direction;
  final String label;
  final double width;
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: d.paper,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: selected ? d.accent : d.ink.withValues(alpha: 0.25),
          width: selected ? 1.4 : 0.6,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  for (var i = 0; i < 4; i++)
                    Container(
                      height: 0.6,
                      color: d.ink.withValues(alpha: 0.45),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 3,
            bottom: 2,
            child: Text(
              label,
              style: TextStyle(
                color: d.ink.withValues(alpha: 0.55),
                fontSize: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.direction, required this.text});

  final ThemeDirection direction;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: direction.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: direction.border),
      ),
      child: Text(text, style: TextStyle(color: direction.muted, fontSize: 8)),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.direction});

  final ThemeDirection direction;

  @override
  Widget build(BuildContext context) {
    final d = direction;
    final swatches = <Color>[
      d.background,
      d.surface,
      d.surfaceAlt,
      d.accent,
      d.accentAlt,
      d.paper,
      d.ink,
    ];
    return Row(
      children: <Widget>[
        Text('色板', style: TextStyle(color: d.muted, fontSize: 9)),
        const SizedBox(width: 8),
        for (final color in swatches)
          Container(
            width: 18,
            height: 18,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: d.border),
            ),
          ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            d.personality,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: d.muted, fontSize: 9, height: 1.35),
          ),
        ),
        Text(
          '待选 · M0',
          style: TextStyle(
            color: d.accent,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
