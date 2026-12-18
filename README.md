# FuckClip

适用于 **Rootless（Dopamine / palera1n 等）** 与 **RootHide（Dopamine-RootHide / Bootstrap）** 越狱环境的系统级 iOS 剪贴板读写防火墙插件，重点适配 **iOS 15 / iOS 16**，同时兼容 **iOS 14 ~ iOS 17+**。

## 核心特性

1. **系统级底层拦截（`pasted` 守护进程 + `SpringBoard` 弹窗）**
   - 直接在系统剪贴板守护进程 `pasted` 拦截 XPC 读写请求，不依赖向目标 App 注入 dylib。
   - **完美兼容 RootHide 屏蔽列表**：即使在 RootHide 中对微信、支付宝、抖音、淘宝、银行类 App 关闭了插件注入，依然可以完整拦截其剪贴板读取与写入。
   - **零主线程死锁**：`pasted` 钩子异步转发弹窗请求并释放 XPC 队列，弹窗在 `SpringBoard` 独立进程渲染；放行时通过线程局部变量恢复 `NSXPCConnection.currentConnection`，安全执行原实现。
   - **多版本自适应 Hook（iOS 14 / 15 / 16 / 17+）**：运行时动态发现 `PBClientToServerProtocol` 服务端类与方法签名（自动适配 iOS 15 与 iOS 16 新增的 `authenticationMessage:` 参数差异），结合 Objective-C Block ABI 签名解析 + `NSInvocation` 安全构造拦截回调，避免跨版本崩溃。

2. **读写分离 · 5 种权限状态**
   - 每个应用可**独立配置「读取权限 (Read)」与「写入权限 (Write)」**，支持：
     - **跟随默认**：沿用全局默认读取/写入策略
     - **询问**：触发弹窗，提供 `允许一次` / `拦截` / `始终允许` / `始终拦截` 四个按钮
     - **允许一次**：下次操作静默放行一次（含防刷屏合并窗口），随后自动恢复为「询问」
     - **拦截**：下次操作静默拦截一次（含防刷屏冷却窗口），随后自动恢复为「询问」
     - **始终允许**：始终静默放行
     - **始终拦截**：始终静默拦截（开启严格模式时可隐藏剪贴板存在性）

3. **优雅的 SpringBoard 原生风格弹窗**
   - 毛玻璃卡片、自动适配深浅色模式与多尺寸屏幕（支持 `UIWindowScene`）。
   - 显示真实 App 图标、应用名称、Bundle ID、读取/写入标签、数据类型与可选内容预览。
   - 内置超时自动拦截倒计时（默认 15 秒），防止长时间不操作导致前台 App 卡顿或 Watchdog 退出。
   - 并发请求自动合并 + 临时决策冷却窗口（默认 3 秒），单次粘贴触发多次 UIKit 子查询不会重复弹窗。
   - 支持锁屏自动拦截、安全模式自动降级 `CFUserNotification`。

4. **系统「设置」内完整管理界面（零第三方依赖）**
   - 无需安装 AltList / AppList / Cephei / RocketBootstrap。
   - 内置全机应用列表（支持按用户应用 / 已配置 / 系统应用 / 全部筛选及实时搜索）。
   - 内置剪贴板拦截日志（点击日志可直接跳转修改对应 App 规则）。
   - 内置 **「测试 SpringBoard 拦截弹窗」** 按钮，安装后一键验证弹窗效果；所有规则实时同步，无需注销。

---

## 目录结构

```text
FuckClip/
├── Makefile                  # Theos 聚合构建配置（支持 rootless / roothide）
├── control                   # Debian 打包元数据
├── layout/DEBIAN/postinst    # 安装后自动重启 pasted 使钩子立即生效
├── scripts/build.sh          # 一键打包脚本 (rootless / roothide / all)
├── Shared/                   # 三端共享配置存储（CFPreferences 沙盒安全通道）与 IPC 协议
│   ├── FCPaths.h
│   ├── FCTypes.h
│   ├── FCConfigStore.h/.m
│   └── FCIPCProtocol.h/.m
├── TweakDaemon/              # 仅注入 pasted（零 UIKit 依赖）
│   ├── FuckClipDaemon.plist
│   ├── FCPasteboardHeaders.h
│   ├── FCBlockHelper.h/.m
│   ├── FCDaemonIPC.h/.m
│   └── Tweak.xm
├── TweakSpringBoard/         # 仅注入 SpringBoard（原生 4 按钮弹窗与队列管理）
│   ├── FuckClipUI.plist
│   ├── FCSpringBoardHeaders.h
│   ├── FCPromptViewController.h/.m
│   ├── FCPromptManager.h/.m
│   └── Tweak.xm
└── Prefs/                    # 系统设置 PreferenceBundle
    ├── entry.plist
    ├── Resources/Info.plist & Root.plist
    ├── FCPreferencesHeaders.h
    ├── FCAppInfo.h/.m
    ├── FCRootListController.h/.m
    ├── FCAppListController.h/.m
    ├── FCAppDetailController.h/.m
    └── FCLogListController.h/.m
```

---

## 本机环境配置与构建指南（macOS）

### 1. 安装基础依赖

```bash
brew install ldid-procursus dpkg xz
```

> **代码签名与 arm64e ABI 说明**：请使用 **macOS + Xcode 12+**（Apple Clang）编译与打包，以确保生成新版 **arm64e ABI v2 (`0x80000002`, `caps=0x80`)** 与原生 `codesign` Ad-Hoc 签名（`CS_ADHOC`）。Linux 旧版 `clang-11` 工具链仅能生成旧版 arm64e ABI (`0x00000002`)，会被 Dopamine-RootHide 的 trustcache 收集逻辑跳过，导致 `dlopen` 报 `code signature invalid (errno=1)`。

> **Apple Silicon (M1/M2/M3/M4) 注意**：不要安装 Homebrew 的 `fakeroot`（否则打包时会出现 `libfakeroot.dylib` arm64/arm64e 架构冲突），Theos 直接使用 `dpkg-deb` / `dm.pl` 打包即可。

确认 Xcode 命令行工具路径指向完整 Xcode（避免仅指向 CommandLineTools 导致缺少 iPhoneOS SDK）：

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

### 2. 安装 Theos（同时支持 Rootless 与 RootHide）

推荐直接安装 **RootHide 兼容版 Theos**（它同时支持 `THEOS_PACKAGE_SCHEME=rootless` 与 `THEOS_PACKAGE_SCHEME=roothide`）：

```bash
# 安装 RootHide 兼容版 Theos
git clone --recursive https://github.com/roothide/theos.git ~/theos

# 下载包含私有框架头/TBD 的 iOS Patched SDK（推荐 iOS 15.6 / 16.5）
git clone https://github.com/theos/sdks.git /tmp/theos-sdks
cp -r /tmp/theos-sdks/iPhoneOS15.6.sdk ~/theos/sdks/
cp -r /tmp/theos-sdks/iPhoneOS16.5.sdk ~/theos/sdks/
rm -rf /tmp/theos-sdks
```

将环境变量写入 `~/.zshrc`：

```bash
echo 'export THEOS=~/theos' >> ~/.zshrc
source ~/.zshrc
```

> 若仅需构建 Rootless，也可以使用官方安装脚本：`bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"`。

### 3. 编译与打包 `.deb`

```bash
chmod +x scripts/build.sh layout/DEBIAN/postinst

# 同时构建 Rootless 与 RootHide 两个版本的 .deb
./scripts/build.sh all

# 或单独构建某一个架构：
./scripts/build.sh rootless
./scripts/build.sh roothide
```

构建完成后，`.deb` 安装包会输出在 `packages/` 目录中：
- `com.gainey.fuckclip_1.0.0_iphoneos-arm64.deb`（Rootless）
- `com.gainey.fuckclip_1.0.0_iphoneos-arm64e.deb`（RootHide）

### 4. 安装与验证

1. 通过 Sileo / Zebra（或 `dpkg -i`）安装对应越狱环境的 `.deb`，安装后点击 **重启 SpringBoard（注销）**：
   - **Rootless 越狱**（Dopamine / palera1n 等）：安装 `com.gainey.fuckclip_*_iphoneos-arm64.deb`
   - **RootHide 越狱**（Dopamine-RootHide / RootHide Bootstrap 等）：直接安装原生 RootHide 包 `com.gainey.fuckclip_*_iphoneos-arm64e.deb`（**请勿**将 Rootless 的 `arm64.deb` 交给 RootHide Patcher 转换安装；RootHide Bootstrap 用户请通过 Sileo 安装以触发签名信任）。
2. 打开系统 **设置 -> FuckClip**，点击 **「测试 SpringBoard 拦截弹窗」** 验证 4 按钮弹窗。
3. 在 **「应用单独配置」** 中搜索并自定义任意 App 的读写规则，或直接使用全局默认策略。

## 注意事项

- **iOS 16 原生弹窗**：系统自带的「允许粘贴」提示可能会与本插件叠加，可在设置中开启「允许后尝试跳过 iOS 16 原生弹窗」，或在系统设置中将对应 App 的「从其他 App 粘贴」设为「允许」，统一交由 FuckClip 精细管控。
- **系统关键进程保护**：插件内置豁免 `SpringBoard`、`pasted`、`Preferences`、`InputUI` 等关键系统进程，避免死锁或卡死。
