# 🐳 dsh-whale-widget

> 为 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) (dsh) Android/Termux 用户打造的**鲸鱼娘主题桌面小组件**：柔光玻璃外观、一键启停、实时运行状态。
> A cute whale-girl themed home-screen widget for **DeepSeek Harness on Android/Termux**: glassmorphism skin, one-tap start/stop, live status.

> 使用体验沉淀见姊妹仓库：[termux-dev-skills](https://github.com/forever-fade/termux-dev-skills)（MIUI 小组件开发避坑手册）

---

<details open>
<summary><b>🇨🇳 中文说明</b></summary>

## 这是什么

在 Android 桌面上放一只可爱的鲸鱼娘，五个玻璃按钮一键管理 dsh：

- 🚀 启动 · 🔄 重启 · 🛡️ 守护 · 💾 备份 · ⏹ 停止
- 头部**实时状态**：`● 运行中` / `○ 停止`（守护进程每 30 秒推送）
- 柔光玻璃拟态外观 + 按压动效 + 点击 Toast 反馈
- 点按钮**不需要先打开 Termux**，无需 root

## 特性

| 特性 | 说明 |
|---|---|
| 玻璃拟态皮肤 | 渐变圆角背景、深蓝玻璃头栏、悬浮按钮 |
| 实时状态 | 头部显示 dsh 运行状态，守护进程推送刷新 |
| 一键管理 | 启/停/重启/守护/备份，均带 Toast 反馈 |
| 免终端操作 | 小组件点击直达 Termux 执行通道 |
| 自愈能力 | 守护进程：dsh 挂掉 30 秒内自动拉起 |

## 环境要求

- Android 11+（MIUI/HyperOS 实测；其他 ROM 应兼容）
- [Termux](https://f-droid.org/en/packages/com.termux/)（F-Droid 版）
- 已安装 dsh（`npm i -g @deepseek-ai/dsh`）
- **官方 Termux:Widget 插件**（F-Droid 安装，作为执行后端，勿卸载）

## 工作原理（30 秒版）

```
鲸鱼娘小组件(独立App)
  │ 点击按钮 → 广播 → 自家 Receiver（弹 Toast）
  │ → 带 Token 启动原版 Termux:Widget 的快捷执行 Activity
  ▼
Termux:Widget(共享UID) → TermuxService → bash 脚本
  ▲
守护进程每 30s 广播 dsh 状态 → 小组件头部刷新
```
详细架构见 [`docs/architecture.md`](docs/architecture.md)。

## 安装（4 步）

> 需要 Android 构建工具链：`pkg install -y apktool android-tools openjdk-21`，
> 以及 [uber-apk-signer](https://github.com/patrickfav/uber-apk-signer/releases)（放到 `$HOME/apkwork/`）。

```bash
# 1. 克隆并配对（生成设备 Token 并注入）
git clone https://github.com/forever-fade/dsh-whale-widget.git
cd dsh-whale-widget
bash scripts/setup-token.sh

# 2. 构建 APK
bash scripts/build.sh          # 输出 dsh-whale-widget.apk

# 3. 安装 + 激活
#    安装 APK 后，打开一次 "🐳dsh" App（激活页）——解除系统"停止状态"，否则小组件不会工作！

# 4. 添加小组件
#    长按桌面 → 添加小部件 → 🐳dsh → 拖到桌面（可调整大小）
```

## 自定义

- **换图标**：替换 `app/res/drawable/whale.png`（注意版权，建议用自有/授权素材）
- **改配色**：`app/res/drawable/widget_bg.xml` / `btn_bg.xml` / `header_bg.xml`
- **改按钮**：`app/res/layout/whale_widget.xml` 与 `app/smali/.../DshWhaleReceiver.smali` 中的脚本路径

## 常见问题

- **按钮点了没反应**：① 打开过激活页了吗？② 原版 Termux:Widget 还在吗？③ 重装后需移除小组件重新添加
- **状态不刷新**：守护进程是否运行（点"🛡️守护"）？停止操作会先推状态再停守护，这是设计
- **安装报"不兼容"**：构建产物 resources.arsc 未对齐——用 `scripts/build.sh` 重建
- 更多避坑经验：见 [termux-dev-skills](https://github.com/forever-fade/termux-dev-skills)

## License

MIT

</details>

---

<details>
<summary><b>🇬🇧 English</b></summary>

## What is this

A cute whale-girl widget for managing [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) (dsh) on Android/Termux, right from your home screen:

- 🚀 Start · 🔄 Restart · 🛡️ Guard · 💾 Backup · ⏹ Stop
- **Live status** in the header: `● running` / `○ stopped` (pushed by the watchdog every 30s)
- Glassmorphism skin, press feedback, toast on every action
- No need to open Termux first, no root required

## Requirements

- Android 11+ (tested on MIUI/HyperOS)
- [Termux](https://f-droid.org/en/packages/com.termux/) (F-Droid build) with dsh installed
- Official **Termux:Widget** plugin (F-Droid) — it is the execution backend, keep it installed

## How it works (TL;DR)

```
Whale widget (standalone app)
  └ tap → broadcast → own Receiver (toast)
      → launch Termux:Widget's shortcut-execute activity with a paired token
          → TermuxService (shared UID) → bash script
Watchdog pushes dsh status every 30s → widget header refresh
```

## Install

```bash
git clone https://github.com/forever-fade/dsh-whale-widget.git
cd dsh-whale-widget
bash scripts/setup-token.sh   # generate & pair device token
bash scripts/build.sh         # build APK (needs apktool/aapt2/openjdk + uber-apk-signer)
```
Install the APK, **open the "🐳dsh" app once** (activation page — clears Android's "stopped" state, otherwise the widget never updates), then add the widget from the home screen.

## License

MIT

</details>
