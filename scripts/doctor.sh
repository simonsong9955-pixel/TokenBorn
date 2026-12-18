#!/usr/bin/env bash
# TokenBorn 只读诊断脚本（严禁执行 killall、rm、修改 plist 或任何写操作）
set -u

PASS=0
WARN=0
FAIL=0

ok()   { PASS=$((PASS+1)); printf "[PASS] %s — %s\n" "$1" "$2"; }
warn() { WARN=$((WARN+1)); printf "[WARN] %s — %s\n" "$1" "$2"; [ -n "${3:-}" ] && printf "       建议命令: %s\n" "$3"; }
fail() { FAIL=$((FAIL+1)); printf "[FAIL] %s — %s\n" "$1" "$2"; [ -n "${3:-}" ] && printf "       建议命令: %s\n" "$3"; }

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APP_SUPPORT="$HOME/Library/Application Support/TokenBorn"
PLIST="$HOME/Library/LaunchAgents/gg.tokenborn.agent.plist"

echo "========================================"
echo " TokenBorn 只读健康诊断 (Read-Only)"
echo "========================================"

# 1. 进程检查
HOST_PROCS="$(ps -Ao pid,comm | grep -E '/TokenBorn$' | grep -v grep || true)"
HOST_COUNT="$(printf "%s\n" "$HOST_PROCS" | sed '/^$/d' | wc -l | tr -d ' ')"
WORKER_COUNT="$(ps -Ao pid,args | grep 'scan_agents.py --worker' | grep -v grep | wc -l | tr -d ' ')"
if [ "$HOST_COUNT" -eq 1 ]; then
  ok "运行进程" "宿主 TokenBorn 1 个，采集 Worker ${WORKER_COUNT} 个"
elif [ "$HOST_COUNT" -eq 0 ]; then
  warn "运行进程" "当前未检测到运行中的 TokenBorn 宿主进程" "open \"$REPO_DIR/TokenBorn.app\""
else
  fail "运行进程" "检测到 ${HOST_COUNT} 个 TokenBorn 宿主进程（疑似多开）" "ps aux | grep -i TokenBorn"
fi

# 2. 多副本检查
FOUND_APPS=()
for candidate in "/Applications/TokenBorn.app" "$HOME/Applications/TokenBorn.app" "$REPO_DIR/TokenBorn.app"; do
  if [ -d "$candidate" ]; then
    FOUND_APPS+=("$candidate")
  fi
done
if [ "${#FOUND_APPS[@]}" -eq 1 ]; then
  ok "App 副本" "仅发现 1 份: ${FOUND_APPS[0]}"
elif [ "${#FOUND_APPS[@]}" -eq 0 ]; then
  fail "App 副本" "未在常见路径发现 TokenBorn.app" "./build_release.sh 1.0.3"
else
  warn "App 副本" "发现 ${#FOUND_APPS[@]} 份副本: ${FOUND_APPS[*]}" "建议仅保留 1 份正式版，其余改名 .bak 隔离"
fi

# 3. tiers.png 尺寸检查
TIERS_PATH="$REPO_DIR/Resources/tiers.png"
if [ -f "$TIERS_PATH" ]; then
  DIMS="$(sips -g pixelWidth -g pixelHeight "$TIERS_PATH" 2>/dev/null | awk '/pixelWidth|pixelHeight/{print $2}' | tr '\n' 'x' | sed 's/x$//')"
  if [ "$DIMS" = "2172x724" ]; then
    ok "tiers.png 尺寸" "2172x724（符合 KnightAtlas 规范）"
  else
    fail "tiers.png 尺寸" "当前尺寸为 ${DIMS:-未知}，预期 2172x724" "请从 git 恢复 Resources/tiers.png"
  fi
else
  fail "tiers.png 尺寸" "未找到 $TIERS_PATH" "git checkout -- Resources/tiers.png"
fi

# 4. 存档与 SQLite 账本检查
STATE_FILE="$APP_SUPPORT/state_v3.json"
STATE_BAK="$APP_SUPPORT/state_v3.json.bak"
SQLITE_FILE="$APP_SUPPORT/events_v6.sqlite"
DAMAGED="$(ls "$APP_SUPPORT"/damaged-* 2>/dev/null || true)"
if [ -f "$STATE_FILE" ] && [ -f "$SQLITE_FILE" ]; then
  QC="$(/usr/bin/python3 -c 'import sqlite3,sys,urllib.parse; uri="file:"+urllib.parse.quote(sys.argv[1])+"?mode=ro&immutable=1"; con=sqlite3.connect(uri,uri=True); print(con.execute("PRAGMA quick_check;").fetchone()[0]); con.close()' "$SQLITE_FILE" 2>/dev/null || echo "error")"
  if [ "$QC" = "ok" ] && [ -z "$DAMAGED" ]; then
    ok "存档与账本" "state_v3.json(.bak=${STATE_BAK:+存在}) 与 events_v6.sqlite(quick_check=ok) 均正常"
  else
    fail "存档与账本" "quick_check=${QC}，damaged文件=${DAMAGED:-无}" "ls -la \"$APP_SUPPORT\""
  fi
else
  warn "存档与账本" "尚未初始化存档或账本（首次启动未同意隐私前属正常）" "ls -la \"$APP_SUPPORT\""
fi

# 5. agy 登录与额度状态检查
AGY_BIN=""
for p in "$APP_SUPPORT/GoogleCLI/agy" "$HOME/.local/bin/agy" "$HOME/.gemini/antigravity-cli/bin/agy" "/opt/homebrew/bin/agy" "/usr/local/bin/agy"; do
  if [ -x "$p" ]; then AGY_BIN="$p"; break; fi
done
AGY_JSON="$APP_SUPPORT/google_quota_v1.json"
if [ -n "$AGY_BIN" ]; then
  if [ -f "$AGY_JSON" ]; then
    AGY_ERR="$(/usr/bin/python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d.get("error",""))' "$AGY_JSON" 2>/dev/null || echo "parse_error")"
    if [ -z "$AGY_ERR" ]; then
      ok "Antigravity (agy)" "已安装 ($AGY_BIN)，最近额度同步无错误"
    else
      warn "Antigravity (agy)" "已安装 ($AGY_BIN)，最近状态 error=${AGY_ERR}" "\"$AGY_BIN\" usage --json"
    fi
  else
    warn "Antigravity (agy)" "已安装 ($AGY_BIN)，尚无缓存 google_quota_v1.json" "\"$AGY_BIN\" usage --json"
  fi
else
  warn "Antigravity (agy)" "未安装 agy CLI（可选组件）" "在菜单栏右键选择「接入 Antigravity 额度…」"
fi

# 6. LaunchAgent 路径检查
if [ -f "$PLIST" ]; then
  TARGET_APP="$(/usr/libexec/PlistBuddy -c "Print :ProgramArguments:2" "$PLIST" 2>/dev/null || true)"
  if [ -n "$TARGET_APP" ] && [ -d "$TARGET_APP" ]; then
    ok "LaunchAgent 自启" "路径有效 -> $TARGET_APP"
  else
    fail "LaunchAgent 自启" "指向路径不存在: ${TARGET_APP:-空}" "先备份 $PLIST，再在应用设置中重新开关「开机自启动」"
  fi
else
  warn "LaunchAgent 自启" "未配置开机自启 ($PLIST 不存在)" "如需开机自启，请在菜单栏右键勾选「开机自启动」"
fi

# 7. Python 可用性检查
if [ -x "/usr/bin/python3" ] && PY_VER="$(/usr/bin/python3 --version 2>&1)"; then
  ok "Python 3 可用性" "/usr/bin/python3 -> $PY_VER"
else
  fail "Python 3 可用性" "/usr/bin/python3 不可用或未安装 Xcode CLT" "xcode-select --install"
fi

echo "----------------------------------------"
printf "汇总: PASS=%d  WARN=%d  FAIL=%d\n" "$PASS" "$WARN" "$FAIL"
exit 0
