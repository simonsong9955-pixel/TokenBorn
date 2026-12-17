# TokenBorn 检修手册（MAINTENANCE）

本手册用于 **TokenBorn for macOS** 的日常只读体检、高频故障排查与发版前 6 项检修验收。

---

## 一、一键只读体检

直接运行内置只读诊断脚本（**不会执行 `killall`、`rm` 或修改任何配置**，仅输出每项 `PASS/WARN/FAIL` 与建议命令）：

```bash
chmod +x scripts/doctor.sh
./scripts/doctor.sh
```

---

## 二、6 项标准检修清单（按固定顺序执行）

每次核心改动或发版前，按以下 **6 项既定顺序** 逐项检查并跑单元测试：

| 顺序 | 检修项 | 检查目标与验收标准 |
|---|---|---|
| **1** | **Python 缺失提示** | `UsageWorker.resolvePython()` 缺失或执行失败时，菜单栏 tooltip、面板 `#summary` 与首次弹窗明确提示 `xcode-select --install`，不静默失败 |
| **2** | **暂停 / 同意门禁** | `privacyConsented == false` 或 `isPausedByUser == true` 时，全链路阻断 `runScan()`、`watchLogs()`、`scheduleLogScan()`、`requestGoogle()` 及唤醒自动扫描；暂停态启动即显示 `⏸` |
| **3** | **游标推进** | `scan_agents.py` 的 `parse()` 按完整换行边界推进 `good_offset`/`good_hash`；遇末尾未换行半截行不回退到 0，完整坏行不引发死循环全量重读 |
| **4** | **口径统一** | `HostMain.swift` 与 `Resources/panel.html` 的 6 段升级曲线完全一致；分享卡/探索弹窗均使用 `stateToExp(lv, xp)`；紧凑数字格式统一支持 `K / M / B` |
| **5** | **删演示残留** | 移除 `--demo-supernova` 启动参数分支与 `panel.html` 内隐藏的 `状态演示` / `进化预演` / `$('test')` 死代码 |
| **6** | **图片体积** | `Resources/*.png` 总计控制在 8 MB 以内（`tiers.png` 严格保持 `2172×724` 无损像素），Universal `.dmg` / `.zip` 约 7–8 MB |

---

## 三、高频故障速查表

| 故障现象 | 常见根因 | 只读排查与建议动作 |
|---|---|---|
| **菜单栏图标不出现** | 已有旧实例持锁退出，或 `tiers.png` 缺失/尺寸异常 | 运行 `./scripts/doctor.sh` 核对进程与 `tiers.png`；确认无多副本冲突后重启 App |
| **数据不涨 / 显示 `⏸`** | 未同意隐私协议、开启了「暂停本地统计」，或系统缺少 Python 3 | 检查 `tb_privacy_consented` / `tb_paused` 与 `/usr/bin/python3`；在面板同意或取消暂停后点「立即刷新」 |
| **提示「存档保护中」** | `state_v3.json` 与 `.bak` 校验失败或磁盘空间/目录权限异常 | 检查 `~/Library/Application Support/TokenBorn` 权限及磁盘剩余空间，先备份再处理 |
| **Antigravity 无额度** | 未登录 `agy`、网络超时，或 Intel Mac 无法自动下载 arm64 `agy` | 终端运行 `agy usage --json` 查看返回；未登录则执行登录，Intel 机型需手动安装对应架构 CLI |
| **开机自启失效** | `~/Library/LaunchAgents/gg.tokenborn.agent.plist` 指向已被移动/删除的旧路径 | 运行 `./scripts/doctor.sh` 核对 plist 目标路径；先备份 plist 再在设置中重开「开机自启动」或更新路径 |
| **CPU 持续偏高** | 大体量 `.jsonl` 异常反复全量重读，或 Popover 隐藏后动画未停 | 核对游标 `offsets` 表是否正常推进、面板关闭后 `setPanelVisible(false)` 是否生效 |

---

## 四、发版前验证命令

```bash
python3 -m py_compile Resources/scan_agents.py && \
python3 -m unittest discover -s tests -v && \
./build_release.sh 1.0.0
```
