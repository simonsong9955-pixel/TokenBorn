# ⚔️ TokenBorn 算力骑士

**macOS 菜单栏 AI Token 消耗与额度监控工具 —— 把你的 AI 编程算力消耗，变成常驻顶栏的像素进化骑士。**

[![MIT License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B_Universal-38bdf8?style=flat-square&logo=apple&logoColor=white)](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)
[![Release v1.0.0](https://img.shields.io/badge/Release-v1.0.0-f5c65c?style=flat-square)](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)
[![Local-First](https://img.shields.io/badge/100%25-%E7%BA%AF%E6%9C%AC%E5%9C%B0%E9%9B%B6%E4%B8%8A%E4%BC%A0-a855f7?style=flat-square)](#-隐私网络与数据透明说明)
&nbsp;·&nbsp; [English README](README.md)

**[⬇️ 下载 v1.0.0（算力骑士）](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)** &nbsp;·&nbsp; **[⭐ 觉得好玩，给骑士点个 star](https://github.com/simonsong9955-pixel/TokenBorn)**

<p align="center">
  <img src="docs/assets/hero.png" alt="TokenBorn 算力骑士黑金战报卡" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/demo.gif" alt="TokenBorn Lv.199 升 Lv.200 神话骑士进化动效" width="600" />
</p>

TokenBorn（算力骑士）是一款轻量级 macOS 菜单栏 AI 用量监控与游戏化进化工具，实时监测 **Codex、Antigravity、Claude Code、Cursor、Gemini CLI、OpenCode、Grok** 等 AI 编程工具的 Token 消耗、费用估算与剩余额度，点击「吸收能量」即可让像素骑士跨过 **14 个神秘进化形态（Lv.1 → Lv.1000）**。

---

## ✨ 核心特性

- **14 阶神秘进化形态（Lv.1 → Lv.1000）**：4 帧真实肢体呼吸、闲置歇息态，以及跨阶专属满屏动作进化特效。
- **多模型实时额度监测**：
  - 支持 **Antigravity（自动识别 Pro / Ultra）**、**Codex**、**Claude Code / Desktop**、**Cursor**、**Gemini CLI**、**OpenCode**、**Grok**；
  - 5 小时 / 周额度折叠卡片、精确重置倒计时、长按丝滑拖拽排序、订阅到期日提醒。
- **三段姿态刷新特效通知**：屏幕右上角无焦点浮动滑入 —— `还剩 30 分钟`（琥珀黄·躺地休整）→ `还剩 10 分钟`（翡翠绿·跪地蓄力）→ `100% 满血复活`（史诗紫金·站立觉醒）。
- **全球 6 段境界升级曲线**：始终 `1 Token = 1 EXP`（`Lv.1–50: 1M`、`50–100: 2M`、`100–200: 5M`、`200–400: 15M`、`400–700: 40M`、`700+: 100M`）；首次安装自动折算本机历史 50%（40% 初始等级 + 10% 首日手动吸收礼包）。
- **黑金赛博社媒战报卡**：一键生成适配 X (Twitter)、Instagram、TikTok、Facebook、Meta 及通用 16:9 横图，支持直接复制到剪贴板、保存桌面与一键发帖。
- **5 语全球化**：开机自动跟随 macOS 系统语言（简体中文 / 繁體中文 / English / 日本語 / 한국어），独立字典 `Resources/i18n.js` 方便扩展新语种。

---

## 📸 界面预览（Screenshots）

<p align="center">
  <img src="docs/assets/panel.png" alt="菜单栏主面板" width="360" />
</p>

**菜单栏实时面板** — 常驻顶栏随时展开，查看实时算力消耗、月度预算、费用估算与 7 天 / 30 天趋势图。

<br/>

<p align="center">
  <img src="docs/assets/quota-cards.png" alt="多模型额度卡片" width="380" />
</p>

**多模型实时额度卡** — 统一追踪 Codex、Claude Code、Antigravity 的 5 小时与周剩余额度及重置倒计时，并展示 Grok Bot 当前周期进度。

<br/>

<p align="center">
  <img src="docs/assets/evolution-gallery.png" alt="14阶进化图鉴" width="360" />
</p>

**14 阶进化图鉴** — 从 Lv.1 初生冒险者一路解锁到 Lv.1000 算力创世神，支持自由切换已解锁外观并预览下一阶剪影。

---

## 📦 安装方式

系统要求：**macOS 13+**（Apple Silicon + Intel 通用包）与 **Xcode Command Line Tools**。

1. 前往 [GitHub Releases](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0) 下载 **`TokenBorn-v1.0.0-macOS.zip`**（约 4.7 MB）或 **`.dmg`**（约 4.9 MB）。
2. 将 `TokenBorn.app` 拖入 `/Applications`（应用程序）文件夹。
3. 双击打开 `TokenBorn.app`，像素骑士即出现在屏幕顶部菜单栏。

### 首次打开

当前 V1 为 **ad-hoc 自签名（尚未经 Apple 公证）**，如首次启动被 macOS Gatekeeper 拦截，在终端执行一次放行即可：

```bash
xattr -cr /Applications/TokenBorn.app
```

TokenBorn 依赖系统 `/usr/bin/python3` 解析本地日志；若本机尚未安装命令行工具，运行一次 `xcode-select --install` 即可。

---

## 🔒 隐私、网络与数据透明说明

- **零账号、零遥测**：无需注册登录，绝不上传你的使用记录，绝不读取对话正文、源代码、浏览器 Cookie 或 API 密钥。
- **本机读取范围**：仅在首次授权后只读本机已安装 AI 工具的本地用量日志/元数据（`~/.codex`、`~/.claude`、`~/.gemini`、Cursor `state.vscdb`、OpenCode、Grok Bot 本地缓存）与运行中的 AI 进程名（`ps`）。
- **全部网络请求透明披露（仅 2 处）**：
  1. **GitHub Releases 版本检查**：同意隐私授权后启动时向 `api.github.com` 查询是否有新版本。
  2. **可选 Google 官方 `agy` 额度同步**：仅在用户手动确认下载 Google 官方签名的 `agy` CLI 后启用。
- **口径说明**：Token 统计与美元/人民币估值基于本机日志估算，不代表各平台官方账单。
- **随时可控**：可在 **设置 → 常规** 随时一键「暂停本地统计」或「清空本地数据」。

---

## ⚠️ 已知限制（Known Issues）

- **各工具 Token 口径不完全统一**：不同 AI 工具本地日志记录字段存在差异（例如部分工具含缓存读写 Token，部分仅记输入/输出），不同平台间的数值并非严格同口径。
- **费用仅为估算**：美元 / 人民币金额基于本机日志与预设单价估算，不代表各平台官方账单。
- **手动 Grok 不计入累计**：手动录入的 Grok 用量仅计入当月 / 当日统计展示，不计入历史累计总经验（EXP）。
- **Intel Mac 上的 Antigravity 额度**：内置自动下载仅支持 Apple Silicon（`arm64`），Intel Mac 用户需先手动安装对应架构的官方 `agy` CLI 后再点刷新。

---

## 🧹 干净卸载

1. 在菜单栏打开 **设置 → 常规 → 清空本地数据** —— 自动清除 `~/Library/Application Support/TokenBorn`、开机自启 `LaunchAgent` 以及 `io.tokenborn.macos` 偏好设置。
2. 退出 TokenBorn 并将 `TokenBorn.app` 拖入废纸篓即可，零残留。

---

## 🛠️ 源码构建与打包

需要 macOS 13+ 及 Xcode Command Line Tools（`swiftc`、`lipo`、系统 `/usr/bin/python3`）。默认构建产物与官方发布包完全一致（约 4.9 MB）。

```bash
chmod +x build_release.sh
# 本地可复现构建 Universal（arm64 + x86_64）+ 生成 .dmg 与 .zip
./build_release.sh 1.0.0

# 使用 Apple Developer ID 正式签名并公证
APPLE_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="your-notary-profile" \
GITHUB_REPO="simonsong9955-pixel/TokenBorn" \
./build_release.sh 1.0.0
```

检修与只读诊断手册：[docs/MAINTENANCE.md](docs/MAINTENANCE.md)。

## ™️ 第三方商标声明

OpenAI、Codex、Anthropic、Claude、Google、Antigravity、Gemini、Cursor、Meta、Muse、xAI、Grok 及其他第三方产品名称与图标均归各自权利人所有。TokenBorn 为独立开源项目，与上述厂商无官方关联或背书。

## 📄 开源协议

[MIT](LICENSE)

---

<p align="center">
  <b>⭐ 觉得好玩，给骑士点个 <a href="https://github.com/simonsong9955-pixel/TokenBorn">Star</a>！</b>
</p>
