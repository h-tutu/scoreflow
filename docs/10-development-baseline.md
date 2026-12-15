# 10 · 开发基线（2026-12-15 确认）

> 用途：开工前冻结决策与 M0 范围。后续变更走 07 的 D 编号，不口头改。
> 关联：[06 技术架构](06-tech-architecture.md)、[07 路线图](07-roadmap.md)、[09 平台决策](09-platform-decision.md)。

## 10.1 已确认决策

| # | 决策 | 结论 |
|---|---|---|
| D0 | 移动端载体/框架 | 原生 app；**Flutter 单代码库**；不做 Web/PWA 交付 |
| D7 | 桌面载体 | **Flutter Desktop**；与移动端共享 Dart 核心/大部分 UI；Windows + macOS runner |
| 版本节奏 | 桌面何时上 | **移动端 MVP 先发（v0.5）**；**Windows 桌面 v1.0 完整对等**；**macOS v1.1**；Linux P2 |
| 桌面平台 | 首发顺序 | **Windows 先，macOS 紧随** |
| 桌面功能 | v1.0 边界 | **与移动端完整对等**：演奏台、踏板、MIDI、全屏常亮、拼谱/资料库/导出/打印 |
| D9 | 最低系统 | **iOS/iPadOS 16+、Android 10+、Windows 10 22H2+、macOS 13+** |
| MVP 引擎 | 走谱引擎 | **平滑翻页 + 连续滚动**进 MVP；**锚点时间轴 v1.0** |
| 曲目模型 | 曲目/曲谱 | **Song 曲目 → Score 曲谱版本 → ScorePage 页面**；一首曲目可多版本；MVP 支持新建/追加版本/默认版本 |
| MVP 数据 | 备份/迁移 | **备份/恢复 + schema 迁移进 MVP**；元数据、回收站、排序、标签筛选留 v1.0 |
| D10 | 首发地区/渠道 | **中国优先**：App Store 中国区 + 国内安卓主渠道；Google Play/海外后置 |
| D12 | 开发/上架主体 | **个人主体**；Apple Developer 个人账号；软著/备案按个人 |
| 账号 | 开发者账号 | **都还没有**；M0 期间开始申请 Apple Developer、国内渠道、App 备案/软著 |
| 设备 | 现有测试设备 | **Android 手机 + Windows PC**；可借 **iPhone / iPad / Mac / Android 平板**，型号待确认 |
| D12b | App 名称/包名 | **「谱流 ScoreFlow」**；临时包名 **`com.scoreflow.app`**；上架前确认域名/唯一性后定稿 |
| D13 | UI 设计方向 | **统一设计系统 + 桌面原生窗口/菜单/快捷键**；**主题视觉重新设计**；先出 3 个方向 |
| D1 | 整图导出 | **仅短谱**：`T ≤ 8192px` 且 `≤ 8 页`；默认导出分卷 PDF |
| D2 | 遥控传输 | **局域网 WebSocket + mDNS**；**总体开关默认关闭**；关闭时不开监听、不广播、不接受连接 |
| D3 | 云同步 | **不做**；本地存储 + 备份 zip 为数据迁移路径 |
| D4 | 商业模式 | **MVP 免费**；正式版等真实用户验证后再定 |
| D5 | 开源 | **核心布局/引擎/时间轴开源，产品/UI/端集成闭源**；先私有，M0/MVP 稳定后再拆 |
| D6 | 自动裁切 | **标准强度 + 首次必须预览**；可一键还原 |
| D11 | 桌面分发 | **直接分发为主 + 商店可选**：Windows 签名安装器、macOS 公证 DMG；Microsoft Store/Mac App Store 后补 |

## 10.2 M0 目标

用 **5 人日**验证“原生 Flutter 载体”是否成立；不通过就重评，不先铺完整 UI。

### 范围

1. **工程骨架**：Flutter 项目、iOS/Android/Windows runner、路由、主题 token、平台接口空实现。
2. **纯 Dart 核心**：把 05 的布局、停靠点、滚动的数学部分移植成可测试包。
3. **虚拟卷基准**：20 页、总高 > 16384px；只画可见页；帧率/内存/白屏检查。
4. **导入管线**：选图/解码/缩略图/SHA-256/文件库/裁切参数；20 张 1080×1527。
5. **输入 spike**：HID 键盘（PageUp/PageDown）、MIDI 设备连接/断线重连（有设备时）。
6. **Windows 冒烟**：同一个 Flutter 工程出 Windows 包，验证窗口、文件、20 页滚动。
7. **视觉方向**：并行出 3 个主题方向的关键界面 mock，不阻塞核心。

### 验收指标

| 项 | 目标 |
|---|---|
| 20 页虚拟卷 | 不生成整图；Android 手机 ≥ 55fps；Windows ≥ 55fps；无白屏 |
| 内存 | Android 峰值 < 350MB；Windows 峰值 < 500MB |
| 导入 | 20 张 1080×1527：解码 + 缩略图 + 哈希去重 < 5s |
| 冷启动 | Android < 2s；Windows < 2.5s（M0 壳可放宽，记录基线） |
| 输入 | HID PageDown 连按 10 次不丢页；MIDI 能连接/重连（有设备时） |
| 工程 | Android APK、Windows 包、iOS 模拟器构建通过 |
| 视觉 | 3 个主题方向各 3–5 张关键界面 mock |
| 结论 | 输出一页 go/no-go：达标项、未达标项、下一步 |

### 明确不做

- 完整资料库/拼谱台/演奏台 UI。
- PDF、MIDI 生产接入、遥控、云同步、A-B、歌单、双页。
- 桌面签名/公证/自动更新/商店上架。
- macOS 构建（M0 只保证工程可扩展）。
- 最终视觉定稿。

## 10.3 工程与仓库

### 目录

```
scoreflow/
├── app/                         # Flutter 应用（iOS/Android/Windows/macOS runner）
│   ├── lib/app/                 # 启动、路由、主题
│   ├── lib/features/            # library/import/stitch/perform/settings
│   ├── lib/platform/            # Dart 接口 + 平台实现
│   ├── lib/ui/                  # 设计系统
│   ├── ios/ android/ windows/ macos/
│   └── test/ integration_test/
├── packages/
│   └── scoreflow_core/          # 纯 Dart：layout/engine/timeline（D5 开源候选）
├── docs/
├── prototype/                   # 已冻结的 Web 交互原型
└── assets/
```

- 为什么拆 `packages/scoreflow_core`：纯 Dart、无 Flutter 依赖，便于单测、后续开源（D5）与桌面/移动共用。
- 已 `git init`；`.gitignore` 覆盖 `.tooling/`、Flutter/Dart/IDE/构建产物。
- Flutter 版本固定在 `tool/bootstrap-flutter.sh`（3.50.3）；如后续使用 FVM，再提交 `.fvmrc`。
- `analysis_options.yaml` + `flutter_lints`; CI 先跑 `dart format --set-exit-if-changed`、`flutter analyze`、`flutter test`。
- 临时包名：`com.scoreflow.app`；正式签名前必须定稿。

### 首批依赖

| 用途 | 包 |
|---|---|
| 数据库 | drift + sqlite3_flutter_libs |
| 文件/路径 | path_provider + file_picker |
| 图片/相机 | image_picker（相机 P1）+ image（缩略图辅助）；M0 先用 file_picker |
| UI | material_ui（Flutter 3.50 的 Material 包） |
| 状态/路由 | riverpod + go_router |
| 桌面窗口 | window_manager（Windows/macOS） |
| 常亮/全屏 | wakelock_plus + SystemChrome |
| MIDI | 先用 `flutter_midi_command` 做 spike；生产视兼容性改薄通道 |
| 测试 | flutter_test + integration_test；golden 后续 |

> PDF（pdfrx）、打印、音频率先不引入；M0 不碰。

## 10.4 账号与合规排期

| 事项 | 前置 | 预计周期 | 何时启动 |
|---|---|---|---|
| Apple Developer 个人账号 | Apple ID、年费、身份验证 | 1–2 周 | M0 第 1 天 |
| 国内安卓渠道账号（华为/小米/OPPO/vivo/应用宝） | 个人身份/软著等 | 1–3 周/家 | M0 期间 |
| 软件著作权（软著） | 源码、说明书、个人身份 | 30–60 工作日（可加急） | M0 期间 |
| App 备案 | 主体、域名/服务器、App 信息 | 约 2–4 周 | 名称/域名定稿后 |
| 隐私政策/用户协议 | 权限与数据流清单 | 1 周 | M0 期间起草 |
| Windows 代码签名证书 | 个人/公司资质 | 1–2 周 | v1.0 前 |
| macOS 开发者 ID/公证 | Apple Developer | 随 Apple 账号 | v1.1 前 |

## 10.5 M0 任务顺序

1. `git init` + 目录/Flutter 工程 + lint/CI 骨架（FVM 可选）。
2. `packages/scoreflow_core`：布局/停靠点/滚动纯函数 + 05 的测试向量。
3. 应用壳：路由、主题 token、空页面、平台接口；Android/Windows/iOS 模拟器构建通过。
4. 导入管线 + 文件库 + 缩略图；20 张样本导入基准。
5. 虚拟卷 benchmark：20 页合成谱带；FPS/内存 overlay；Android/Windows 实测。
6. 输入 spike：HID 键盘；MIDI 设备（有则测）；记录结论。
7. 视觉方向：3 套主题 moodboard + 关键界面 mock。
8. 账号/备案/软著启动；确认可借设备型号。
9. 写 M0 报告：达标/未达标/风险/是否进入 MVP。

## 10.6 开工前检查

- [x] 确认本文件 10.1 无遗漏/异议。
- [x] `git init` 并建立基线（docs + prototype + Flutter 工程 + core 包）。
- [x] Flutter 3.50.3 安装（`.tooling/`，脚本可复现）；[x] Android SDK 36 / build-tools 36.0.0 安装，profile APK 可构建；[ ] Windows 桌面工具链、Xcode（借到 Mac 后）。
- [ ] 可借设备型号/系统版本确认（iPhone/iPad/Mac/Android 平板）——未完成。
- [ ] Apple Developer 与国内渠道账号开始申请——未完成。
- [x] 3 个视觉方向（M0 第 3–5 天）——已生成 `docs/design/*.png`，见 [12](../docs/12-theme-directions.md)。
- [x] 临时包名/显示名写入工程（`com.scoreflow.app` / 谱流 / ScoreFlow）；正式包名上架前再定。
