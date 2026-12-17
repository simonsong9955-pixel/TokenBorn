# ⚔️ TokenBorn

**Your AI token usage, reborn as a pixel knight.**

[![MIT License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square)](LICENSE)
[![macOS 13+](https://img.shields.io/badge/macOS-13%2B_Universal-38bdf8?style=flat-square&logo=apple&logoColor=white)](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)
[![Release v1.0.0](https://img.shields.io/badge/Release-v1.0.0-f5c65c?style=flat-square)](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)
[![Local-First](https://img.shields.io/badge/100%25-Local--First-a855f7?style=flat-square)](#-privacy-network--data-disclosure)
&nbsp;·&nbsp; [中文文档（算力骑士）](README_CN.md)

**[⬇️ Download TokenBorn v1.0.0 for macOS](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0)** &nbsp;·&nbsp; **[⭐ Star this repo if your knight deserves it](https://github.com/simonsong9955-pixel/TokenBorn)**

<p align="center">
  <img src="docs/assets/hero.png" alt="TokenBorn Prestige Card" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/demo.gif" alt="TokenBorn Lv.199 to Lv.200 Mythic Knight Evolution" width="600" />
</p>

TokenBorn sits silently in your macOS menu bar, tracks real-time AI token consumption & remaining quotas across **Codex, Antigravity, Claude Code, Cursor, Gemini CLI, OpenCode, and Grok**, and lets you absorb that compute to evolve your pixel knight through **14 secret tiers (Lv.1 → Lv.1000)**.

---

## ✨ Key Features

- **14 Secret Evolution Tiers (Lv.1 → Lv.1000)**: True 4-frame pixel limb breathing, idle resting poses, and full-screen evolution ceremonies when crossing major milestones.
- **Real-Time Quota Monitoring**:
  - **Codex / Antigravity (Pro & Ultra auto-detection) / Claude Code / Cursor / Gemini CLI / OpenCode / Grok**
  - Collapsible 5h & weekly quota cards with live reset countdowns, drag-to-reorder, and subscription expiry tracking.
- **3-Stage Posture Reset Alerts**: Duolingo-style floating top-right banners — `30m left` (Amber · Resting), `10m left` (Emerald · Kneeling & Charging), and `100% Restored` (Mythic Purple-Gold · Awakened).
- **6-Tier Global Progression Curve**: `1 Token = 1 EXP` (`Lv.1–50: 1M`, `50–100: 2M`, `100–200: 5M`, `200–400: 15M`, `400–700: 40M`, `700+: 100M`). Fresh installs credit 50% of local history (40% starting level + 10% instant first-absorb gift).
- **Prestige Share Cards**: One-click 16:9 / 3:4 Black-Gold Cyber posters for X (Twitter), Instagram, TikTok, Facebook, Meta, and Universal PNG.
- **5 Built-in Languages**: Auto-follows macOS language (`English`, `简体中文`, `繁體中文`, `日本語`, `한국어`). Extensible via `Resources/i18n.js`.

---

## 📸 Screenshots

<p align="center">
  <img src="docs/assets/panel.png" alt="Menu Bar Panel" width="360" />
</p>

**Menu Bar Panel** — Real-time token consumption, monthly compute budget, cost estimates, and 7-day / 30-day usage trends right from your macOS menu bar.

<br/>

<p align="center">
  <img src="docs/assets/quota-cards.png" alt="Multi-Model Quota Cards" width="380" />
</p>

**Multi-Model Quota Cards** — Track 5-hour and weekly remaining quotas across Codex, Claude Code, Antigravity, and cycle status for Grok Bot with live reset timers.

<br/>

<p align="center">
  <img src="docs/assets/evolution-gallery.png" alt="14-Tier Evolution Gallery" width="360" />
</p>

**14-Tier Evolution Gallery** — Unlock and equip pixel knight forms from Lv.1 Novice to Lv.1000 Compute Creator, with silhouette previews of upcoming milestones.

---

## 📦 Installation

Requires **macOS 13+** (Apple Silicon & Intel Universal) and **Xcode Command Line Tools**.

1. Download **`TokenBorn-v1.0.0-macOS.zip`** (~4.7 MB) or **`.dmg`** (~4.9 MB) from [GitHub Releases](https://github.com/simonsong9955-pixel/TokenBorn/releases/tag/v1.0.0).
2. Drag `TokenBorn.app` into `/Applications`.
3. Launch `TokenBorn.app` — your pixel knight appears in the top menu bar.

### First launch

V1 is **ad-hoc signed** (not Apple notarized). If macOS Gatekeeper blocks the first launch, clear quarantine once in Terminal:

```bash
xattr -cr /Applications/TokenBorn.app
```

TokenBorn uses macOS system `/usr/bin/python3` for local log parsing; if prompted or missing, install Command Line Tools once with `xcode-select --install`.

---

## 🔒 Privacy, Network & Data Disclosure

- **Zero account & zero telemetry**: TokenBorn never asks for login, never uploads usage stats, and never reads conversation prompts, source code, browser cookies, or API keys.
- **Local-only data sources**: Reads local metadata/usage logs from installed AI tools (`~/.codex`, `~/.claude`, `~/.gemini`, Cursor `state.vscdb`, OpenCode, Grok Bot local cache) and checks running AI process names (`ps`).
- **Transparent network requests (only 2)**:
  1. **GitHub Releases check**: Queries `api.github.com` once on launch (only after privacy consent) to check if a newer version is available.
  2. **Optional Google `agy` CLI**: Only if you explicitly click to install Google's signed `agy` CLI for Antigravity quota sync.
- **Estimation note**: Token counts and USD/CNY estimates are calculated from local logs and are not official vendor billing.
- **Full user control**: Pause local scanning anytime or wipe all TokenBorn data in one click under **Settings → General**.

---

## ⚠️ Known Issues (V1)

- **Cross-tool token counting differs**: Underlying log formats vary by AI tool (e.g., some include cache read/write tokens while others log input/output only), so token totals are not strictly normalized across vendors.
- **Cost estimates only**: USD/CNY figures are estimated from local logs using fixed per-million rates and do not represent official vendor billing.
- **Manual Grok entries**: Manually added Grok token counts are reflected in monthly/daily views and are not added to cumulative historical EXP.
- **Intel Mac + Antigravity**: Auto-downloading Google's `agy` CLI currently supports Apple Silicon (`arm64`) only; Intel Mac users need to install `agy` manually before refreshing Antigravity quotas.

---

## 🧹 Clean Uninstall

1. Open **Settings → General → Clear & Reset** — removes `~/Library/Application Support/TokenBorn`, the login LaunchAgent plist, and `io.tokenborn.macos` preferences.
2. Quit TokenBorn and drag `TokenBorn.app` to the Trash.

---

## 🛠️ Build from Source

Requires macOS 13+ with Xcode Command Line Tools (`swiftc`, `lipo`, `/usr/bin/python3`). Default builds match the official release 1:1 (~4.9 MB).

```bash
chmod +x build_release.sh
# Reproducible Universal (arm64 + x86_64) ad-hoc build + DMG/ZIP
./build_release.sh 1.0.0

# Signed & Notarized release (with Apple Developer ID)
APPLE_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="your-notary-profile" \
GITHUB_REPO="simonsong9955-pixel/TokenBorn" \
./build_release.sh 1.0.0
```

Maintenance & read-only diagnostics guide: [docs/MAINTENANCE.md](docs/MAINTENANCE.md).

## 🌍 Add a New Language

Add a locale entry to `TB_LANG_LIST` and `TB_I18N` in `Resources/i18n.js` and open a PR!

## ™️ Trademarks

OpenAI, Codex, Anthropic, Claude, Google, Antigravity, Gemini, Cursor, Meta, Muse, xAI, Grok, and other third-party product names and logos are trademarks of their respective owners. TokenBorn is an independent open-source project and is not affiliated with or endorsed by any of them.

## 📄 License

[MIT](LICENSE)

---

<p align="center">
  <b>⭐ <a href="https://github.com/simonsong9955-pixel/TokenBorn">Star this repo</a> if your knight deserves it!</b>
</p>
