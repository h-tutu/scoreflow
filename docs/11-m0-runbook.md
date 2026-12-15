# 11 · M0 运行手册与记录

> 目的：在 Android 手机和 Windows 上跑通 M0 基准，记录可复现的帧率/内存/导入耗时，作为 go/no-go 依据。
> 开发主机当前只具备 Flutter + Dart；Android SDK、Windows 构建、iOS 构建需在对应机器/设备上完成。

## 11.1 本机检查

```sh
./tool/check.sh
```

应通过：

- `scoreflow_core`：`dart analyze` + `dart test`（23 项）
- `app`：`flutter analyze` + `flutter test`（2 项）

当前开发主机（Linux）缺少 Android SDK、clang/CMake/Ninja/GTK dev，因此不能直接构建 Android/Windows；不要在 Linux 上宣称移动端性能通过。

## 11.2 Android 手机

前置：

- 安装 Android SDK（platform-tools + 一台 Android 10+ 手机，开启 USB 调试）
- `adb devices` 能看到设备

```sh
cd app
../tool/dev.sh flutter pub get
../tool/dev.sh flutter run -d <android-device-id> --profile
```

操作：

1. 打开「20 页基准」。
2. 播放 60 秒，记录 FPS（稳定段取中位数/最低值）、RSS 峰值、是否白屏；点右上角「复制基准报告」可直接拿到文本汇总。
3. 快速拖动/暂停/继续/改速，观察是否掉页、卡死。
4. 返回首页，打开「导入管线」，选 20 张 1080×1527 图片，记录总耗时和单页尺寸。
5. 返回首页，打开「MIDI 设备 spike」：插 USB MIDI 踏板，刷新/连接/踩键，确认能收到消息。
6. 截图保存到 `docs/assets/m0/`（可选）。

可辅助采集：

```sh
adb shell dumpsys meminfo com.scoreflow.app | head -40
adb logcat -s flutter
```

## 11.3 Windows

前置：

- Windows 10 22H2/11
- Visual Studio 2022（Desktop development with C++）+ Flutter SDK

```powershell
cd app
flutter pub get
flutter run -d windows --profile
```

操作同 Android；另记录：

- 窗口缩放/最大化/高 DPI 下是否重排、无白屏
- 20 页滚动 FPS、RSS
- 文件选择器/导入管线
- 安装包构建（`flutter build windows --release`）与启动

## 11.4 iOS / iPad / macOS（借到设备后）

```sh
cd app
flutter pub get
flutter run -d <device-id> --profile
```

- iPhone/iPad：20 页基准、导入、切后台/锁屏恢复、HID 键盘；MIDI 有设备时再测。
- iPad 是演奏主设备，优先补 120Hz 机型（Pro/Air）。
- macOS：`flutter build macos`，窗口/文件/打印/公证链路。

## 11.5 记录表

| 设备 | 系统 | 场景 | 最低 FPS | 稳定 FPS | RSS 峰值 | 导入 20 张 | 结论 |
|---|---|---|---|---|---|---|---|
| Android 手机（型号待填） | Android ? | 20 页滚动 60s | | | | | |
| Windows（型号待填） | Windows 10 22H2/11 | 20 页滚动 60s | | | | | |
| iPhone（借） | iOS ? | 20 页滚动 60s | | | | | |
| iPad（借） | iPadOS ? | 20 页滚动 60s | | | | | |
| Mac（借） | macOS ? | 20 页滚动 60s | | | | | |

## 11.6 go / no-go

以下全部通过才进入 M1：

- [ ] 20 页不生成整图，移动端/桌面端均无白屏
- [ ] Android 中端机 ≥ 55fps；Windows ≥ 55fps
- [ ] Android RSS < 350MB；Windows < 500MB
- [ ] 导入 20 张 < 5s（中端机）
- [ ] HID 键盘 PageDown 连按 10 次不丢页
- [ ] 有 MIDI 设备时能连接/断线重连
- [x] Android profile APK 可构建；[ ] Windows 包可构建
- [x] 3 个主题方向已出 mock（见 12）

未通过项：记录设备、场景、复现步骤，回到 07 的 D0 重评。


## 11.7 当前状态（2026-12-15）

已完成：

- Flutter 3.50.3 SDK 安装到 `.tooling/`，提供 `tool/bootstrap-flutter.sh` / `tool/dev.sh` / `tool/check.sh`
- Flutter 工程：iOS / Android / Windows / macOS runner，临时包名 `com.scoreflow.app`，最低版本已写入（iOS 16 / Android 29 / macOS 13）
- `packages/scoreflow_core`：布局、停靠点、滚动引擎、翻页引擎、PCHIP 锚点，23 项测试通过
- App M0 壳：首页、20 页合成虚拟卷基准（FPS/RSS/进度 overlay）、导入管线（选图/解码/哈希/原图+缩略图）、MIDI spike（设备发现/连接/消息日志）
- `flutter analyze` / `flutter test` 通过
- Android SDK 36 / build-tools 36.0.0 已安装；`app-profile.apk`（arm64，约 36.7MB，含 MIDI spike + 基准报告）构建成功，复制到 `dist/scoreflow-m0-profile-arm64.apk`

未完成 / 受环境阻塞：

- 开发主机是 Linux：Android SDK 36 已装，可构建 APK；缺 Windows/Visual Studio 工具链，不能构建 Windows 包；缺 clang/CMake/Ninja/GTK dev，不能构建 Linux 桌面
- 尚未在 Android 手机 / Windows 上跑真实基准（当前无连接设备）；iOS/iPad/Mac 设备需借用
- MIDI 代码已集成，但还没有 USB MIDI 踏板实测

下一步：

1. 把 `dist/scoreflow-m0-profile-arm64.apk` 装到 Android 手机，按 11.2 跑基准（或 `./tool/install-apk.sh`）
2. 把真实帧率/内存/导入耗时填进 11.5 并给出 go/no-go
3. 从 [12-theme-directions.md](12-theme-directions.md) 选视觉方向，进入 M1 设计系统
