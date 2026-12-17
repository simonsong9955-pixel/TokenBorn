# ⚔️ TokenBorn 算力骑士

**macOS 菜单栏 AI Token 消耗与额度监控工具 —— 把你的 AI 编程算力消耗，变成常驻顶栏的像素进化骑士。**

[![MIT License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B_Universal-38bdf8?style=flat-square&logo=apple&logoColor=white)](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest)
[![Release v1.0.1](https://img.shields.io/badge/Release-v1.0.1-f5c65c?style=flat-square)](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest)
[![Local-First](https://img.shields.io/badge/100%25-%E7%BA%AF%E6%9C%AC%E5%9C%B0%E9%9B%B6%E4%B8%8A%E4%BC%A0-a855f7?style=flat-square)](#-隐私与纯本地运行)
&nbsp;·&nbsp; [English README](README.md)

**[⬇️ 下载 v1.0.1（算力骑士 · 4.7 MB）](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest)** &nbsp;·&nbsp; **[⭐ 觉得好玩，给骑士点个 star](https://github.com/simonsong9955-pixel/TokenBorn)**

<p align="center">
  <img src="docs/assets/demo.gif" alt="TokenBorn Lv.199 升 Lv.200 神话骑士进化动效" width="600" />
</p>

TokenBorn（算力骑士）常驻 **macOS 顶部菜单栏**，实时监测 **Codex、Claude Code、Cursor、Antigravity、Gemini CLI、OpenCode、Grok** 的算力消耗与剩余额度，点击「吸收能量」即可让像素骑士跨过 **14 个神秘进化形态（Lv.1 → Lv.1000）**。

---

## ✨ 核心特性

- **14 阶神秘进化形态（Lv.1 → Lv.1000）**：4 帧真实肢体呼吸、闲置歇息态与跨阶满屏进化特效。
- **多模型实时额度监控**：5 小时 / 周剩余额度、精确重置倒计时、长按拖拽排序与订阅到期提醒。
- **三段姿态刷新通知**：屏幕右上角无焦点浮层提醒（`30m` / `10m` / `100% 满血复活`）。
- **黑金赛博战报卡**：一键生成适配 X / Instagram / TikTok / PNG 的战报海报，支持复制与保存桌面。
- **5 语全球化**：开机自动跟随系统语言（简体中文 / 繁體中文 / English / 日本語 / 한국어）。

---

## 📸 界面总览（Showcase）

<p align="center">
  <img src="docs/assets/showcase.png" alt="TokenBorn 菜单栏面板、多模型额度卡、黑金战报卡与 14 阶进化图鉴" width="100%" />
</p>

---

## 📦 安装方式

系统要求：**macOS 13+**（Apple Silicon + Intel 通用包）与 **Xcode Command Line Tools**。

1. 前往 [GitHub Releases](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest) 下载 **`TokenBorn-v1.0.1-macOS.zip`**（约 4.7 MB）或 **`.dmg`**（约 4.9 MB）。
2. 将 `TokenBorn.app` 拖入 `/Applications`（应用程序）文件夹。
3. 双击打开 `TokenBorn.app`，像素骑士即出现在屏幕顶部菜单栏。

### 首次打开

当前 V1 为 **ad-hoc 自签名（尚未经 Apple 公证）**，如首次启动被 macOS Gatekeeper 拦截，在终端执行一次放行即可：

```bash
xattr -cr /Applications/TokenBorn.app
```

TokenBorn 依赖系统 `/usr/bin/python3` 解析本地日志；若本机尚未安装命令行工具，运行一次 `xcode-select --install` 即可。

---

## 🔒 隐私与纯本地运行

- **零账号、零遥测**：绝不读取对话正文、源代码、浏览器 Cookie 或 API 密钥，绝不上传使用记录。
- **本机只读**：仅在首次授权后读取本机已安装 AI 工具的用量日志（`~/.codex`、`~/.claude`、`~/.gemini`、Cursor `state.vscdb`、OpenCode、Grok Bot 缓存）与进程名（`ps`）。
- **全部网络请求仅 2 处**：GitHub Releases 版本检查（`api.github.com`）与可选的 Google 官方 `agy` CLI 额度同步。
- **随时可控**：可在 **设置 → 常规** 随时一键暂停统计或清空全部本地数据。

---

<details>
<summary><b>⚠️ 已知限制（Known Issues）</b></summary>

- **各工具 Token 口径不完全统一**：不同 AI 工具本地日志字段存在差异（部分含缓存读写，部分仅记输入/输出）。
- **费用仅为估算**：美元 / 人民币金额基于本机日志估算，不代表各平台官方账单。
- **手动 Grok 不计入累计**：手动录入的 Grok 用量仅计入当月 / 当日展示，不计入历史累计总 EXP。
- **Intel Mac 上的 Antigravity 额度**：自动下载仅支持 Apple Silicon（`arm64`），Intel Mac 用户需手动安装对应架构官方 `agy` CLI 后刷新。

</details>

<details>
<summary><b>🛠️ 源码构建、干净卸载与许可说明</b></summary>

#### 源码构建
```bash
chmod +x build_release.sh
./build_release.sh 1.0.1
```
检修与只读诊断手册：[docs/MAINTENANCE.md](docs/MAINTENANCE.md)。

#### 干净卸载
在菜单栏打开 **设置 → 常规 → 清空本地数据**，退出后将 `TokenBorn.app` 拖入废纸篓即可。

#### 商标与协议
OpenAI、Codex、Anthropic、Claude、Google、Antigravity、Gemini、Cursor、Meta、xAI、Grok 等名称与图标归各自权利人所有。TokenBorn 为独立开源项目，采用 [MIT](LICENSE) 协议。

</details>

---

<p align="center">
  <b>⭐ 觉得好玩，给骑士点个 <a href="https://github.com/simonsong9955-pixel/TokenBorn">Star</a>！</b>
</p>
