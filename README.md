# ⚔️ TokenBorn

**Your AI token usage, reborn as a pixel knight.**

[![MIT License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B_Universal-38bdf8?style=flat-square&logo=apple&logoColor=white)](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest)
[![Release v1.0.2](https://img.shields.io/badge/Release-v1.0.2-f5c65c?style=flat-square)](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest)
[![Local-First](https://img.shields.io/badge/100%25-Local--First-a855f7?style=flat-square)](#-privacy--local-first)
&nbsp;·&nbsp; [中文文档（算力骑士）](README_CN.md)

**[⬇️ Download TokenBorn v1.0.2 (.dmg · 4.9 MB)](https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/TokenBorn-v1.0.2-macOS.dmg)** &nbsp;·&nbsp; **[⭐ Star this repo if your knight deserves it](https://github.com/simonsong9955-pixel/TokenBorn)**

<sub>Other formats: <a href="https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/TokenBorn-v1.0.2-macOS.zip">ZIP (4.7 MB)</a> · <a href="https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/SHA256SUMS.txt">SHA-256</a> · <a href="https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.2">All release notes</a> &nbsp;|&nbsp; <a href="https://github.com/simonsong9955-pixel/TokenBorn/issues/new?template=install_help.yml">Can't install? Get help</a> · <a href="https://github.com/simonsong9955-pixel/TokenBorn/discussions">Show off your knight</a></sub>

<p align="center">
  <img src="docs/assets/demo.gif" alt="TokenBorn Lv.199 to Lv.200 Mythic Knight Evolution" width="600" />
</p>

TokenBorn sits in your **macOS menu bar**, monitors real-time token usage & remaining quotas across **Codex, Claude Code, Cursor, Antigravity, Gemini CLI, OpenCode, and Grok**, and turns your compute burn into **14 secret pixel knight evolutions (Lv.1 → Lv.1000)**.

---

## ✨ Key Features

- **14 Secret Evolution Tiers (Lv.1 → Lv.1000)** — 4-frame pixel breathing, idle poses, and full-screen milestone ceremonies.
- **Multi-Model Quota Monitor** — 5h & weekly remaining quotas, live reset countdowns, drag-to-reorder cards, and subscription expiry reminders.
- **3-Stage Posture Reset Alerts** — Floating top-right banners at `30m left`, `10m left`, and `100% Restored`.
- **Prestige Share Cards** — One-click Black-Gold Cyber posters for X, Instagram, TikTok, or PNG clipboard export.
- **5 Built-in Languages** — Auto-follows macOS locale (`English`, `简体中文`, `繁體中文`, `日本語`, `한국어`).

---

## 📸 Showcase

<p align="center">
  <img src="docs/assets/showcase.png" alt="TokenBorn Menu Bar Panel, Multi-Model Quotas, Prestige Card & 14-Tier Evolution Gallery" width="100%" />
</p>

---

## 📦 Installation

Requires **macOS 13+** (Apple Silicon & Intel Universal) and **Xcode Command Line Tools**.

1. **[Download `TokenBorn-v1.0.2-macOS.dmg` (4.9 MB)](https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/TokenBorn-v1.0.2-macOS.dmg)** *(or grab the [ZIP](https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/TokenBorn-v1.0.2-macOS.zip) / [SHA256SUMS.txt](https://github.com/simonsong9955-pixel/TokenBorn/releases/download/v1.0.2/SHA256SUMS.txt))*.
2. Open the DMG and drag `TokenBorn.app` into `/Applications`.
3. Launch `TokenBorn.app` — your pixel knight appears in the top menu bar.

### First launch

V1 is ad-hoc signed and not yet Apple notarized, so macOS will block the first launch — the full source code is open and auditable in this repository.

**Option A — System Settings (Recommended, no Terminal needed)**
1. Open `TokenBorn.app` once normally.
2. If macOS blocks it, open **System Settings → Privacy & Security**, scroll to the **Security** section, and click **Open Anyway** next to the TokenBorn message.
3. Enter your password (or Touch ID), then click **Open** to confirm.
4. *(macOS 13 / 14 shortcut: right-click `TokenBorn.app` → **Open**.)*

<details>
<summary><b>Option B — Terminal (for developers)</b></summary>

Clear the quarantine attribute once in Terminal:

```bash
xattr -cr /Applications/TokenBorn.app
```

</details>

TokenBorn uses macOS system `/usr/bin/python3` for local log parsing; if missing, run `xcode-select --install` once.

### First-launch troubleshooting

| Symptom | Likely cause | Next step |
|---|---|---|
| **Blocked by macOS** | V1 is ad-hoc signed and not yet Apple notarized | Follow **Option A** above (**System Settings → Privacy & Security → Open Anyway**) |
| **Panel is empty** | Privacy consent hasn't been accepted yet, or local scanning is paused | Click **Allow Local Monitoring** in the first-launch dialog, or unpause in **Settings → General** |
| **AI tool not detected** | No local usage log exists yet for that tool, or it isn't running | Run at least one prompt in that tool, then click **Refresh** in the panel |
| **Python 3 missing prompt** | macOS Xcode Command Line Tools (`/usr/bin/python3`) is not installed | Click Install if macOS prompts you, or run `xcode-select --install` once in Terminal |

Still stuck? **[Open an Install Help issue](https://github.com/simonsong9955-pixel/TokenBorn/issues/new?template=install_help.yml)** (with your macOS version & screenshot) — or **[show off your knight card](https://github.com/simonsong9955-pixel/TokenBorn/discussions)** once it's running!

---

## 🔒 Privacy & Local-First

- **Zero account, zero telemetry** — Never reads prompts, source code, browser cookies, or API keys; never uploads usage data.
- **Local-only reads** — Reads local usage metadata (`~/.codex`, `~/.claude`, `~/.gemini`, Cursor `state.vscdb`, OpenCode, Grok Bot cache) and running AI process names (`ps`) only after consent.
- **Only 2 transparent network requests**: GitHub Releases update check (`api.github.com`) and optional Google-signed `agy` CLI for Antigravity quotas.
- **Full control** — Pause scanning or wipe all local data in one click under **Settings → General**.

---

<details>
<summary><b>⚠️ Known Issues (V1)</b></summary>

- **Cross-tool token counting differs**: Underlying logs vary by tool (some include cache read/write tokens while others log input/output only).
- **Cost estimates only**: USD/CNY figures are estimated from local logs and do not represent official vendor billing.
- **Manual Grok entries**: Reflected in monthly/daily views and not added to cumulative historical EXP.
- **Intel Mac + Antigravity**: Auto-downloading `agy` supports Apple Silicon (`arm64`) only; Intel Mac users need to install `agy` manually before refreshing Antigravity quotas.

</details>

<details>
<summary><b>🛠️ Build from Source, Clean Uninstall & Localization</b></summary>

#### Build from Source
```bash
chmod +x build_release.sh
./build_release.sh 1.0.2
```
Maintenance & read-only diagnostics guide: [docs/MAINTENANCE.md](docs/MAINTENANCE.md).

#### Clean Uninstall
Open **Settings → General → Clear & Reset**, then quit and drag `TokenBorn.app` to the Trash.

#### Add a New Language
Add a locale entry to `TB_LANG_LIST` and `TB_I18N` in `Resources/i18n.js` and open a PR.

#### Trademarks
OpenAI, Codex, Anthropic, Claude, Google, Antigravity, Gemini, Cursor, Meta, xAI, Grok, and other third-party names/logos belong to their respective owners. TokenBorn is an independent open-source project under the [MIT License](LICENSE).

</details>

---

<p align="center">
  <b>⭐ <a href="https://github.com/simonsong9955-pixel/TokenBorn">Star this repo</a> if your knight deserves it!</b>
</p>
