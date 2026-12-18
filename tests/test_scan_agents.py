import json
import pathlib
import sqlite3
import sys
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "Resources"))
import scan_agents  # noqa: E402


class TestScanAgents(unittest.TestCase):
    def test_smart_label_filters_plans(self):
        self.assertEqual(scan_agents.smart_label("Plus"), "Plus")
        self.assertEqual(scan_agents.smart_label("Pro"), "Pro")
        self.assertEqual(scan_agents.smart_label("Ultra"), "Ultra")
        self.assertEqual(scan_agents.smart_label("random-noise-123"), "")

    def test_running_ignores_gemini_app_as_cli(self):
        found = scan_agents.running(
            [],
            [
                "/Applications/Gemini.app/Contents/MacOS/Gemini",
                "/Applications/Gemini.app/Contents/Helpers/agy",
                "/Applications/Muse.app/Contents/MacOS/Muse",
            ],
        )
        self.assertIn("antigravity", found)
        self.assertIn("gemini_app", found)
        self.assertIn("muse", found)
        self.assertNotIn("gemini_cli", found)

    def test_running_detects_gemini_desktop_and_chatgpt_desktop(self):
        found_gemini = scan_agents.running(["com.google.GeminiMacOS"], [])
        self.assertIn("gemini_app", found_gemini)
        found_chatgpt = scan_agents.running(["com.openai.codex"], ["/Applications/ChatGPT.app/Contents/MacOS/ChatGPT"])
        self.assertIn("codex", found_chatgpt)
        self.assertIn("chatgpt", found_chatgpt)
        found_chat_only = scan_agents.running(["com.openai.chat"], [])
        self.assertIn("chatgpt", found_chat_only)

    def test_running_detects_real_gemini_cli(self):
        found = scan_agents.running([], ["/opt/homebrew/bin/gemini"])
        self.assertIn("gemini_cli", found)

    def test_running_detects_openmausbot(self):
        found_bundle = scan_agents.running(["com.openmausbot.app"], [])
        self.assertIn("openmausbot", found_bundle)
        found_path = scan_agents.running([], ["/Applications/OpenMausBot.app/Contents/MacOS/OpenMausBot"])
        self.assertIn("openmausbot", found_path)

    def test_isolated_scan_and_discover(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = pathlib.Path(tmp) / "home"
            store = pathlib.Path(tmp) / "store"
            home.mkdir()
            store.mkdir()
            res = scan_agents.scan(home=home, store=store, now=1760000000.0)
            self.assertIn("agents", res)
            self.assertEqual(sum(res["total"]), 0)
            scan_agents.discover(res, {"codex", "muse"}, store, home, force=False)
            keys = {p["key"] for p in res.get("products", [])}
            self.assertIn("codex", keys)
            self.assertIn("muse", keys)

    def test_unknown_agent_in_ledger_does_not_crash(self):
        with tempfile.TemporaryDirectory() as tmp:
            db_path = pathlib.Path(tmp) / "test.sqlite"
            db = sqlite3.connect(str(db_path))
            db.execute("create table events(id text primary key,agent text,ts real,n integer)")
            db.execute("create table quota(id integer primary key,ts real,data text)")
            db.execute("create table agents(agent text primary key)")
            now = 1760000000.0
            db.execute("insert into events values('e1','legacy_unknown_agent',?,123456)", (now - 10,))
            db.execute("insert into agents values('legacy_unknown_agent')")
            db.commit()
            res = scan_agents.summarize(db, now, [], False)
            db.close()
            keys = [a["key"] for a in res["agents"]]
            self.assertIn("legacy_unknown_agent", keys)
            idx = keys.index("legacy_unknown_agent")
            self.assertEqual(res["total"][idx], 123456)
            self.assertEqual(res["usd"][idx], 0.0)

    def test_host_swift_security_invariants(self):
        swift = (ROOT / "HostMain.swift").read_text(encoding="utf-8")
        self.assertNotIn("menuDemoSupernova", swift)
        self.assertNotIn("menuDemoEvolution", swift)
        self.assertNotIn("replayAll", swift)
        self.assertIn('u.scheme?.lowercased() == "https"', swift)
        self.assertNotIn("TokenBorn/TokenBorn-macOS", swift)
        self.assertIn("if !privacyConsented { return }", swift)
        self.assertIn('removeScriptMessageHandler(forName: "toast")', swift)
        self.assertIn("private func jsLiteral(", swift)
        self.assertIn("static func resolvePython(forceProbe: Bool = false)", swift)
        self.assertIn("import sqlite3, json; print('ok')", swift)
        self.assertIn("hasCommandLineTools()", swift)
        self.assertIn("xcode-select --install", swift)
        self.assertIn("guard privacyConsented, !isPausedByUser, !googleBusy", swift)
        self.assertIn("guard privacyConsented, !isPausedByUser else { return }", swift)
        self.assertIn("checkForUpdates(force: true)", swift)
        self.assertIn("private var dataEpoch = 0", swift)
        self.assertIn("guard let host = self, host.dataEpoch == epoch else { return }", swift)
        self.assertIn("private func stopScanTimers()", swift)
        self.assertNotIn("--demo-supernova", swift)
        self.assertNotIn("testToast", swift)
        self.assertIn("guard message.frameInfo.isMainFrame else { return }", swift)
        self.assertIn("allowedOpenHosts", swift)
        panel = (ROOT / "Resources" / "panel.html").read_text(encoding="utf-8")
        self.assertNotIn("testToast", panel)
        self.assertNotIn("状态演示", panel)
        self.assertNotIn("进化预演", panel)
        self.assertNotIn("$('test')", panel)
        self.assertNotIn(")$('target').add(", panel)
        self.assertIn("height:38px!important", panel)
        self.assertIn("if(dragState||busy)return", panel)

    def test_panel_html_dom_ids_exist(self):
        import re
        panel = (ROOT / "Resources" / "panel.html").read_text(encoding="utf-8")
        defined_ids = set(re.findall(r'id=["\']?([A-Za-z0-9_-]+)', panel))
        # Find unguarded $('id').prop calls not preceded by if($('id')) or $('id')?
        for m in re.finditer(r"\$\(['\"]([A-Za-z0-9_-]+)['\"]\)\.", panel):
            dom_id = m.group(1)
            prefix = panel[max(0, m.start() - 32):m.start()]
            if f"if($('{dom_id}'))" in prefix or f'if($("{dom_id}"))' in prefix or f"$('{dom_id}')?" in prefix:
                continue
            self.assertIn(dom_id, defined_ids, f"Unguarded $('{dom_id}') references missing DOM id in panel.html")

    def test_parse_codex_and_claude_events(self):
        with tempfile.TemporaryDirectory() as tmp:
            p_codex = pathlib.Path(tmp) / "session.jsonl"
            lines = [
                json.dumps({"type": "session_meta", "payload": {"session_id": "s1"}}),
                json.dumps({
                    "type": "token_usage_record",
                    "timestamp": "2026-12-17T08:00:00Z",
                    "payload": {"response_id": "r1", "usage": {"input_tokens": 1000, "output_tokens": 500}},
                }),
            ]
            p_codex.write_text("\n".join(lines) + "\n", encoding="utf-8")
            cursor = {}
            events, snapshots, partial = scan_agents.parse(p_codex, "codex", cursor)
            self.assertFalse(partial)
            self.assertEqual(len(events), 1)
            self.assertEqual(events[0][3], 1500)
            self.assertGreater(cursor.get("size", 0), 0)

            p_claude = pathlib.Path(tmp) / "claude.jsonl"
            p_claude.write_text(
                json.dumps({
                    "timestamp": "2026-12-17T08:01:00Z",
                    "requestId": "req-1",
                    "message": {"usage": {"input_tokens": 200, "output_tokens": 300, "cache_read_input_tokens": 50}},
                }) + "\n",
                encoding="utf-8",
            )
            c_events, _, c_partial = scan_agents.parse(p_claude, "claude", {})
            self.assertFalse(c_partial)
            self.assertEqual(len(c_events), 1)
            self.assertEqual(c_events[0][3], 550)

    def test_summarize_30day_aggregation(self):
        with tempfile.TemporaryDirectory() as tmp:
            db = sqlite3.connect(str(pathlib.Path(tmp) / "agg.sqlite"))
            db.execute("create table events(id text primary key,agent text,ts real,n integer)")
            db.execute("create table quota(id integer primary key,ts real,data text)")
            db.execute("create table agents(agent text primary key)")
            now = 1765960000.0
            db.execute("insert into events values('a1','codex',?,1000)", (now - 100,))
            db.execute("insert into events values('a2','codex',?,2500)", (now - 86400 * 2,))
            db.execute("insert into events values('a3','codex',?,9999)", (now - 86400 * 40,))
            db.commit()
            res = scan_agents.summarize(db, now, [], False)
            db.close()
            self.assertEqual(sum(d["tokens"] for d in res["daily30"]), 3500)
            self.assertEqual(res["daily30"][-1]["tokens"], 1000)

    def test_cursor_advances_across_append_and_trailing_partial_line(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = pathlib.Path(tmp) / "codex.jsonl"
            l1 = json.dumps({"type": "session_meta", "payload": {"session_id": "s9"}})
            l2 = json.dumps({
                "type": "token_usage_record",
                "timestamp": "2026-12-17T08:00:00Z",
                "payload": {"response_id": "r1", "usage": {"input_tokens": 100, "output_tokens": 50}},
            })
            # Write two complete lines plus an unterminated half-written trailing line
            p.write_text(l1 + "\n" + l2 + "\n" + '{"type":"token_usage_record","timestamp":', encoding="utf-8")
            cursor = {}
            ev1, _, partial1 = scan_agents.parse(p, "codex", cursor)
            self.assertTrue(partial1)
            self.assertEqual(len(ev1), 1)
            self.assertEqual(ev1[0][3], 150)
            # Cursor must advance to end of l2 (complete newline boundary), not reset to 0
            expected_boundary = len((l1 + "\n" + l2 + "\n").encode("utf-8"))
            self.assertEqual(cursor.get("size"), expected_boundary)

            # Finish writing line 3 and re-parse with saved cursor: only line 3 should be returned
            l3 = json.dumps({
                "type": "token_usage_record",
                "timestamp": "2026-12-17T08:01:00Z",
                "payload": {"response_id": "r2", "usage": {"input_tokens": 200, "output_tokens": 300}},
            })
            p.write_text(l1 + "\n" + l2 + "\n" + l3 + "\n", encoding="utf-8")
            ev2, _, partial2 = scan_agents.parse(p, "codex", cursor)
            self.assertFalse(partial2)
            self.assertEqual(len(ev2), 1)
            self.assertEqual(ev2[0][3], 500)

    def test_exp_bands_and_metrics_parity(self):
        import re
        swift = (ROOT / "HostMain.swift").read_text(encoding="utf-8")
        panel = (ROOT / "Resources" / "panel.html").read_text(encoding="utf-8")
        swift_bands = [
            (int(a.replace("_", "")), int(b.replace("_", "")), int(s.replace("_", "")))
            for a, b, s in re.findall(r"\((\d[\d_]*),\s*(\d[\d_]*),\s*(\d[\d_]*)\)", swift.split("let bands: [(Int, Int, Int)] = [")[1].split("]")[0])
        ]
        m = re.search(r"const EXP_BANDS=\[(.*?)\]\n", panel)
        self.assertIsNotNone(m)
        js_bands = [
            (int(float(a)), int(float(b)), int(float(s)))
            for a, b, s in re.findall(r"\[([^,\]]+),([^,\]]+),([^\]]+)\]", m.group(1))
        ]
        self.assertEqual(swift_bands, js_bands)
        self.assertNotIn("(lv-1)*1e6+xp", panel)
        self.assertIn("1_000_000_000", swift)

    def test_resources_png_budget(self):
        res_dir = ROOT / "Resources"
        pngs = list(res_dir.glob("*.png"))
        self.assertGreater(len(pngs), 100)
        total_bytes = sum(p.stat().st_size for p in pngs)
        self.assertLess(total_bytes, 4 * 1024 * 1024)
        self.assertTrue((res_dir / "tiers.png").is_file())

    def test_doctor_sh_strictly_readonly(self):
        doc = (ROOT / "scripts" / "doctor.sh").read_text(encoding="utf-8")
        # Strip comment lines before checking executable commands
        exec_lines = "\n".join(ln for ln in doc.splitlines() if not ln.lstrip().startswith("#"))
        for forbidden in ("killall ", "rm ", "mv ", "cp ", "defaults write", "PlistBuddy -c \"Set", "PlistBuddy -c 'Set"):
            self.assertNotIn(forbidden, exec_lines)
        self.assertIn("mode=ro&immutable=1", exec_lines)

    def test_ag_setup_rejects_non_arm64_auto_download(self):
        orig = scan_agents.platform.machine
        try:
            scan_agents.platform.machine = lambda: "x86_64"
            with tempfile.TemporaryDirectory() as tmp:
                with self.assertRaises(RuntimeError):
                    scan_agents.ag_setup(pathlib.Path(tmp))
        finally:
            scan_agents.platform.machine = orig

    def test_panel_absorb_animation_guards(self):
        panel = (ROOT / "Resources" / "panel.html").read_text(encoding="utf-8")
        # Tier 5 (Lv.200+) must bind actImgs from getTierActs(5) — never leave actImgs undeclared
        self.assertIn("let actImgs=getTierActs(5)", panel)
        # Must have idempotent finishPlay + hard timeout + try/catch + panel-hide cleanup
        for guard in ("function finishPlay()", "const safetyTimer=setTimeout(finishPlay", "catch(err){", "activeFinishPlay"):
            self.assertIn(guard, panel)
        # All 14 tiers' breathe & action sprites must exist
        res_dir = ROOT / "Resources"
        for t in range(14):
            for f in range(4):
                self.assertTrue((res_dir / f"t{t}_breathe_{f}.png").is_file(), f"missing t{t}_breathe_{f}.png")
            if t == 5:
                for f in range(8):
                    self.assertTrue((res_dir / f"act_{f}.png").is_file(), f"missing act_{f}.png")
            else:
                for f in range(4):
                    self.assertTrue((res_dir / f"t{t}_act_{f}.png").is_file(), f"missing t{t}_act_{f}.png")


if __name__ == "__main__":
    unittest.main()
