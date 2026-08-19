# 架构说明：为什么鲸鱼娘小组件能"点按钮跑脚本"

## 问题

Android 安全模型下：
1. 桌面小组件（RemoteViews）**无法执行任意命令**——只能触发 Intent。
2. Termux 的 `TermuxService` **不导出**（`exported=false`）——非共享 UID 的应用无法启动它。
3. 跨应用 `com.termux.RUN_COMMAND` 通道在部分 Termux beta 上不可靠（allow-external-apps 读取缺陷）。

## 方案：委托执行 + Token 配对

```
┌─────────────────────────┐      ┌──────────────────────────────┐
│  鲸鱼娘小组件 (独立App)   │      │  原版 Termux:Widget (执行后端) │
│  com.whale.dsh          │      │  com.termux.widget           │
│  · 自有签名/独立UID       │      │  · 与 Termux 共享 UID         │
│  · 玻璃皮肤/状态显示      │      │  · 官方 F-Droid 构建(保留安装) │
└───────────┬─────────────┘      └──────────────┬───────────────┘
            │ 1. 点击按钮 → PendingIntent.getBroadcast   │
            ▼                                        │
    ┌───────────────┐  2. startActivity + Token 校验   │
    │ 自家 Receiver  │ ──────────────────────────────► │
    │ · Toast 反馈   │                                 │
    │ · 转发执行     │  3. 校验通过 → TermuxService     │
    └───────────────┘              │ (共享 UID, 可启动) │
                                   ▼                    │
                          bash ~/.shortcuts/xxx.sh     │
                                   │                    │
┌─────────────────────────────┐   │                    │
│ 守护进程 (Termux, 每30s)      │ ◄─┘                    │
│ · 检查 dsh 存活 → 自动拉起     │                        │
│ · 广播状态 → 小组件头部刷新    │────────────────────────►
└─────────────────────────────┘  4. dsh_status 广播
```

## 关键点

1. **Token 配对**：`scripts/setup-token.sh` 生成随机 Token，写入原版 App 的
   `shared_prefs/com.termux.widget_preferences.xml`（键 `token`），并注入到本工程的 smali。
   执行时原版 App 校验 `com.termux.shortcut.token` extra 与 prefs 一致才放行。
   → Token 是设备级密钥，**永不入库**（构建时注入）。

2. **执行 Intent**：`termux-service://execute/<脚本路径>` + 组件 `com.termux/.app.TermuxService`
   （路径必须在 `~/.shortcuts/` 下）。

3. **激活页（必须）**：新装 App 处于 Android "stopped state"，广播/组件回调被系统静默丢弃，
   直到用户打开过一次 App。因此工程包含 `WhaleActivity` 激活页。

4. **状态推送**：守护进程每 30s `am broadcast --es dsh_status running/stopped` →
   小组件 Receiver → `AppWidgetManager.updateAppWidget` 刷新头部文本。
   停止操作先推送状态再停止守护（守护死后无人推送，最后状态必须正确）。

## 脚本约定

| 脚本 | 位置 | 说明 |
|---|---|---|
| 启动/停止/重启/守护/备份 | `~/.shortcuts/` | 小组件按钮对应的执行脚本 |
| watchdog.sh | `~/dsh/` | 守护：30s 检查 + 自动拉起 + 状态推送 |
| stop.flag | `~/dsh/storage/` | 用户主动停止标记（守护静默） |
