# 13 · M0 技术验证报告（进行中）

> 日期：2026-12-15  
> 结论：**代码路径已打通，设备指标未采集，暂不判定 go。**  
> 设备运行步骤见 [11-m0-runbook.md](11-m0-runbook.md)。

## 13.1 范围与状态

| 项 | 状态 | 证据 |
|---|---|---|
| Flutter 工程骨架 | ✅ | `app/`，iOS/Android/Windows/macOS runner；Android profile APK 构建成功 |
| 纯 Dart 核心 | ✅ | `packages/scoreflow_core`：布局/停靠点/滚动/翻页/PCHIP；25 测试通过 |
| 20 页虚拟卷基准 | ✅ 代码 / ⏳ 真机 | 合成版式、FPS/RSS/进度 overlay、键盘控制；见 `benchmark_page.dart` |
| 导入管线 | ✅ 代码 / ⏳ 真机 | 选图、解码、SHA-256、原图+缩略图落盘；见 `import_service.dart` |
| HID 键盘 | ✅ 代码 / ⏳ 真机 | 硬件键盘 PageUp/PageDown/空格；Android profile APK 可装 |
| MIDI spike | ✅ 代码 / ⏳ 设备 | `flutter_midi_command`，设备发现/连接/断开/消息日志；见 `midi_spike_page.dart` |
| Windows 冒烟 | ❌ 未验证 | 开发主机是 Linux，缺 Windows/Visual Studio 工具链 |
| 3 个视觉方向 | ✅ | 深色舞台 / 纸感练习 / 中性工具；见 [12-theme-directions.md](12-theme-directions.md) |
| go/no-go | ⏳ 待设备数据 | 需 Android/Windows 真机数据 + iOS/iPad 补测 |

## 13.2 界面证据

手机尺寸（390×844）由真实 Flutter 组件渲染，不是网页原型：

| 首页 | 20 页基准 | 导入管线 |
|---|---|---|
| ![首页](screenshots/m0/home.png) | ![基准](screenshots/m0/benchmark.png) | ![导入](screenshots/m0/import.png) |

> 基准页的 0.0 fps 是渲染截图时的静态帧，不代表设备性能；真机数据见 13.3。
> 生成脚本：`app/tool/app_screens_test.dart`。

## 13.3 已验证

- `./tool/check.sh`：core `dart analyze` + 25 测试；app `flutter analyze` + 2 widget 测试；全部通过。
- Android profile APK：`dist/scoreflow-m0-profile-arm64.apk`（约 36.7MB，含 MIDI spike + 基准报告）。
- `aapt dump badging`：包名 `com.scoreflow.app`，versionName `0.1.0`，minSdk 29，targetSdk 36，label「谱流」。
- 视觉方向由真实 Flutter 组件渲染为 1200×820 PNG（`docs/design/*.png`），可复现。

## 13.4 待采集

| 设备 | 场景 | 最低 FPS | 稳定 FPS | RSS 峰值 | 导入 20 张 | MIDI/HID | 结论 |
|---|---|---|---|---|---|---|---|
| Android 手机（型号待填） | 20 页滚动 60s | | | | | | |
| Windows（型号待填） | 20 页滚动 60s | | | | | | |
| iPhone（借） | 20 页滚动 60s | | | | | | |
| iPad（借） | 20 页滚动 60s | | | | | | |
| Mac（借） | 20 页滚动 60s | | | | | | |

## 13.5 风险/边界

- **没有 Android 设备连接**：APK 已出，但 FPS/内存/白屏未验证；不能宣称 M0 通过。
- **Windows 未构建**：Linux 主机无法验证 Windows 包；需 Windows 10 22H2/11 + VS 2022。
- **iOS/iPad/Mac 未验证**：设备需借用；不能只凭模拟器宣称通过。
- **性能代表性**：M0 基准是合成版式，验证布局/绘制/滚动；真实图片解码和内存要等导入管线在设备上跑。
- **本机模拟器不可用**：`/dev/kvm` 无当前用户权限，Android 模拟器只能软件模式且启动失败；不把模拟器数据当性能证据。
- **MIDI 设备未测**：代码/插件已集成，需要 USB MIDI 踏板或键盘实测连接/断线。

## 13.6 下一步

1. 安装 `dist/scoreflow-m0-profile-arm64.apk`，按 11 跑 Android 基准/导入/MIDI。
2. 在 Windows 10 22H2/11 + VS 2022 上 `flutter build windows --profile`，跑同一基准。
3. 借到 iPhone/iPad/Mac 后补 iOS/iPadOS/macOS。
4. 采集完数据后更新本报告，给出 **go / no-go**；未通过则按 07-D0 重评。

> 2026-12-15 补充：新增 [曲目/曲谱版本模型](14-song-score-model.md)，MVP 估算增加约 2 人日；M0 验证范围不变。
