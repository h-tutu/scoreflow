# 谱流 · ScoreFlow

> 把一叠曲谱图片，拼成一条会自己走的谱带。

面向乐器演奏者的跨端软件：**导入曲谱图片 → 排序与裁切 → 拼接成一条连续谱带 → 按速度或节奏自动走谱**。演奏时双手不离琴，用踏板、键盘或屏幕热区控制。

曲目按 **Song（作品）→ Score（曲谱版本）→ Page（图片页）** 管理：一首歌可以同时有吉他六线谱、钢琴谱或不同调的版本。详见 [14-song-score-model.md](docs/14-song-score-model.md)。

## 项目状态

| 项 | 状态 |
|---|---|
| 设计文档 | v3：移动端 + 桌面端均为**原生 app（Flutter）**，见 [10-development-baseline.md](docs/10-development-baseline.md) |
| 可交互原型 | `prototype/index.html`，仅用于验证交互与手感；**不是交付形态** |
| 真实样本分析 | `docs/08-sample-analysis.md`，样本见 `assets/reference/guitar-tab-page-1.png` |
| 正式开发 | **进行中 · M0**：Flutter 工程/纯 Dart 核心/20 页基准/导入管线/MIDI spike/3 个视觉方向已建立；Android profile APK 已构建；见 [11](docs/11-m0-runbook.md)、[12](docs/12-theme-directions.md) |

## 载体决定

| 项 | 决定 |
|---|---|
| 手机 / 平板 | **原生 app**：Flutter 单代码库，iOS/iPadOS 16+、Android 10+ |
| Windows | **原生桌面 app**：Flutter Desktop，v1.0 与移动端完整对等；Windows 10 22H2+ |
| macOS | **原生桌面 app**：Flutter Desktop，v1.1 完整对等；macOS 13+ |
| Linux / HarmonyOS NEXT | P2；无官方 Flutter 的鸿蒙需另评估 |
| Web / PWA | **不做交付载体**；浏览器仅保留交互原型 |
| 无手控制 | HID 键盘踏板 + CoreMIDI / Android MIDI / WinMM + 屏幕热区 |
| 发布 | App Store / 国内安卓渠道 / Windows 签名安装器 / macOS 公证 DMG |

为什么改：手机浏览器在**长谱帧率与内存、iOS 输入（无 Web MIDI）、全屏/常亮/方向、存储配额、商店分发**上都不可控；演奏主路径不能建立在这些不确定能力上。桌面端同样走 Flutter Desktop，与移动端共享 Dart 核心/大部分 UI；Windows v1.0、macOS v1.1，不做 Web/PWA。详细对比（PWA / Flutter / RN+Skia / 双原生）见 [09-platform-decision.md](docs/09-platform-decision.md)。

原型仍是网页，是因为它只需验证交互手感、迭代成本最低；正式实现会把 05 的布局/引擎公式与测试向量移植到 Dart，原型 JS 冻结为对照实现。

## 为什么不是"先拼成一张大图再滚"

用户的心智和操作**就是拼接**：选页、排序、裁掉页眉页脚、把接缝对齐、看一条连续的谱。这一点完整保留。区别只在底层：

| | 工作态（编辑/演奏） | 导出态（分享/打印） |
|---|---|---|
| 做法 | 分片虚拟卷：页面独立存储，按内容坐标排成一条虚拟长卷，只渲染视口附近 2–3 页 | 物理合并：真正写出一张长图或分卷 PDF |
| 好处 | 改页序/裁切/补拍不用重来；不受 GPU 纹理上限限制；内存可控 | 得到"一张图"的成品 |
| 代价 | 实现比 `concat` 复杂 | 一次性、不可逆 |

**判断**：运行时永远用分片虚拟卷，物理合并只作为导出动作。以你这张 1080×1527 的 4 页谱为例，总高约 6108px，物理合并其实完全可行；但一旦到 8 页以上（>12000px）就会超过多数移动 GPU 的 8192px 纹理上限，而虚拟卷没有这个天花板。同时，裁切、换页序、补拍某页都不需要重新生成整图。

## 四个核心决定

1. **拼接是主流程，不是附属功能。** 独立"拼谱台"：页序、统一页宽、逐页裁切、页间距/重叠、接缝检查、试奏。
2. **三种走谱引擎，按曲目记忆。** 平滑翻页（默认）｜连续滚动｜锚点时间轴（变速/反复）；MVP 先做前两种，锚点进 v1.0。
3. **无手控制优先。** 蓝牙键盘踏板 / MIDI 踏板 > 屏幕大热区 > 手势；演出锁防止误触，常亮+全屏+深色。
4. **曲目档案优先。** 资料库按曲目管理；曲目下挂多个曲谱版本；拼谱/演奏以版本为单位。

## 文档地图

| 文档 | 内容 |
|---|---|
| [01-product-vision.md](docs/01-product-vision.md) | 用户、场景、竞品差异、设计原则、不做什么 |
| [02-interaction-model.md](docs/02-interaction-model.md) | 核心心智模型、状态机、热区、手势、踏板映射、演奏锁 |
| [03-feature-spec.md](docs/03-feature-spec.md) | 全功能清单与验收标准（F-A01 … F-J06） |
| [04-screen-flows.md](docs/04-screen-flows.md) | 页面地图、关键流程、线框 |
| [05-scroll-engine.md](docs/05-scroll-engine.md) | 坐标系、拼接算法、三引擎、校准、锚点、性能 |
| [06-tech-architecture.md](docs/06-tech-architecture.md) | 原生技术选型、数据模型、存储、兼容矩阵、遥控、桌面、测试 |
| [07-roadmap.md](docs/07-roadmap.md) | MVP 范围、里程碑、风险、待决策 |
| [08-sample-analysis.md](docs/08-sample-analysis.md) | 真实样本的版式分析与针对性设计 |
| [09-platform-decision.md](docs/09-platform-decision.md) | 平台载体决策：为什么放弃 PWA、为什么选 Flutter |
| [10-development-baseline.md](docs/10-development-baseline.md) | 开发前已确认决策、M0 范围/验收、工程结构与开工清单 |
| [11-m0-runbook.md](docs/11-m0-runbook.md) | M0 设备运行手册、记录表与 go/no-go |
| [12-theme-directions.md](docs/12-theme-directions.md) | M0 三个视觉方向（深色舞台 / 纸感练习 / 中性工具） |
| [13-m0-report.md](docs/13-m0-report.md) | M0 技术验证报告：已完成/待采集/风险 |
| [14-song-score-model.md](docs/14-song-score-model.md) | 曲目 / 曲谱版本 / 页面模型，曲目视角的 MVP 设计 |

## 开发

```sh
./tool/bootstrap-flutter.sh   # 首次，安装 Flutter 3.50.3 到 .tooling/
./tool/check.sh               # core + app 的 analyze/test
./tool/dev.sh flutter run -d <device-id>

# 或安装已构建的 Android profile APK
./tool/install-apk.sh
```

工程说明见 [app/README.md](app/README.md)，M0 设备运行见 [11-m0-runbook.md](docs/11-m0-runbook.md)。

## 打开原型

1. 双击 `prototype/index.html`（Chrome / Edge / Safari 均可）。
2. 点「载入示例」直接体验；或「导入图片」选择自己的曲谱照片（可多选、可拖入）。
3. 左侧拼谱台可排序、裁切页眉页脚、调页间距；右侧演奏台切换三种模式。
4. 键盘：`空格` 播放/暂停，`→/PageDown` 前进，`←/PageUp` 后退，`↑/↓` 调速，`L` 演奏锁，`F` 全屏，`D` 夜间。

> 原型只验证交互与手感：不含 PDF、云同步、MIDI、双设备遥控、局部遮罩；裁切为手动滑杆，"一键裁切"只是固定建议值，真正的跨页重复条带识别在正式版实现。原型不持久化，刷新后需重新导入。**原型是网页，不代表最终原生性能与平台能力。**

## 界面预览

| 桌面 · 拼谱台 | 桌面 · 滚动模式 |
|---|---|
| ![拼谱台](assets/screenshots/stitch.png) | ![滚动模式](assets/screenshots/scroll.png) |
| **手机 · 翻页** | **手机 · 设置** |
| ![手机](assets/screenshots/mobile.png) | ![设置](assets/screenshots/mobile-settings.png) |

> 截图由真实 Chromium 渲染生成，示例谱为程序绘制的模拟版式，不是真实曲谱内容；最终原生 UI 会按 iOS/Android/Windows/macOS 平台适配，且主题视觉会重新设计；布局与交互以此为准，像素级外观会调整。

## 兼容目标

- **iOS / iPadOS 16+**：iPhone、iPad；平板横屏为演奏主场景。
- **Android 10+**：手机与平板；覆盖主流国产 ROM。
- **Windows 10 22H2+ / 11**：v1.0 桌面完整对等；签名安装器直接分发，商店可选。
- **macOS 13+**：v1.1 桌面完整对等；公证 DMG 直接分发，商店可选。
- **MIDI**：iOS/iPadOS 走 CoreMIDI，Android 走 MIDI API，Windows 走 WinMM/WinRT，macOS 走 CoreMIDI；USB/BLE 踏板均可，设备差异需真机验证。
- **键盘踏板**：HID 键盘事件，无需驱动；四端均可用。
- **已知边界**：iOS 系统保留音量键，应用无法可靠捕获；手机遥控依赖本地网络权限；Linux 与 HarmonyOS NEXT 为 P2；不承诺 Web/PWA 版本。

## 目录

```
scoreflow/
├── README.md
├── docs/                    设计文档（01–14）
├── prototype/               可交互原型（index.html + styles.css + app.js）
├── app/                     Flutter 应用（iOS/Android/Windows/macOS）
├── packages/scoreflow_core/ 纯 Dart 核心（布局/停靠点/引擎/时间轴）
├── tool/                    开发环境/检查脚本
└── assets/
    ├── reference/           用户提供的真实曲谱样本（仅作设计参考）
    └── screenshots/         原型界面截图
```
