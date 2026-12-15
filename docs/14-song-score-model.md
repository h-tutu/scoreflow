# 14 · 曲目 / 曲谱版本模型

> 结论：现有设计里有“曲目”概念，但 `Score` 把**曲目**和**曲谱版本**混在了一起。现在拆成两层：
>
> **曲目 Song（一首作品）→ 曲谱版本 Score（一份可演奏的谱）→ 页面 ScorePage（图片页）**
>
> 这样可以从曲目角度管理图片，又允许同一首曲目有多个版本（吉他六线谱 / 钢琴谱 / 不同调 / 不同来源）。

## 14.1 为什么要拆

如果只有一个 `Score`：

- 一首歌有吉他谱和钢琴谱，就得建两个“曲目”，标题重复，收藏/搜索/歌单都分裂。
- 换个调、换一份扫描件，也会变成另一首“曲目”。
- 歌单里选的是“曲谱”，不是“作品”，演出时无法按作品组织。
- 未来做版本对比、默认版本、封面选择都没有位置放。

拆开后：

| 层 | 回答的问题 | 例子 |
|---|---|---|
| **Song 曲目** | 这是什么作品？ | 《小宇》，张震岳，标签“弹唱/流行” |
| **Score 曲谱版本** | 这份谱怎么演奏？ | 吉他六线谱 · C 调 · 4 页 · 1.5 屏/分 |
| **ScorePage 页面** | 第几页、怎么裁切？ | 第 1 页 1080×1527，上裁 7% |

## 14.2 数据模型

```dart
typedef ID = String;

class Song {
  final ID id;
  final String title;
  final String? composer;
  final List<String> tags;          // 风格、场景、来源
  final ID? defaultScoreId;         // 默认演奏版本
  final ID? coverScoreId;           // 封面取哪个版本的第 1 页
  final int createdAt;
  final int updatedAt;
}

class Score {
  final ID id;
  final ID songId;
  final String label;               // “吉他六线谱”“钢琴版”“C 调简谱”
  final String? instrument;
  final String? key;
  final PageSource source;
  final List<ScorePage> pages;
  final LayoutConfig layout;
  final PlaybackConfig playback;
  final ID? coverPageId;
  final int createdAt;
  final int updatedAt;
}

class ScorePage {
  final ID id;
  final String fileKey;
  final int width;
  final int height;
  final int rotation;
  final Trim trim;
  final ImageAdjust adjust;
  final List<MaskRect> masks;
  final PageSource source;
  final int? pageNumber;
  final String? note;
}

class SetlistItem {
  final ID songId;
  final ID? scoreId;                // 为空 = 使用曲目的默认版本
  final int sortIndex;
}

class Setlist {
  final ID id;
  final String name;
  final List<SetlistItem> items;
  final int createdAt;
  final int updatedAt;
}

class PlaybackSession {
  final ID scoreId;                 // 演奏的是具体版本
  final double c;
  final Engine engine;
  final double speed;
  final bool playing;
  final bool locked;
  final int updatedAt;
}
```

规则：

- `Song.defaultScoreId` 必须属于该 Song；删除默认版本时自动回退到剩余版本，或提示先设默认。
- `SetlistItem.scoreId` 为空时演奏 `Song.defaultScoreId`；指定版本时用它。
- 演奏快照、速度档案、引擎模式挂在 **Score 版本**上，不挂 Song；同一作品的不同版本可以有不同的速度。
- 封面优先 `Song.coverScoreId` 的 `Score.coverPageId`，否则默认版本第 1 页。
- 搜索以 Song 为主，匹配结果可带命中的版本；筛选可按版本 instrument/key。
- 删除 Song 级联删除所有版本/页面/缩略图；删除 Score 只删该版本。

## 14.3 存储与迁移

SQLite：

| 表 | 主键 | 索引 | 内容 |
|---|---|---|---|
| `songs` | `id` | `updated_at`, `title` | 曲目元数据 + default/cover score |
| `scores` | `id` | `song_id`, `updated_at` | 版本元数据 + layout/playback JSON |
| `pages` | `id` | `score_id`, `sort_index` | 页参数 |
| `setlists` | `id` | `updated_at` | 歌单 |
| `setlist_items` | `(setlist_id, sort_index)` | `setlist_id`, `song_id` | 歌单曲目 + 指定版本 |
| `sessions` | `score_id` | `updated_at` | 演奏快照 |

迁移 v2 → v3：

1. 对每条旧 `scores` 记录创建一条 `songs`：`songId = oldScore.id`，`title = oldScore.title`，`composer/tags` 搬过去。
2. 旧 `scores` 记录补 `song_id = oldScore.id`、`label = '默认'`；保留 instrument/key/layout/playback。
3. `songs.default_score_id = oldScore.id`，`cover_score_id = oldScore.id`。
4. 旧 `setlists.score_ids` 转成 `setlist_items(song_id = scoreId, score_id = scoreId)`。
5. 备份 manifest 增加 `songs` / `setlist_items`；迁移前自动备份；失败回滚。

> 迁移只保证“一条旧曲谱对应一个曲目”，不自动合并同标题的旧数据；交给 P2 的“合并重复曲目”。

## 14.4 界面与流程

### 资料库（曲目视角）

```
资料库
├─ 搜索：曲目名 / 作曲家 / 标签 / 版本乐器 / 调性
├─ 筛选：乐器 / 调性 / 歌单 / 最近
└─ 曲目卡片
   ├─ 封面（默认版本第 1 页）
   ├─ 曲目名 + 作曲家
   ├─ 版本数：2 个版本（吉他 / 钢琴）
   └─ 最近演奏：吉他六线谱 · 1.5 屏/分
```

卡片主信息是**曲目**，版本数是一个 badge；点进曲目详情再选版本。

### 曲目详情

```
小宇 · 张震岳
标签：弹唱 / 流行
[演奏默认版本]  [导入新版本]  [编辑]  [分享]  [删除]

曲谱版本
├─ 吉他六线谱 · C 调 · 4 页 · 默认   [演奏] [拼谱] [设为默认] [删除]
└─ 钢琴版 · C 调 · 6 页             [演奏] [拼谱] [设为默认] [删除]
```

### 导入时归属

```
选图 → 自动处理 → 保存到
  ├─ 新曲目：填写曲目名/作曲家/标签
  └─ 已有曲目：搜索并选择
→ 版本信息：版本名（吉他六线谱/钢琴版）、乐器、调性、是否设为默认
→ 拼谱台 → 演奏
```

首次导入默认“新建曲目 + 默认版本”。

### 歌单

歌单条目是 `Song + 可选 Score`：默认用曲目的默认版本；演出需要特定版本时显式选。切换版本不影响曲目排序。

## 14.5 MVP 范围

**P0（进 MVP）**

- Song/Score 两层模型与迁移。
- 资料库按曲目展示，曲目详情有版本列表。
- 导入时选择“新曲目”或“已有曲目”。
- 至少一个默认版本；可新增版本、设默认。
- 演奏/拼谱入口以 Score 为单位，页面显示“曲目 / 版本”面包屑。

**P1**

- 版本管理增强：删除版本、重命名、复制版本、版本对比。
- 合并重复曲目。
- 歌单显式选版本。
- 按版本的乐器/调性筛选。

**不做（当前）**

- 不做在线曲库/版权内容分发。
- 不做乐谱语义编辑（音符、MIDI 编辑）。
- 不做跨曲目的自动版本识别（P2 可做标题相似建议）。

## 14.6 验收

1. 导入 4 页图片 → 新建曲目《小宇》→ 自动生成“默认”版本 → 资料库出现 1 个曲目卡片。
2. 同一曲目再导入 6 页钢琴谱 → 曲目卡片显示“2 个版本”；详情可切换演奏。
3. 设钢琴版为默认 → 曲目卡片封面/演奏入口跟随默认版本。
4. 删除默认版本 → 自动回退到剩余版本；没有剩余版本时提示删除整个曲目。
5. 歌单添加《小宇》→ 默认版本演奏；显式选钢琴版后按钢琴版演奏。
6. 旧 v2 数据迁移 → 每条旧曲谱变成独立曲目（1 个默认版本），页序/裁切/速度不丢。
7. 搜索“小宇”命中曲目；搜索“钢琴”命中版本并定位到该曲目。
