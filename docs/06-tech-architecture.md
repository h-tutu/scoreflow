# 06 · 技术架构（原生移动端 + 桌面）

## 6.1 载体与范围

移动端与桌面端都交付**原生 app**：Flutter 单代码库，一套 Dart 领域层与大部分 UI，编译为 iOS/iPadOS、Android、Windows、macOS 原生二进制，不使用 WebView/PWA。完整论证见 [09-platform-decision.md](09-platform-decision.md)。

| 端 | 首发 | 说明 |
|---|---|---|
| iPhone / iPad | ✅ v0.5 / v1.0 | iOS / iPadOS 16+；平板是演奏主设备 |
| Android 手机 / 平板 | ✅ v0.5 / v1.0 | Android 10+（API 29+） |
| Windows | ✅ v1.0 | Flutter Desktop；Windows 10 22H2+；与移动端完整对等 |
| macOS | ✅ v1.1 | Flutter Desktop；macOS 13+；功能对齐 Windows |
| Linux | P2 | 视需要评估，不首发 |
| HarmonyOS NEXT | P2 | 无官方 Flutter；需 OpenHarmony 社区分支或 ArkUI 另写 |
| Web / PWA | ❌ | 仅保留 `prototype/` 做交互与手感验证 |

**为什么 PWA 退出**：移动浏览器在长谱帧率与内存、iOS 输入（无 Web MIDI）、全屏/常亮/方向、存储配额、商店分发与兼容矩阵上都不可控。演奏主路径不能建立在这些不确定能力上。

**为什么不是双原生**：本产品是“自绘谱面 + 少量控制条/列表”，不是平台控件密集型；双原生会让 UI、平台层、测试与发布全部翻倍，单人成本约增加 40–60%。平台能力通过 CoreMIDI、AVAudioEngine、Vision、SAF 等薄通道补齐。

**桌面与移动端共用一套代码**：同一个 Flutter 工程、共享 Dart 领域层/数据层/大部分 UI；`platform/` 按 iOS/Android/Windows/macOS 分别实现，桌面补窗口/菜单/打印/自动更新。Windows 先发 v1.0，macOS 随 v1.1，Linux P2。

范围原则：

- **手机与平板同构**：同一套界面按宽度适配；平板横屏可双页。
- **离线优先**：不依赖账号与网络；所有曲谱与参数本地保存。
- **演奏路径优先**：导入、拼接可慢；演奏中任何操作必须有确定反馈，不弹权限框/更新框。
- **平台能力可降级**：MIDI、触觉、局域网遥控缺失时，键盘/热区/本地控制仍完整可用。

## 6.2 技术选型

| 层 | 选择 | 理由 |
|---|---|---|
| 应用形态 | **Flutter stable + Dart 3** | 一套代码覆盖 iOS/Android/Windows/macOS；AOT 原生二进制；无 WebView |
| 渲染引擎 | **Impeller（默认）/ Skia 回退** | 自绘长谱、稳定帧率；可控图片解码与缓存 |
| 路由 | go_router | 声明式路由；演奏台全屏栈易管理 |
| 状态 | Riverpod + 专用播放控制器（ValueNotifier/Listenable） | 高频帧不触发整树重建；依赖可测试 |
| 本地数据 | **SQLite（drift）+ 应用文件库** | 事务、索引、迁移成熟；原图放文件系统，避免数据库膨胀 |
| 图像处理 | `dart:ui` 解码 + isolate 图像分析 + OpenCV（opencv_dart/FFI） | 裁切/旋转/缩略图轻量；透视/找边/去底色按需 |
| PDF | pdfrx（PDFium） | 按页光栅化；P1 引入 |
| 音频 | 原生低延迟音频通道（AVAudioEngine / AAudio/Oboe） | 节拍器/预备拍需要采样级调度；Dart 只发命令 |
| 输入 | Flutter HardwareKeyboard + CoreMIDI/Android MIDI + GestureDetector | 覆盖 HID 键盘踏板、MIDI 踏板、触屏热区 |
| 常亮/全屏 | wakelock_plus + SystemChrome + 原生手势排除 | 演奏中不熄屏、隐藏系统栏、避开系统手势 |
| 桌面窗口/菜单 | window_manager + PlatformMenuBar / 原生菜单 + 打印（printing 或原生） | 桌面窗口尺寸、菜单、快捷键、打印/导出 |
| 遥控 | 局域网 WebSocket + mDNS + 二维码（P2） | 无公网信令；只传指令，不传图片；总体开关默认关闭 |
| 备份/分享 | archive + share_plus + file_picker / SAF | `.scoreflow.zip` 导入导出；系统分享面板 |
| 崩溃/分析 | Sentry 或 Crashlytics（默认关闭，匿名、可关） | 只上报错误栈/设备型号/引擎，不上传曲谱 |
| 测试 | flutter_test + integration_test/patrol + golden + XCTest/Espresso + 桌面 UI 测试 | 纯 Dart 单测、真机 E2E、平台通道单测、桌面窗口/文件/打印 |
| CI/发布 | GitHub Actions（macOS + Windows runner）+ Fastlane；TestFlight / Play 内部 + Windows 签名包 | iOS/Android 签名、Windows 安装器、分阶段发布 |

**不选**：

- **WebView 壳**：仍是浏览器内核，性能与能力天花板不变，还增加审核风险。
- **纯双原生**：平台整合上限最高，但单人成本翻倍；当前不选。
- **React Native + Skia**：可复用原型 TS 领域层，但长图内存、JS/桥接与插件质量不确定；作为备选记录，不采用。
- **Unity / 游戏引擎**：交互与包体都不匹配。
- **Tauri mobile / Capacitor**：底层仍是 WebView，PWA 的问题原样保留。

## 6.3 分层

```
┌──────────────────────────────────────────────────────────────┐
│ UI 层：资料库 / 导入向导 / 拼谱台 / 演奏台 / 设置 / 遥控      │
├──────────────────────────────────────────────────────────────┤
│ 领域层：layout（拼接布局） timeline（锚点） engine（翻页/滚动/锚点）│
│         import-pipeline（图像处理） commands（撤销栈）        │
├──────────────────────────────────────────────────────────────┤
│ 平台层：midi / audio / image / device / files / remote / desktop│
│         （Dart 接口 + iOS/Android/Windows/macOS 原生实现）  │
├──────────────────────────────────────────────────────────────┤
│ 数据层：SQLite（scores / pages / files / thumbs / …）         │
│         + 应用文件库（原图 / 缩略图 / 导出 / 备份）           │
├──────────────────────────────────────────────────────────────┤
│ 渲染层：strip-painter / image-cache / overlay                 │
└──────────────────────────────────────────────────────────────┘
```

原则：

- **领域层纯 Dart**：布局、停靠点、插值、路线不依赖 Flutter Widget，可在 isolate 与单测中复用。
- **平台层可替换**：Dart 先定义接口，再按 iOS/Android/Windows/macOS 实现；所有能力先检测/授权，失败静默降级并提示一次。
- **渲染层只读状态**：不直接改数据；所有编辑走命令 + 撤销栈。
- **单一写入口**：数据库写入集中在 repository；演奏快照、迁移、备份都走同一事务边界。
- **帧循环不碰 Widget 树**：引擎用 Ticker 更新 `y`，painter 重绘；控制条用独立状态，避免每帧 setState。

## 6.4 数据模型

> 曲目与版本分层：`Song` 是作品（管理单位），`Score` 是曲谱版本（演奏单位），`ScorePage` 是图片页。不要再用 `Score.title` 当曲目名。

```dart
typedef ID = String;

enum PageSource { photo, pdf, file, zip }
enum Engine { page, scroll, anchor }
enum GapMode { uniform, perPage }
enum AnchorKind { time, beat }

class Song {
  final ID id;
  final String title;
  final String? composer;
  final List<String> tags;
  final ID? defaultScoreId;         // 默认演奏版本
  final ID? coverScoreId;           // 封面取哪个版本
  final int createdAt;              // epoch ms
  final int updatedAt;
}

class Score {
  final ID id;
  final ID songId;                  // 属于哪个曲目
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
  final String fileKey;        // sha256，指向应用文件库
  final int width;             // 原图像素；布局用旋转后的有效宽高（见 05 §5.2.1）
  final int height;
  final int rotation;          // 0/90/180/270，渲染时烘焙
  final Trim trim;             // 0–0.4
  final ImageAdjust adjust;
  final List<MaskRect> masks;  // 归一化 0–1
  final PageSource source;
  final int? pageNumber;       // 原始页码（排序/显示用）
  final String? note;
}

class Trim {
  final double top, right, bottom, left;
}

class ImageAdjust {
  final bool grayscale;
  final double whitePoint;     // 0–1
  final double blackPoint;     // 0–1
  final double contrast;       // 0.5–2.0
  final double sharpen;        // 0–1
}

class MaskRect {
  final double left, top, width, height; // 归一化
}

class LayoutConfig {
  final double gap;                 // 默认页间距 px
  final Map<ID, double> pageGaps;   // 单页覆盖，可为负（重叠）
  final GapMode gapMode;
}

class PlaybackConfig {
  final Engine engine;
  final double speed;               // 屏/分钟
  final double readingLine;         // 0.2–0.55
  final bool countIn;
  final int bpm;
  final Timeline? timeline;
  final double? startC;             // 演奏起点（内容坐标）
  final double? endC;               // 演奏终点
}

class Timeline {
  final List<Anchor> anchors;
  final List<Route> routes;
}

class Anchor {
  final ID id;
  final double t;                   // 秒
  final double c;                   // 内容坐标 px
  final AnchorKind kind;
  final int? beat;
}

class Route {
  final ID id;
  final double fromC;
  final double toC;
  final int repeats;
}

class SetlistItem {
  final ID songId;
  final ID? scoreId;                // 空 = 使用 Song.defaultScoreId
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
  final ID scoreId;
  final double c;
  final Engine engine;
  final double speed;
  final bool playing;
  final bool locked;
  final int updatedAt;
}

class Settings {
  final String theme;               // light / dark / system
  final String language;            // zh-CN / en
  final bool leftHanded;
  final bool reduceMotion;
  final bool haptics;
  final Engine defaultEngine;
  final double defaultSpeed;
  final double defaultReadingLine;
  final bool midiEnabled;
  final bool analytics;
  final int schemaVersion;
}
```

说明：

- **不存“处理后图片”**：只存原图文件 + 裁切/旋转/色阶/遮罩参数，渲染时按需烘焙。撤销、重调、换设备都不失真。
- **内容坐标 `c` 是持久化单位**：不是像素偏移 `y`，因为 `y` 依赖视口高度。
- **v3 曲目/版本分层**：`Song` 管作品，`Score` 管可演奏版本；同一曲目可有多份谱。详见 [14-song-score-model.md](14-song-score-model.md)。
- **v2 补齐参数**：`ImageAdjust`、`MaskRect`、`startC/endC` 与 03 的自动处理、局部遮罩、起止点对齐。
- `schemaVersion` 存 `settings` 表；迁移前自动备份。
- 速度档案、引擎模式挂在 **Score 版本**上；同一曲目的不同版本可以有不同的速度和模式。设备组速度档案落 `sessions` 扩展字段（P1）。

## 6.5 存储

### 6.5.1 SQLite 表

| 表 | 主键 | 索引 | 内容 |
|---|---|---|---|
| `songs` | `id` | `updated_at`, `title` | 曲目元数据 + default/cover score |
| `scores` | `id` | `song_id`, `updated_at` | 版本元数据 + layout/playback JSON |
| `pages` | `id` | `score_id`, `sort_index` | 页参数（fileKey/宽高/裁切/调整/遮罩/页序） |
| `files` | `key` | `ref_count` | 原图文件（sha256、路径、mime、字节数、引用计数） |
| `thumbs` | `score_id_page_id` | `score_id` | 缩略图路径（长边 480） |
| `setlists` | `id` | `updated_at` | 歌单 |
| `setlist_items` | `(setlist_id, sort_index)` | `setlist_id` | 曲目 + 指定版本 + 顺序 |
| `sessions` | `score_id` | `updated_at` | 演奏快照（c/引擎/速度/锁定） |
| `settings` | `key` | — | 设置 + `schemaVersion` |
| `migrations` | `version` | — | 已应用迁移与时间 |

约束与策略：

- 开启 WAL、`foreign_keys=ON`；删除 Song 级联删除其 Score/Page/Thumb，删除 Score 只删该版本。
- `tags/layout/playback/trim/adjust/masks` 用 JSON 列；页序用 `sort_index`，不依赖数组顺序。
- 导入去重：文件内容 SHA-256；命中 `files.key` 则复用并 `ref_count++`。
- 删除：事务内删 `songs/scores/pages/thumbs`，`files.ref_count--`；为 0 时删文件。
- 启动时孤儿文件 GC：只清 `files` 无引用且超过 24h 的文件，避免误删导入中的临时文件。
- 备份导出 `.scoreflow.zip`：`manifest.json`（schemaVersion + songs/scores/pages/setlists/setlist_items/settings）+ `files/` + `thumbs/`；导入先解压到 staging，校验后原子替换。
- 迁移：逐版 migration；迁移前写一份自动备份；迁移失败回滚并保留旧库。v2→v3 按 [14-song-score-model.md](14-song-score-model.md) 把每条旧 Score 提升为“1 个 Song + 1 个默认版本”。

### 6.5.2 文件库

```
<app-support>/scoreflow/
├── db/scoreflow.sqlite
├── files/<sha256>.<ext>
├── thumbs/<scoreId>/<pageId>.webp
├── exports/
└── backups/
```

- 原图写入采用“临时文件 + fsync + rename”，避免半写。
- 路径统一走 `path_provider`：iOS/Android 为应用沙盒；Windows 为 `%APPDATA%`，macOS 为 `~/Library/Application Support`；桌面不使用全盘路径硬编码。
- iOS 将 `thumbs/`、`exports/` 标记为不进入 iCloud 备份；原图属于用户数据，默认随系统备份（可在设置里关闭）。
- Android 通过 SAF/系统文档选择器导入导出，不申请全盘存储权限。
- 空间检查：低于 1GB 时提示清理；缩略图可重建，原图不可自动清。
- 导入 PDF 时按 DPI 光栅化为页图；源 PDF 保留用于重渲染（P1）。

## 6.6 渲染管线

```
导入
  PhotosPicker / Camera / File / PDF
    → EXIF 方向
    → 解码 targetWidth（长边 > 4096 则降采样）
    → 缩略图（480）
    → SHA-256
    → 文件写入 + 页参数（宽高/裁切/调整/遮罩）

布局
  pages + LayoutConfig
    → layout() 纯 Dart
    → [{top, dispH, scale}]
    → T

演奏
  y + 视口
    → 可见页集合（±0.5H / +1.5H）
    → ui.Image 缓存命中？否 → 解码队列
    → Canvas.drawImageRect（源矩形裁切；旋转烘焙）
    → 每页绘制在 top_i − y
```

Flutter 实现要点：

- **不生成整条谱带纹理**：每个可见页单独 `drawImageRect`；总高只用于布局与滚动范围。
- `ui.instantiateImageCodec(bytes, targetWidth: …)` 解码；解码尺寸取 `min(page.width, W·dpr)`，不按原图全尺寸。
- 旋转在解码后烘焙到缓存图，或用 canvas transform；裁切用源矩形，不改变宽高比。
- 遮罩用 `clipRect` + 白色填充；不修改原图。
- 谱面画布放在 `RepaintBoundary`；控制条/覆盖层独立，不随 `y` 重绘。
- 引擎用 `Ticker` 驱动，更新 `ValueNotifier<double> y`；`CustomPainter.shouldRepaint` 只比较 `y/zoom/theme`，不每帧 setState。
- 120Hz 设备帧预算 8.3ms：只绘制可见页；避免 `saveLayer`；大图降采样；缓存命中优先。
- 桌面：用窗口尺寸/高 DPI 计算 `W/H`；鼠标滚轮/触控板滚动、键盘快捷键；大画布同样只画可见页，不因窗口大而重绘全谱。
- 双页模式：两列各自布局，共享或独立 `y`，见 05 §5.6.3。
- 内存压力：`didHaveMemoryPressure` 清 LRU、降采样、提示；播放中不弹窗，静默降级。
- 导出整图时用 `ui.PictureRecorder`；超过 8192px 或 8 页只导出分卷 PDF（见 05 §5.3）。

## 6.7 平台能力与兼容矩阵

### 移动端（iOS / Android）

| 能力 | iOS / iPadOS 16+ | Android 10+ | 实现 / 备注 |
|---|---|---|---|
| 本地数据库 / 文件 | ✅ | ✅ | SQLite + 应用沙盒；Android SAF |
| 离线全流程 | ✅ | ✅ | 应用包内置资源，无网络依赖 |
| 常亮 | ✅ | ✅ | wakelock_plus；低电量模式可能被系统覆盖 |
| 沉浸式全屏 | ✅ | ✅ | SystemChrome；隐藏 Home Indicator / 系统栏 |
| 方向锁定 | ✅ | ✅ | iPad 分屏/Stage Manager 下可能不生效 |
| MIDI（USB/BLE） | ✅ | ✅ | CoreMIDI / Android MidiManager；BLE 设备差异大 |
| HID 键盘踏板 | ✅ | ✅ | 硬件键盘事件；需避免焦点/输入框截获 |
| 音量键 | ❌ | ⚠️ | iOS 系统保留；Android 可捕获但默认不绑定 |
| 触觉 | ✅（类型有限） | ✅ | HapticFeedback；可关闭 |
| 相机 / 相册 | ✅ | ✅ | 系统选择器；iOS PHPicker 不需相册权限 |
| PDF 光栅化 | ✅ | ✅ | pdfrx/PDFium；P1 |
| 局域网遥控 | ✅（前台） | ✅（前台） | 本地网络权限 / 附近设备权限；不依赖公网 |
| 后台执行 | ⚠️ | ⚠️ | 演奏前台；切后台自动暂停，不承诺后台走谱 |
| 外接显示器 / 分屏 | ⚠️ | ⚠️ | P2；不作为演奏主路径 |
| 应用商店 | ✅ App Store | ✅ Google Play + 国内渠道 | 需隐私清单/Data safety/备案 |

### 桌面端（Windows / macOS）

| 能力 | Windows 10 22H2+ | macOS 13+ | 实现 / 备注 |
|---|---|---|---|
| 本地数据库 / 文件 | ✅ | ✅ | SQLite + `path_provider`；桌面路径不硬编码 |
| 离线全流程 | ✅ | ✅ | 应用包内置资源，无网络依赖 |
| 常亮 | ✅ | ✅ | SetThreadExecutionState / IOPMAssertion（原生通道） |
| 沉浸式全屏 | ✅ | ✅ | 无边框全屏；隐藏窗口装饰/菜单栏 |
| 方向锁定 | — | — | 桌面不适用 |
| MIDI（USB/BLE） | ✅ | ✅ | WinMM/WinRT MIDI / CoreMIDI；BLE 设备差异大 |
| HID 键盘踏板 | ✅ | ✅ | 硬件键盘 + 全局快捷键；需避免输入框截获 |
| 音量键 | ⚠️ | ❌ | Windows 可全局钩子但默认不绑定；macOS 媒体键不可靠 |
| 触觉 | ❌ | ❌ | 静默忽略 |
| 相机 / 文件导入 | ⚠️ / ✅ | ⚠️ / ✅ | 桌面以文件选择器为主；摄像头可选 |
| PDF 光栅化 | ✅ | ✅ | pdfrx/PDFium；P1 |
| 局域网遥控 | ✅ | ✅ | 桌面可作 host；本地网络/防火墙权限 |
| 后台执行 | ✅ | ✅ | 桌面 app 可后台；失焦是否暂停由设置决定 |
| 多显示器 / 高 DPI | ✅ | ✅ | window_manager + MediaQuery 重排 |
| 打印 / 导出 | ✅ | ✅ | 系统打印 / 分卷 PDF |
| 应用分发 | ⚠️ | ⚠️ | 直接签名安装器/公证 DMG；商店可选 |
| 自动更新 | ⚠️ | ⚠️ | WinSparkle/Sparkle 或自建；v1.0 后补 |
| 多窗口 | ⚠️ | ⚠️ | 插件/原生；不作为首发必需 |

降级策略：

- 无 MIDI / 蓝牙权限拒绝：引导 HID 键盘踏板或屏幕热区；不阻塞演奏。
- 无触觉：静默忽略；仍保留视觉/声音反馈。
- 低电量模式/过热：降到 60fps 或降采样，显示一次提示；不改变位置。
- 内存压力：清缓存、降采样；仍不足时提示“关闭其他应用”，不白屏。
- 无本地网络权限（遥控）：提示去设置；平板本地控制始终可用。
- iPad 分屏/方向锁定失效：退出演奏或引导全屏；不假定方向固定。
- 音频中断（来电/其他 app 占用）：暂停节拍器与走谱，回前台提示继续。
- 桌面无 MIDI：改用 HID 键盘/鼠标快捷键；不阻塞演奏。
- 桌面无触觉：静默忽略，保留视觉/声音反馈。
- 桌面本地网络/防火墙拒绝：遥控不可用；本地控制始终可用。
- 桌面窗口/菜单异常：回退到应用内菜单与快捷键，不依赖原生菜单。
- 桌面高 DPI/多屏：按当前窗口重排，不假定固定分辨率。

### 平台通道约定

```
lib/platform/
├── midi/midi_service.dart          # 设备列表/连接/事件流/学习
├── audio/metronome_service.dart    # 预备拍/节拍器调度
├── image/image_service.dart        # 解码/缩略图/透视/找边
├── device/device_service.dart      # 常亮/全屏/方向/触觉/手势排除
├── files/file_service.dart         # 导入/导出/SAF/分享
├── desktop/window_service.dart     # 窗口/菜单/快捷键/高 DPI
├── desktop/printing_service.dart   # 打印/PDF 输出
└── remote/remote_host.dart         # WebSocket/mDNS/配对
```

- Dart 侧只依赖接口；iOS 实现在 `ios/Runner/Platform/`，Android 在 `android/.../platform/`，桌面在 `windows/runner/`、`macos/Runner/`。
- 通道错误统一映射为 `PlatformFailure(code, message)`；UI 只显示可行动文案。
- 演奏中不请求权限；权限在进入设置/导入/连接时申请，失败可重试。

## 6.8 遥控架构（P2）

```
[平板/桌面] 演奏台 host
  ├─ 启动局域网 WebSocket（随机端口）
  ├─ mDNS 广播 _scoreflow._tcp
  └─ 显示二维码：ws://<ip>:<port>?code=<6位>
        ▲
        │ 局域网直连（只传 JSON 指令/状态）
[手机] 遥控器
```

- 配对：6 位码 + 一次性 token；会话 2 小时过期；指令白名单（前进/后退/暂停/调速/切曲/锁定）。
- 状态：平板每 500ms 推送 `{page,total,playing,speed,locked}`；手机 3 秒无心跳显示“重连中”。
- 断线：平板 3 秒无心跳自动回到本地可操作；不阻塞演奏。
- 网络：优先同一 Wi-Fi；mDNS 被阻时二维码带 IP 手输；无局域网则提示不可用。
- 权限：iOS 首次需本地网络（`NSLocalNetworkUsageDescription` + Bonjour 服务）；Android 13+ 需附近 Wi-Fi/设备权限。
- 安全：只传指令与状态，不传曲谱；不经过公网信令；不提供文件读取。
- **总体开关**：默认关闭；关闭时不开监听、不广播、不接受连接；设置里手动开启。
- 备选：BLE GATT（无局域网时，P2 评估）；不走 WebRTC/公网 TURN。

## 6.9 离线、更新与发布

- **离线**：代码、字体、图标、示例全部随包；曲谱/参数在本地；无 Service Worker。
- **移动更新**：App Store / Google Play / 国内渠道；Android 可用应用内更新提示；**演奏中绝不弹更新/不重启**。
- **桌面分发**：Windows 签名安装器（EXE/MSIX）+ 可选 Microsoft Store；macOS 公证 DMG + 可选 Mac App Store；自动更新用 WinSparkle/Sparkle 或自建；演奏中不重启。
- **迁移**：`schemaVersion` 逐版迁移；迁移前自动备份；失败回滚并保留旧数据。
- **发布**：TestFlight / Play 内部轨道先行；Windows 内测包并行；macOS 公证包随 v1.1；分阶段放量；崩溃率/ANR 达标再全量。
- **崩溃上报**：默认关闭；用户开启后只上报错误栈、设备型号、引擎、页面数，不含标题/图片/曲谱内容。
- **商店/分发材料**：iOS 隐私清单、Android Data safety、Windows 安装器签名、macOS 公证、权限说明、隐私政策、版权声明；国内渠道按备案/软著要求准备。

## 6.10 隐私与安全

- 默认不上传任何曲谱；无账号也能用。
- 分析默认关闭；开启也只上报匿名计数（页面数、引擎、错误码），不上传图片/标题。
- 权限按需申请：

| 权限/能力 | 触发 | 拒绝后 |
|---|---|---|
| 相机 | 手机拍照 / 桌面摄像头（可选） | 仍可从相册/文件导入 |
| 相册 | 系统选择器（PHPicker/Photo Picker） | 无需全量相册权限 |
| 蓝牙 | MIDI/BLE 踏板（移动/桌面） | 改用 HID 键盘/热区 |
| 本地网络 | 手机遥控 / 桌面 host | 本地控制可用 |
| 文件读写 | 导入/导出/备份（移动 SAF/桌面文件选择器） | 仅应用沙盒内可用 |

- 遥控配对码 6 位、2 小时过期；指令白名单；不提供文件读取。
- 分享包由用户主动导出，内容自担版权。
- 本地数据受 iOS Data Protection / Android 文件级加密保护；桌面受系统用户目录权限保护；P2 可加应用锁。
- 桌面分发需 Windows 代码签名、macOS Developer ID 公证；不上传曲谱，不上报标题/图片。

## 6.11 测试策略

| 层 | 工具 | 覆盖 |
|---|---|---|
| 单元 | flutter_test | 布局单调性、停靠点、PCHIP 插值、时长校准、裁切边界、迁移 |
| 组件/Golden | flutter_test + golden | 导入向导、拼谱台滑杆、控制条状态、3 种宽度/主题 |
| E2E | integration_test + patrol | 导入→拼接→演奏→暂停→恢复；权限；转屏；生命周期 |
| 原生 | XCTest / Espresso / 桌面 UI 测试 | MIDI、音频、SAF、mDNS、手势排除、窗口/打印 |
| 性能 | DevTools / Instruments / Perfetto / 桌面 profiler | 20 页滚动帧率、冷启动、内存、120Hz、高 DPI |
| 真机 | 手动矩阵 + TestFlight/Play/Windows 内测 | iPhone/iPad、Pixel/红米、华为/荣耀、Windows 10/11、macOS 13+ |
| 发布 | 商店预审/试飞/签名包 | 隐私清单、权限文案、截图、崩溃/ANR、Windows 签名、macOS 公证 |

必测用例：

1. 4 页真实样本（1080×1527）导入 → 自动裁页眉页脚 → 拼接 → 翻页模式走完。
2. 20 页、总高 > 16384px 的曲谱，确认不尝试单图渲染；帧率/内存达标。
3. 演奏中切后台 30 秒、来电、转屏、锁屏四类中断，位置不跳、不自动播放。
4. HID 键盘踏板（PageDown）连踩 10 次，不丢页、不卡死。
5. 锁定后单击/滑动/双指捏合/双击均不改变状态；双指长按 1.2s 解锁。
6. 飞行模式全流程可用。
7. MIDI 踏板在 iOS/Android/Windows/macOS 连接、断线、重连、按键学习均正常。
8. 备份导出 → 清空 → 导入，页序/裁切/速度/歌单完整还原。
9. 旧 schema 升级到新版本，数据完整、迁移前备份可回滚。
10. 冷启动 < 2s；30 页曲目打开到可演奏 < 1.5s。
11. 低电量模式/过热降级后，位置不跳、提示只出现一次。
12. Android 返回手势与左/右缘热区不冲突；iOS Home Indicator 不遮挡控制条。
13. VoiceOver / TalkBack 能操作菜单与控制条；外接键盘可聚焦。
14. 上架前隐私清单/Data safety/签名公证与实际权限一致。
15. Windows 10 22H2/11：20 页滚动 ≥ 55fps、内存 < 500MB；安装/卸载/升级；MIDI/HID。
16. macOS 13+：公证 DMG 可安装；20 页滚动；MIDI/HID；文件/打印。

## 6.12 代码目录建议

```
scoreflow/
├── app/                          # Flutter 应用（iOS/Android/Windows/macOS）
│   ├── lib/
│   │   ├── app/                  # 启动、路由、主题、全局错误边界
│   │   ├── features/
│   │   │   ├── library/
│   │   │   ├── import/
│   │   │   ├── stitch/
│   │   │   ├── perform/
│   │   │   ├── setlist/
│   │   │   ├── remote/           # P2
│   │   │   └── settings/
│   │   ├── core/
│   │   │   ├── render/           # strip-painter、image-cache
│   │   │   ├── import_pipeline/  # 图像处理管线
│   │   │   └── commands/         # 编辑命令 + 撤销栈
│   │   ├── data/
│   │   │   ├── db/               # drift schema、迁移
│   │   │   ├── files/            # 文件库、哈希、引用计数
│   │   │   └── backup/           # zip 导出/导入
│   │   ├── platform/             # Dart 接口（midi/audio/device/files/desktop/remote）
│   │   └── ui/                   # 设计系统、通用组件
│   ├── ios/  android/  windows/  macos/   # runner + 原生平台实现
│   ├── test/                     # 单元 + golden
│   └── integration_test/         # 真机 E2E
├── packages/
│   └── scoreflow_core/           # 纯 Dart：layout/engine/timeline（D5 开源候选）
└── tool/                         # benchmark、样例数据、截图
```

> 拆 `scoreflow_core` 的理由：不依赖 Flutter，便于单测、移动/桌面共用、后续按 D5 开源核心；UI、平台层、图像处理留在 `app/`。

## 6.13 关键指标

| 指标 | 目标 |
|---|---|
| 冷启动（移动中端机） | < 2s |
| 冷启动（Windows） | < 2.5s |
| 30 页打开到可演奏 | < 1.5s（首屏只解码 2–3 页） |
| 帧率（60Hz 中端机） | ≥ 55fps；低端 30fps 降级 |
| 帧率（120Hz 平板） | ≥ 90fps |
| 桌面 20 页滚动（Windows/macOS） | ≥ 55fps；高 DPI/多屏不白屏 |
| 内存峰值（20 页 1080×1527） | 移动 < 350MB；桌面 < 500MB |
| 触摸/踏板/键盘到响应 | < 50ms |
| 崩溃/ANR | crash-free > 99.5%；ANR < 0.1% |
| MIDI 连接/重连 | 连接 < 2s；断线重连 < 3s |
| 移动安装包（arm64） | < 60MB；图像增强模块可拆分 |
| 桌面安装包（Windows/macOS） | < 80MB；资源可拆分 |
| 数据迁移 | 旧版本 100% 可迁移，失败可回滚 |
| 离线 | 飞行模式全流程可用 |
