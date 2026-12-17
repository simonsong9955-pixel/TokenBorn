# ⚔️ TokenBorn

**Your AI token usage, reborn as a pixel knight.**

**100% Local-First** · **Zero Account** · **Zero Telemetry** · [中文](README_CN.md)

<p align="center">
  <a href="https://github.com/simonsong9955-pixel/TokenBorn/releases/latest">
    <img src="https://img.shields.io/badge/Download_v1.0.0_for_macOS-4.7_MB-f5c65c?style=for-the-badge&logo=apple&logoColor=111827" alt="Download v1.0.0 for macOS" />
  </a>
  &nbsp;
  <a href="https://github.com/simonsong9955-pixel/TokenBorn/stargazers">
    <img src="https://img.shields.io/badge/Like_it%3F-Give_it_a_%E2%AD%90_Star-7c3aed?style=for-the-badge&logo=github&logoColor=white" alt="Star TokenBorn" />
  </a>
</p>

<p align="center">
  <img src="docs/assets/hero.png" alt="TokenBorn Prestige Card" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/demo.gif" alt="TokenBorn Demo — Open Panel, Absorb Energy & Evolution" width="640" />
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

<table width="100%">
  <tr>
    <td align="center" valign="top" width="33%" style="padding: 12px;">
      <img src="docs/assets/panel.png" alt="Menu Bar Panel" width="220" />
      <br/><br/>
      <b>Menu Bar Panel</b><br/>
      <sub>Live token stats, monthly budget & 7d/30d trends</sub>
    </td>
    <td align="center" valign="top" width="34%" style="padding: 12px;">
      <br/><br/>
      <img src="docs/assets/quota-cards.png" alt="Real-Time Quota Cards" width="240" />
      <br/><br/>
      <b>Multi-Model Quota Cards</b><br/>
      <sub>5h & weekly remaining quotas with reset timers</sub>
    </td>
    <td align="center" valign="top" width="33%" style="padding: 12px;">
      <img src="docs/assets/evolution-gallery.png" alt="14-Tier Evolution Gallery" width="220" />
      <br/><br/>
      <b>14-Tier Evolution Gallery</b><br/>
      <sub>Unlock pixel knight forms from Lv.1 to Lv.1000</sub>
    </td>
  </tr>
</table>

---

## 🔒 Privacy, Network & Data Disclosure

- **Zero account & zero telemetry**: TokenBorn never asks for login, never uploads usage stats, and never reads conversation prompts, source code, browser cookies, or API keys.
- **Local-only data sources**: Reads local metadata/usage logs from installed AI tools (`~/.codex`, `~/.claude`, `~/.gemini`, Cursor `state.vscdb`, OpenCode, Grok Bot local cache) and checks running AI process names (`ps`).
- **Transparent network requests (only 2)**:
  1. **GitHub Releases check**: Queries `api.github.com` once on launch to check if a newer version is available.
  2. **Optional Google `agy` CLI**: Only if you explicitly click to install Google's signed `agy` CLI for Antigravity quota sync.
- **Estimation note**: Token counts and USD/CNY estimates are calculated from local logs and are not official vendor billing.
- **Full user control**: Pause local scanning anytime or wipe all TokenBorn data in one click under **Settings → General**.

---

## 🧹 Clean Uninstall

1. Open **Settings → General → Clear & Reset** — this automatically removes `~/Library/Application Support/TokenBorn`, the login LaunchAgent plist, and `io.tokenborn.macos` preferences.
2. Quit TokenBorn and drag `TokenBorn.app` to the Trash.

---

## 📦 Installation

1. Download **`TokenBorn-v1.0.0-macOS.zip`** (~4.7 MB) or **`.dmg`** (~4.9 MB) from [GitHub Releases](https://github.com/simonsong9955-pixel/TokenBorn/releases/latest).
2. Drag `TokenBorn.app` into `/Applications` and launch it — your pixel knight appears in the top menu bar!

> **First-launch note**: V1 is currently **ad-hoc signed** (not Apple notarized). If macOS Gatekeeper blocks the first launch, run once in Terminal:
> ```bash
> xattr -cr /Applications/TokenBorn.app
> ```
> Requires **macOS 13+** (Apple Silicon & Intel Universal) and **Xcode Command Line Tools** (uses system `/usr/bin/python3`; if missing, run `xcode-select --install`).

---

## ⚠️ Known Issues (V1)

- **Cross-tool token counting differs**: Underlying log formats vary by AI tool (e.g., some include cache read/write tokens while others log input/output only), so token totals are not strictly normalized across vendors.
- **Cost estimates only**: USD/CNY figures are estimated from local logs using fixed per-million rates and do not represent official vendor billing.
- **Manual Grok entries**: Manually added Grok token counts are reflected in monthly/daily views and are not added to cumulative historical EXP.
- **Intel Mac + Antigravity**: Auto-downloading Google's `agy` CLI currently supports Apple Silicon (`arm64`) only; Intel Mac users need to install `agy` manually before refreshing Antigravity quotas.

---

## 🛠️ Build & Release from Source

Requires macOS 13+ with Xcode Command Line Tools (`xcode-select --install`, providing `swiftc`, `lipo`, and `/usr/bin/python3`). Default builds use macOS system Python so every source build matches the official release 1:1 (~4.9 MB).

```bash
chmod +x build_release.sh
# Reproducible Universal (arm64 + x86_64) ad-hoc build + DMG/ZIP
./build_release.sh 1.0.0

# Optional: embed a standalone Python runtime (e.g. from astral-sh/python-build-standalone)
EMBED_PYTHON_DIR="/path/to/python-build-standalone" ./build_release.sh 1.0.0

# Signed & Notarized release (with Apple Developer ID)
APPLE_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="your-notary-profile" \
GITHUB_REPO="simonsong9955-pixel/TokenBorn" \
./build_release.sh 1.0.0
```

## 🌍 Add a New Language

Simply add a locale entry to `TB_LANG_LIST` and `TB_I18N` in `Resources/i18n.js` and open a PR!

## ™️ Trademarks

OpenAI, Codex, Anthropic, Claude, Google, Antigravity, Gemini, Cursor, Meta, Muse, xAI, Grok, and other third-party product names and logos are trademarks of their respective owners. TokenBorn is an independent open-source project and is not affiliated with or endorsed by any of them.

## 📄 License

[MIT](LICENSE)

---

<p align="center">
  If TokenBorn makes burning AI tokens a little more fun, consider giving it a <a href="https://github.com/simonsong9955-pixel/TokenBorn"><b>⭐ Star on GitHub</b></a>!
</p>
