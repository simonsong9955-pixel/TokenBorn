import Cocoa
import UniformTypeIdentifiers
import CoreServices

enum KnightAtlas {
    static let levels = [1,10,30,60,100,200,300,400,500,600,700,800,900,1000]
    static let titles = ["初生冒险者","见习骑士","白银骑士","苍蓝骑士","皇家圣骑士","神话骑士","暗夜君王","雷霆战神","烈焰龙骑","冰霜帝王","堕落天使","太阳神王","虚空主宰","算力创世神"]
    static let colors = ["#f6c789","#ffb763","#bceaff","#69c6ff","#ffda83","#fff1af","#cf86ff","#72aeff","#ff8054","#74f6ff","#ff536c","#ffd153","#c493ff","#ffedb5"]
    static let ranks = ["N","R","SR","SSR","UR","EX","EXⅠ","EXⅡ","EXⅢ","EXⅣ","EXⅤ","EXⅥ","EXⅦ","MAX"]
    static let tops = [202,207,200,190,201,200,161,174,118]
    // Vertical seams follow the space between adjacent wings and particle effects.
    static let seams = [
        [(0,0)], [(0,289),(310,290),(350,283),(410,281),(469,249),(520,260)],
        [(0,499),(307,497),(347,495),(386,468),(457,476),(520,474)],
        [(0,710),(291,712),(377,716),(425,713),(520,712)],
        [(0,938),(300,940),(346,935),(417,938),(520,937)],
        [(0,1159),(300,1154),(347,1144),(401,1139),(458,1147),(520,1145)],
        [(0,1388),(287,1389),(336,1383),(393,1390),(455,1391),(520,1397)],
        [(0,1631),(312,1633),(365,1630),(400,1629),(445,1620),(520,1628)],
        [(0,1861),(260,1856),(322,1857),(390,1862),(438,1869),(520,1866)],[(0,2172)]
    ]
    static func edge(_ n:Int,_ y:Int)->Int {
        let points=seams[n]
        for i in 1..<points.count {
            let (a,b)=points[i-1],(c,d)=points[i]
            if y<=c {return b+(d-b)*(y-a)/(c-a)}
        }
        return points.last!.1
    }
    static func load(_ url:URL)->[Data] {
        guard let src=NSImage(contentsOf:url)?.cgImage(forProposedRect:nil,context:nil,hints:nil),src.width==2172,src.height==724 else {return []}
        let cs=CGColorSpaceCreateDeviceRGB()
        guard let ctx=CGContext(data:nil,width:2172,height:724,bitsPerComponent:8,bytesPerRow:2172*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue),let pixels=ctx.data?.assumingMemoryBound(to:UInt8.self) else{return []}
        ctx.draw(src,in:CGRect(x:0,y:0,width:2172,height:724))
        let result: [Data] = tops.indices.compactMap { n -> Data? in
            let top=tops[n],h=517-top,x0=seams[n].map{$0.1}.min()!,w=seams[n+1].map{$0.1}.max()!-x0
            guard let dst=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue),let out=dst.data?.assumingMemoryBound(to:UInt8.self) else{return nil}
            for y in top..<517 {
                for x in edge(n,y)..<edge(n+1,y) {
                    let p=pixels+4*(2172*y+x),q=out+4*((y-top)*w+x-x0)
                    let r=Int(p[0]),g=Int(p[1]),b=Int(p[2])
                    let navy = b>r+5 && b>g+5
                    let rawAlpha = navy ? min(255,max(0,max(r,g)-10)*8+max(0,b-39)*3) : 255
                    let alpha = rawAlpha < 185 ? 0 : 255
                    for c in 0..<3 {q[c]=UInt8(Int(p[c])*alpha/255)}
                    q[3]=UInt8(alpha)
                }
            }
            guard let cg=dst.makeImage() else{return nil}
            return NSBitmapImageRep(cgImage:cg).representation(using:.png,properties:[:])
        }
        var outFrames = result
        if outFrames.count > 3 { outFrames.swapAt(2, 3) }
        return outFrames
    }
    static func script(_ frames:[Data])->String {
        let values:[String:Any]=["levels":levels,"names":titles,"colors":colors,"ranks":ranks,"frames":frames.map{"data:image/png;base64,"+$0.base64EncodedString()}]
        let data=try! JSONSerialization.data(withJSONObject:values,options:.withoutEscapingSlashes)
        return "window.KNIGHTS="+String(decoding:data,as:UTF8.self)+";"
    }
}

import CryptoKit
import WebKit

struct AgentMeta: Codable {
    let key: String
    let name: String
    let logo: String
    let color: String
}

struct PlanSnapshot: Codable {
    let name: String
    let updated: Double
    let stale: Bool
}

struct ProductQuota: Codable {
    struct Window: Codable {
        let label: String
        let remaining: Double
        let reset: Double
    }
    let key, title, plan, source, reason: String
    let updated: Double
    let stale, running: Bool
    let windows: [Window]
}
struct DiscoveryInput: Encodable {
    let manual: [ManualEntry]
    let bundles: [String]
    let force: Bool
    let activeOnly: Bool
}
struct ScanResult: Codable {
    // Private IPC only. Never included in the web payload or the save file.
    let watchPaths: [String:Int64]?
    let products: [ProductQuota]
    let plans: [String: PlanSnapshot]?
    let warning: Bool
    let recent: [Int]
    let grok: [String:Double]?
    let agents: [AgentMeta]?
    let total: [Int]
    let month: [Int]
    let week: [Int]
    let win5h: [Int]
    let reset5h: [Int]
    let resetWkHr: [Int]
    let exactRem5h: [Int]
    let exactRemWk: [Int]
    let day: [Int]
    let active: [Bool]
    let usd: [Double]
    let daily: [DailyPoint]
    let daily30: [DailyPoint]?
}

struct DailyPoint: Codable {
    let day: String
    let tokens: Int
}

struct SavedState: Codable {
    var budget: Int
    var claimed: [Int]
    var grokManualMonth: Int
    var grokManualDay: Int
    var limit5h: [Int]?
    var limitWeek: [Int]?
    var selectedTier: Int?
    var accounted: [String:Int]?
    var manual: [ManualEntry]?
}

struct ManualEntry: Codable {
    let ts: Double
    let tokens: Int
}

struct SaveFile: Codable {
    let payload: Data
    let checksum: Data
    init(_ state: SavedState) throws {
        payload = try JSONEncoder().encode(state)
        checksum = Data(SHA256.hash(data: payload))
    }
    static func read(_ url: URL) throws -> SavedState {
        let envelope = try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
        guard Data(SHA256.hash(data: envelope.payload)) == envelope.checksum else { throw CocoaError(.fileReadCorruptFile) }
        let s = try JSONDecoder().decode(SavedState.self, from: envelope.payload)
        guard s.valid, s.accounted != nil else { throw CocoaError(.fileReadCorruptFile) }
        return s
    }
}

extension SavedState {
    var valid: Bool {
        claimed.count <= 16 && claimed.allSatisfy { (0...1_000_000_000_000_000).contains($0) }
        && budget > 0 && grokManualMonth >= 0 && grokManualDay >= 0
        && (accounted ?? [:]).values.allSatisfy { (0...1_000_000_000_000_000).contains($0) }
        && (manual ?? []).allSatisfy { $0.tokens >= 0 && $0.ts.isFinite }
    }

    // Only the first successful scan establishes the legacy high-water marks.
    // Fresh install credits 50% of historical tokens: 40% auto-claimed as starting level + 10% ready for first absorb!
    mutating func migrate(_ totals: [Int], keys: [String], fresh: Bool) {
        guard accounted == nil else { return }
        if fresh { claimed = totals.map { Int(Double($0) * 0.40) } }
        accounted = [:]
        for (i,k) in keys.enumerated() {
            if fresh {
                accounted?[k] = Int(Double(totals[i]) * 0.90)
            } else {
                accounted?[k] = min(totals[i],claimed[i])
            }
        }
    }
    func unclaimed(_ totals: [Int], keys: [String]) -> [Int] {
        keys.enumerated().map { i,k in max(0, totals[i] - (accounted?[k] ?? 0)) }
    }
    mutating func collect(_ totals: [Int], keys: [String]) -> Bool {
        let gains = unclaimed(totals, keys: keys)
        guard gains.contains(where: { $0 > 0 }) else { return false }
        for (i,k) in keys.enumerated() where gains[i] > 0 {
            claimed[i] += gains[i]
            accounted?[k] = totals[i]
        }
        return true
    }
}

class HoverStatusView: NSView {
    var onMouseEntered: (() -> Void)?
    private var trackingArea: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let ta = trackingArea { removeTrackingArea(ta) }
        let ta = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(ta)
        trackingArea = ta
    }

    override func mouseEntered(with event: NSEvent) {
        onMouseEntered?()
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        return nil
    }
}

// One request at a time, controlled by scanBusy. EOF shuts the child down on app exit.
private final class UsageWorker {
    var task: Process?
    var input: FileHandle?
    var output: FileHandle?
    var pythonMissing = false
    private static var verifiedPython: URL?

    private static func hasCommandLineTools() -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/xcode-select")
        p.arguments = ["-p"]
        p.standardInput = FileHandle.nullDevice
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        do {
            try p.run()
            p.waitUntilExit()
            return p.terminationStatus == 0
        } catch {
            return false
        }
    }

    private static func probePython(_ url: URL) -> Bool {
        let fm = FileManager.default
        guard fm.isExecutableFile(atPath: url.path) else { return false }
        if url.path == "/usr/bin/python3" && !hasCommandLineTools() { return false }
        let p = Process(), out = Pipe()
        p.executableURL = url
        p.arguments = ["-I", "-S", "-c", "import sqlite3, json; print('ok')"]
        p.standardInput = FileHandle.nullDevice
        p.standardOutput = out
        p.standardError = FileHandle.nullDevice
        let timer = DispatchWorkItem { if p.isRunning { p.terminate() } }
        DispatchQueue.global().asyncAfter(deadline: .now() + 3, execute: timer)
        defer { timer.cancel() }
        do {
            try p.run()
            let data = out.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            guard p.terminationStatus == 0,
                  let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) else {
                return false
            }
            return text == "ok"
        } catch {
            return false
        }
    }

    static func resolvePython(forceProbe: Bool = false) -> URL? {
        if !forceProbe, let cached = verifiedPython, FileManager.default.isExecutableFile(atPath: cached.path) {
            return cached
        }
        var candidates: [URL] = []
        #if arch(arm64)
        if let bp = Bundle.main.resourceURL?.appendingPathComponent("runtime/bin/python3.12") {
            candidates.append(bp)
        }
        #endif
        candidates.append(contentsOf: [
            URL(fileURLWithPath: "/usr/bin/python3"),
            URL(fileURLWithPath: "/Library/Developer/CommandLineTools/usr/bin/python3"),
            URL(fileURLWithPath: "/opt/homebrew/bin/python3"),
            URL(fileURLWithPath: "/usr/local/bin/python3")
        ])
        for url in candidates where probePython(url) {
            verifiedPython = url
            return url
        }
        verifiedPython = nil
        return nil
    }

    func read(_ script: String, _ request: Data) -> ScanResult? {
        do {
            if task?.isRunning != true {
                guard let pyURL = Self.resolvePython() else {
                    pythonMissing = true
                    return nil
                }
                let p = Process(), i = Pipe(), o = Pipe()
                p.executableURL = pyURL
                p.arguments = ["-I","-B","-S",script,"--worker"]
                p.qualityOfService = .background
                p.standardInput=i; p.standardOutput=o; p.standardError=FileHandle.nullDevice
                try p.run()
                setpriority(PRIO_PROCESS, UInt32(p.processIdentifier), 15)
                task=p; input=i.fileHandleForWriting; output=o.fileHandleForReading
            }
            guard let p=task, let i=input, let o=output else { return nil }
            let timeout = DispatchWorkItem { if p.isRunning { p.terminate() } }
            DispatchQueue.global().asyncAfter(deadline:.now()+30,execute:timeout)
            defer { timeout.cancel() }
            try i.write(contentsOf:request + Data([10]))
            var data=Data()
            while data.last != 10 {
                let chunk=o.availableData
                guard !chunk.isEmpty, data.count+chunk.count<8388608 else { throw CocoaError(.fileReadCorruptFile) }
                data.append(chunk)
            }
            pythonMissing = false
            return try JSONDecoder().decode(ScanResult.self,from:data)
        } catch {
            if let p=task {
                if p.isRunning { p.terminate() }
                else if p.terminationStatus == 126 || p.terminationStatus == 127 || (p.terminationStatus == 1 && Self.resolvePython()?.path == "/usr/bin/python3") {
                    pythonMissing = true
                }
            } else if Self.resolvePython() == nil {
                pythonMissing = true
            }
            task=nil; input=nil; output=nil
            return nil
        }
    }
}

class HostAppDelegate: NSObject, NSApplicationDelegate, WKScriptMessageHandler, NSPopoverDelegate {
    var statusItem: NSStatusItem!
    var hoverOverlay: HoverStatusView?
    var popover: NSPopover!
    var webView: WKWebView!
    var supernovaWindow: NSWindow?
    var evolutionPlaying = false
    func endOverlay() {
        if let view = supernovaWindow?.contentView as? WKWebView {
            // Give the short fade time to finish before destroying a skipped overlay.
            view.evaluateJavaScript("window.tbAudio?.stop(); void 0", completionHandler: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [view] in
                view.stopLoading()
            }
            view.configuration.userContentController.removeScriptMessageHandler(forName:"evolution")
            view.configuration.userContentController.removeScriptMessageHandler(forName:"supernova")
        }
        supernovaWindow?.orderOut(nil)
        supernovaWindow = nil
        evolutionPlaying = false
    }
    @objc func skipEvolution() { endOverlay() }
    lazy var frames = KnightAtlas.load(Bundle.main.resourceURL!.appendingPathComponent("tiers.png"))
    lazy var art = WKUserScript(source: KnightAtlas.script(frames), injectionTime: .atDocumentStart, forMainFrameOnly: true)
    var tierIcons: [NSImage] = []
    var idleTierIcons: [NSImage] = []
    var scanTimer: Timer?
    var hoverCloseTimer: Timer?
    private var iconView = NSImageView()
    private var lastIcon = ""
    private var lastBarText = ""
    private var lastReading: ScanResult?
    private let worker = UsageWorker()
    var isPausedForSleep: Bool = false
    var isPausedByUser: Bool = false

    var barAway: Bool = false
    var barWorking: Bool = false
    var lastAgentActiveAt: TimeInterval = 0
    var barRateSum: Int = 0
    var barPending: Int = 0
    var barLowQuota: (name: String, pct: Int)? = nil
    var openedOnHover = false
    var outsideTicks: Int = 0
    var webReady = false
    var saved: SavedState

    var storeURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/TokenBorn/state_v3.json")
    }
    var mirror: URL { storeURL.appendingPathExtension("bak") }
    var lastSaved: SavedState?
    var fresh = false
    var storageBlocked = false
    var scanBusy = false
    var repeatScan = false
    var refreshPlan = false
    var privacyConsented = false
    var pythonAlertShown = false
    private var lastUpdateCheck: TimeInterval = -.infinity
    private var dataEpoch = 0
    var latestReleaseInfo: (ver: String, url: String)? = nil
    var toastWindow: NSPanel?
    var last5hPct: [String: Double] = [:]
    var lowAlerted: Set<String> = []
    var alerted30m: Set<String> = []
    var alerted10m: Set<String> = []
    var pendingReset: [String: (title: String, resetAt: Double, cycleKey: String)] = [:]
    var revivedCycles: Set<String> = []
    var offered: (id: String, keys: [String], totals: [Int])?
    var fileLock: Int32 = -1

    let launchAgentURL: URL = {
        let dir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("gg.tokenborn.agent.plist")
    }()

    func isLaunchAtLoginEnabled() -> Bool {
        FileManager.default.fileExists(atPath: launchAgentURL.path)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        if enabled {
            let appPath = Bundle.main.bundlePath
            let plist: [String: Any] = [
                "Label": "gg.tokenborn.agent",
                "ProgramArguments": ["/usr/bin/open", "-a", appPath],
                "RunAtLoad": true,
                "KeepAlive": false
            ]
            if let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                try? data.write(to: launchAgentURL)
            }
        } else {
            try? FileManager.default.removeItem(at: launchAgentURL)
        }
        runScan()
    }

    override init() {
        self.saved = SavedState(budget: 300_000_000, claimed: [0,0,0,0], grokManualMonth: 0, grokManualDay: 0)
        super.init()
        let fm = FileManager.default
        let folder = storeURL.deletingLastPathComponent()
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            fileLock = open(folder.appendingPathComponent("state_v3.lock").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
            guard fileLock >= 0, flock(fileLock, LOCK_EX | LOCK_NB) == 0 else {
                DistributedNotificationCenter.default().post(name: Notification.Name("gg.tokenborn.activate"), object: nil)
                exit(0)
            }
            let legacy = folder.appendingPathComponent("state_v2.json")
            if fm.fileExists(atPath: storeURL.path) || fm.fileExists(atPath: mirror.path) {
                if let active = try? SaveFile.read(storeURL) {
                    saved = active
                } else {
                    saved = try SaveFile.read(mirror)
                    if fm.fileExists(atPath: storeURL.path) {
                        try fm.copyItem(at: storeURL, to: folder.appendingPathComponent("damaged-"+UUID().uuidString))
                    }
                }
                lastSaved = saved
                let data = try JSONEncoder().encode(SaveFile(saved))
                if (try? SaveFile.read(storeURL)) == nil { try data.write(to: storeURL, options: .atomic) }
                try data.write(to: mirror, options: .atomic)
            } else if fm.fileExists(atPath: folder.appendingPathComponent("state_v3.initialized").path) {
                throw CocoaError(.fileReadCorruptFile)
            } else if fm.fileExists(atPath: legacy.path) {
                saved = try JSONDecoder().decode(SavedState.self, from: Data(contentsOf: legacy))
                guard saved.valid else { throw CocoaError(.fileReadCorruptFile) }
                if saved.grokManualMonth > 0 {
                    // Legacy aggregates have no timestamps. Keep a single approximate month entry.
                    let date = (try fm.attributesOfItem(atPath: legacy.path)[.modificationDate] as? Date) ?? Date()
                    let start = Calendar.current.dateInterval(of: .month, for: date)!.start
                    let day = min(saved.grokManualMonth, saved.grokManualDay)
                    saved.manual = [ManualEntry(ts: date.timeIntervalSince1970,tokens: day),
                                    ManualEntry(ts: start.timeIntervalSince1970,tokens: saved.grokManualMonth-day)]
                }
            } else { fresh = true }
            while saved.claimed.count < 4 { saved.claimed.append(0) }
            lastSaved = saved
        } catch {
            storageBlocked = true
            NSLog("TokenBorn: storage unavailable; refusing to overwrite progress.")
        }
    }

    @discardableResult func persist() -> Bool {
        guard !storageBlocked, saved.valid, saved.accounted != nil else {
            if let old = lastSaved { saved = old }
            return false
        }
        do {
            let data = try JSONEncoder().encode(SaveFile(saved))
            try data.write(to: storeURL, options: .atomic)
            lastSaved = saved
            do {
                try data.write(to: mirror, options: .atomic)
                let marker = storeURL.deletingLastPathComponent().appendingPathComponent("state_v3.initialized")
                if !FileManager.default.fileExists(atPath: marker.path) { try Data().write(to: marker, options: .atomic) }
            } catch { storageBlocked = true; reportFailure() }
            return true
        } catch {
            if let old = lastSaved { saved = old }
            storageBlocked = true
            reportFailure()
            return false
        }
    }

    private func jsLiteral(_ value: Any) -> String {
        guard JSONSerialization.isValidJSONObject([value]),
              let data = try? JSONSerialization.data(withJSONObject: [value], options: [.fragmentsAllowed]),
              let raw = String(data: data, encoding: .utf8),
              raw.count >= 2 else { return "null" }
        return String(raw.dropFirst().dropLast())
    }

    private func callJS(_ fn: String, _ args: [Any] = []) {
        let encoded = args.map { jsLiteral($0) }.joined(separator: ",")
        webView.evaluateJavaScript("typeof \(fn)==='function'&&\(fn)(\(encoded));", completionHandler: nil)
    }

    func reportFailure() {
        offered = nil
        let text: String
        if storageBlocked {
            text = zh ? "存档保护中 · 检查存储后重启" : "Storage protected · Check disk & restart"
        } else if worker.pythonMissing {
            text = zh ? "缺少 Python 3 · 请在终端运行 xcode-select --install" : "Python 3 missing · Run: xcode-select --install"
            if !pythonAlertShown {
                pythonAlertShown = true
                let alert = NSAlert()
                alert.alertStyle = .warning
                alert.messageText = zh ? "未检测到可用的 Python 3 环境" : "Python 3 Runtime Not Found"
                alert.informativeText = zh ? "TokenBorn 需要系统 Python 3 来读取本地 AI 用量日志。请在终端执行以下命令安装命令行工具后重试：\n\nxcode-select --install" : "TokenBorn requires macOS Python 3 to read local AI logs. Run the following command in Terminal and retry:\n\nxcode-select --install"
                alert.addButton(withTitle: zh ? "知道了" : "OK")
                NSApp.activate(ignoringOtherApps: true)
                alert.runModal()
            }
        } else {
            text = zh ? "同步失败 · 已保留上次数据" : "Sync failed · Previous data kept"
        }
        statusItem.button?.toolTip = text
        let safeText = jsLiteral(text)
        webView.evaluateJavaScript("var _s=document.getElementById('summary');if(_s)_s.textContent=\(safeText);var _a=document.getElementById('absorb');if(_a)_a.disabled=true;", completionHandler: nil)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Single-instance guard: never spawn duplicate menu bar knights
        if let bid = Bundle.main.bundleIdentifier {
            let myPid = ProcessInfo.processInfo.processIdentifier
            let others = NSRunningApplication.runningApplications(withBundleIdentifier: bid).filter { $0.processIdentifier != myPid }
            if !others.isEmpty {
                DistributedNotificationCenter.default().post(name: Notification.Name("gg.tokenborn.activate"), object: nil)
                NSApp.terminate(nil)
                return
            }
        }
        DistributedNotificationCenter.default().addObserver(self, selector: #selector(onActivateExistingInstance), name: Notification.Name("gg.tokenborn.activate"), object: nil)
        // Seamless one-time UserDefaults migration from legacy bundle ID
        if !UserDefaults.standard.bool(forKey: "tb_migrated_v1"),
           let legacy = UserDefaults(suiteName: "local.tokenborn.menuknight") {
            for k in ["tb_privacy_consented", "tb_lang", "tb_sound", "tb_notify", "tb_paused"] {
                if UserDefaults.standard.object(forKey: k) == nil, let v = legacy.object(forKey: k) {
                    UserDefaults.standard.set(v, forKey: k)
                }
            }
            UserDefaults.standard.set(true, forKey: "tb_migrated_v1")
        }
        isPausedByUser = UserDefaults.standard.bool(forKey: "tb_paused")
        NSApp.setActivationPolicy(.accessory)
        if CommandLine.arguments.contains("--follow-level"), saved.selectedTier != nil, !storageBlocked {
            saved.selectedTier = nil
            persist()
        }
        if let resDir = Bundle.main.resourceURL {
            guard frames.count == KnightAtlas.levels.count-5 else {
                let alert = NSAlert()
                alert.messageText = "角色资源不完整，请重新安装 TokenBorn"
                alert.runModal()
                NSApp.terminate(nil)
                return
            }
            for t in KnightAtlas.levels.indices {
                if t>=6, let icon = NSImage(data:frames[t-5]) {
                    let w = icon.size.width * 20 / icon.size.height
                    icon.size = NSSize(width:w,height:20)
                    tierIcons.append(icon)
                    if let idleImg = NSImage(contentsOf: resDir.appendingPathComponent("icon_idle_tier_\(t).png")) {
                        idleImg.size = NSSize(width: 20, height: 20)
                        idleImg.isTemplate = false
                        idleTierIcons.append(idleImg)
                    } else {
                        idleTierIcons.append(icon)
                    }
                    continue
                }
                if let img = NSImage(contentsOf: resDir.appendingPathComponent("icon_tier_\(t).png")) {
                    img.size = NSSize(width: 20, height: 20)
                    img.isTemplate = false
                    tierIcons.append(img)
                }
                if let idleImg = NSImage(contentsOf: resDir.appendingPathComponent("icon_idle_tier_\(t).png")) {
                    idleImg.size = NSSize(width: 20, height: 20)
                    idleImg.isTemplate = false
                    idleTierIcons.append(idleImg)
                }
            }
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let btn = statusItem.button {
            btn.image = NSImage(size: NSSize(width:22,height:22))
            iconView.image = renderKnightIcon(tier: displayTier())
            iconView.wantsLayer = true
            btn.imagePosition = .imageLeading
            btn.title = ""
            btn.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)
            btn.target = self
            btn.action = #selector(handleStatusClick(_:))
            btn.sendAction(on: [.leftMouseUp, .rightMouseUp])

            // Add invisible hover tracking overlay so hovering directly opens the popover!
            let overlay = HoverStatusView(frame: btn.bounds)
            overlay.autoresizingMask = [.width, .height]
            overlay.onMouseEntered = { [weak self] in
                guard let self = self else { return }
                self.outsideTicks = 0
                if !self.popover.isShown {
                    self.openPopover()
                    self.openedOnHover = self.popover.isShown
                }
            }
            btn.addSubview(overlay)
            overlay.addSubview(iconView)
            positionIcon()
            self.hoverOverlay = overlay
        }

        let sysLang = (Locale.preferredLanguages.first ?? "en").replacingOccurrences(of: "\"", with: "")
        let userLang = (UserDefaults.standard.string(forKey: "tb_lang") ?? "auto").replacingOccurrences(of: "\"", with: "")
        let soundOn = UserDefaults.standard.object(forKey: "tb_sound") as? Bool ?? false
        let notifyOn = UserDefaults.standard.object(forKey: "tb_notify") as? Bool ?? true
        // Existing users with an existing ledger are auto-consented; brand-new installs see first-launch privacy consent
        if UserDefaults.standard.object(forKey: "tb_privacy_consented") == nil {
            let hasExisting = FileManager.default.fileExists(atPath: storeURL.path)
            if hasExisting { UserDefaults.standard.set(true, forKey: "tb_privacy_consented") }
        }
        privacyConsented = UserDefaults.standard.bool(forKey: "tb_privacy_consented")
        let langScript = WKUserScript(source: "window.__SYS_LANG=\"\(sysLang)\";window.__USER_LANG=\"\(userLang)\";window.__SOUND_ON=\(soundOn);window.__NOTIFY_ON=\(notifyOn);window.__PRIVACY_OK=\(privacyConsented);window.__PAUSED=\(isPausedByUser);", injectionTime: .atDocumentStart, forMainFrameOnly: true)
        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        config.userContentController.addUserScript(langScript)
        config.userContentController.addUserScript(art)
        config.userContentController.add(self, name: "host")
        let vc = NSViewController()
        let rect = NSRect(x: 0, y: 0, width: 400, height: 670)
        vc.view = NSView(frame: rect)

        webView = WKWebView(frame: rect, configuration: config)
        webView.autoresizingMask = [.width, .height]
        webView.setValue(false, forKey: "drawsBackground")
        vc.view.addSubview(webView)

        popover = NSPopover()
        popover.contentSize = rect.size
        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self
        popover.contentViewController = vc

        if let resDir = Bundle.main.resourceURL {
            let panelURL = resDir.appendingPathComponent("panel.html")
            webView.loadFileURL(panelURL, allowingReadAccessTo: resDir)
        }

        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(appsChanged), name: name, object: nil)
        }
        if privacyConsented && !isPausedByUser {
            startScanTimer()
            runScan()
        } else if isPausedByUser {
            statusItem.button?.title = " ⏸"
        }
        registerPowerObservers()

        // Pop open once on launch so user sees the panel immediately
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.openPopover()
        }
    }

    private var activeLogs: [String:Int64] = [:]
    private var watchTimer: Timer?
    private var logStream: FSEventStreamRef?
    private var pendingLogScan: Timer?
    private var lastScanStart = -Double.infinity
    private var needsFullScan = false
    private func stopScanTimers() {
        pendingLogScan?.invalidate(); pendingLogScan = nil
        scanTimer?.invalidate(); scanTimer = nil
        watchTimer?.invalidate(); watchTimer = nil
        if let stream = logStream {
            FSEventStreamStop(stream)
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
            logStream = nil
        }
    }

    private func scheduleLogScan(activeOnly:Bool=false) {
        guard privacyConsented, !isPausedByUser else { return }
        if !activeOnly { needsFullScan = true }
        guard !isPausedForSleep, pendingLogScan == nil else { return }
        let delay = max(0.25, 5 - (ProcessInfo.processInfo.systemUptime - lastScanStart))
        pendingLogScan = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            self?.pendingLogScan = nil
            self?.runScan(activeOnly:self?.needsFullScan == false)
        }
    }
    private func watchLogs() {
        guard privacyConsented, !isPausedByUser, logStream == nil else { return }
        let home = FileManager.default.homeDirectoryForCurrentUser
        let paths = [".codex/sessions",".codex/archived_sessions",".claude/projects",
            ".gemini/antigravity/brain",".cursor/projects",".gemini/tmp",
            ".local/share/opencode/storage/message","Library/Application Support/Grok Bot/sand-client-persistence",
            "Library/Application Support/Claude/plan-usage-history.json", ".claude.json"].map { home.appendingPathComponent($0).path }
        var context = FSEventStreamContext(version: 0, info: Unmanaged.passUnretained(self).toOpaque(), retain: nil, release: nil, copyDescription: nil)
        guard let stream = FSEventStreamCreate(nil, { _, info, count, paths, flags, _ in
            guard let info = info else { return }
            let names = paths.assumingMemoryBound(to: UnsafePointer<CChar>.self)
            for i in 0..<count {
                let path = String(cString: names[i])
                if flags[i] & UInt32(kFSEventStreamEventFlagMustScanSubDirs) != 0 ||
                    path.hasSuffix(".jsonl") || path.hasSuffix(".json") || path.hasSuffix(".blob") {
                    Unmanaged<HostAppDelegate>.fromOpaque(info).takeUnretainedValue().scheduleLogScan()
                    break
                }
            }
        }, &context, paths as CFArray, FSEventStreamEventId(kFSEventStreamEventIdSinceNow), 0.45,
        FSEventStreamCreateFlags(kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagNoDefer)) else { return }
        FSEventStreamSetDispatchQueue(stream, .main)
        if FSEventStreamStart(stream) { logStream = stream }
        else { FSEventStreamInvalidate(stream); FSEventStreamRelease(stream) }
    }
    @objc func appsChanged(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in self?.scheduleLogScan() }
    }
    func startScanTimer() {
        watchLogs()
        watchTimer?.invalidate()
        watchTimer = Timer.scheduledTimer(withTimeInterval: 2.0,repeats:true) { [weak self] _ in
            guard let self = self, !self.scanBusy, self.pendingLogScan == nil else { return }
            for (path,length) in self.activeLogs {
                var st = stat()
                if lstat(path,&st) != 0 || st.st_size != length {
                    self.scheduleLogScan(activeOnly:true)
                    return
                }
            }
        }
        watchTimer?.tolerance = 0.2
        scanTimer?.invalidate()
        // Reconcile missing events, CLI-only sources, reset deadlines and day changes.
        let delay = logStream == nil ? 5.0 : 60.0
        scanTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: true) { [weak self] _ in
            self?.runScan()
        }
    }

    func registerPowerObservers() {
        let wsnc = NSWorkspace.shared.notificationCenter
        wsnc.addObserver(self, selector: #selector(onSystemSleepOrLock), name: NSWorkspace.screensDidSleepNotification, object: nil)
        wsnc.addObserver(self, selector: #selector(onSystemSleepOrLock), name: NSWorkspace.willSleepNotification, object: nil)
        wsnc.addObserver(self, selector: #selector(onSystemWakeOrUnlock), name: NSWorkspace.screensDidWakeNotification, object: nil)
        wsnc.addObserver(self, selector: #selector(onSystemWakeOrUnlock), name: NSWorkspace.didWakeNotification, object: nil)

        let dnc = DistributedNotificationCenter.default()
        dnc.addObserver(self, selector: #selector(onSystemSleepOrLock), name: Notification.Name("com.apple.screenIsLocked"), object: nil)
        dnc.addObserver(self, selector: #selector(onSystemWakeOrUnlock), name: Notification.Name("com.apple.screenIsUnlocked"), object: nil)
    }

    @objc func onSystemSleepOrLock() {
        guard !isPausedForSleep else { return }
        isPausedForSleep = true
        pendingLogScan?.invalidate(); pendingLogScan = nil
        scanTimer?.invalidate()
        scanTimer = nil
        watchTimer?.invalidate(); watchTimer = nil
        iconView.layer?.removeAnimation(forKey: "work")
        lastIcon = ""
        hoverCloseTimer?.invalidate()
        hoverCloseTimer = nil
        if popover.isShown { popover.performClose(nil) }
    }

    @objc func onSystemWakeOrUnlock() {
        guard isPausedForSleep else { return }
        isPausedForSleep = false
        guard privacyConsented, !isPausedByUser else { return }
        refreshPlan = true
        startScanTimer()
        runScan()
    }

    func currentLevel() -> Int {
        var rem = max(0, saved.claimed.reduce(0, +))
        let bands: [(Int, Int, Int)] = [
            (1, 50, 1_000_000),
            (50, 100, 2_000_000),
            (100, 200, 5_000_000),
            (200, 400, 15_000_000),
            (400, 700, 40_000_000),
            (700, 1_000_000_000, 100_000_000)
        ]
        for (a, b, step) in bands {
            let cap = (b - a) * step
            if rem < cap { return a + rem / step }
            rem -= cap
        }
        return 1
    }

    func currentTier() -> Int {
        let lv = currentLevel()
        let tiers = KnightAtlas.levels
        var idx = 0
        for (i, t) in tiers.enumerated() where lv >= t { idx = i }
        return idx
    }

    func displayTier() -> Int {
        let maxT = currentTier()
        if let sel = saved.selectedTier, sel >= 0, sel <= maxT {
            return sel
        }
        return maxT
    }

    func renderKnightIcon(tier: Int, working: Bool = false, away: Bool = false, phase: Int = 0) -> NSImage? {
        let useIdle = !working || away
        let pool = (useIdle && !idleTierIcons.isEmpty) ? idleTierIcons : tierIcons
        guard !pool.isEmpty else { return nil }
        let idx = min(max(0, tier), pool.count - 1)
        let baseImg = pool[idx]

        let canvasSize = NSSize(width: 22, height: 22)
        let out = NSImage(size: canvasSize)
        out.lockFocus()

        let bobY: CGFloat = (working && !away && phase % 2 == 1) ? 1.5 : 0.0
        let alpha: CGFloat = away ? 0.65 : 1.0
        baseImg.draw(
            in: NSRect(x: (22-baseImg.size.width)/2, y: 0.5 + bobY, width: baseImg.size.width, height: 20),
            from: NSRect(x: 0, y: 0, width: baseImg.size.width, height: baseImg.size.height),
            operation: .sourceOver,
            fraction: alpha
        )

        out.unlockFocus()
        out.isTemplate = false
        return out
    }

    @objc func handleStatusClick(_ sender: Any?) {
        if let ev = NSApp.currentEvent,
           ev.type == .rightMouseUp || (ev.type == .leftMouseUp && ev.modifierFlags.contains(.control)) {
            showContextMenu()
            return
        }
        if openedOnHover && !evolutionPlaying {
            if !popover.isShown { openPopover() }
            openedOnHover = false
            hoverCloseTimer?.invalidate()
            webView.evaluateJavaScript("window.showLooks?.()")
            return
        }
        togglePopover(sender)
    }

    func resolvedLangCode() -> String {
        let pref = UserDefaults.standard.string(forKey: "tb_lang") ?? "auto"
        if ["zh-CN", "zh-TW", "en", "ja", "ko"].contains(pref) { return pref }
        let s = (Locale.preferredLanguages.first ?? "en").lowercased()
        if s.hasPrefix("zh") {
            return (s.contains("hant") || s.contains("tw") || s.contains("hk") || s.contains("mo")) ? "zh-TW" : "zh-CN"
        }
        if s.hasPrefix("ja") { return "ja" }
        if s.hasPrefix("ko") { return "ko" }
        return "en"
    }

    func showContextMenu() {
        openedOnHover = false
        if popover.isShown { popover.performClose(nil) }
        guard let btn = statusItem.button else { return }
        let lc = resolvedLangCode()
        let mTxt: (String, String, String, String) = {
            switch lc {
            case "zh-TW": return ("立即重新整理", "開機自動啟動", "跳過進化動畫", "結束 TokenBorn")
            case "en":    return ("Refresh Now", "Launch at Login", "Skip Evolution", "Quit TokenBorn")
            case "ja":    return ("今すぐ更新", "ログイン時に起動", "進化演出をスキップ", "TokenBorn を終了")
            case "ko":    return ("지금 새로고침", "로그인 시 자동 실행", "진화 연출 건너뛰기", "TokenBorn 종료")
            default:      return ("立即刷新", "开机自启动", "跳过进化动画", "退出 TokenBorn")
            }
        }()
        let menu = NSMenu()
        if evolutionPlaying {
            let skip = NSMenuItem(title: mTxt.2, action: #selector(skipEvolution), keyEquivalent: "")
            skip.target = self
            menu.addItem(skip)
            menu.addItem(.separator())
        }
        let refreshItem = NSMenuItem(title: mTxt.0, action: #selector(menuRefresh), keyEquivalent: "r")
        refreshItem.target = self
        menu.addItem(refreshItem)
        let agItem=NSMenuItem(title:googleBusy ? (zh ? "Antigravity 同步中…" : "Syncing Antigravity…") : (googleInstalled ? (zh ? "刷新 Antigravity 额度" : "Refresh Antigravity") : (zh ? "接入 Antigravity 额度…" : "Connect Antigravity…")),action:googleBusy ? nil : #selector(connectGoogleQuota),keyEquivalent:"")
        agItem.target=self
        menu.addItem(agItem)
        quotaMenu(menu)

        let autoItem = NSMenuItem(title: mTxt.1, action: #selector(menuToggleLaunchAtLogin), keyEquivalent: "")
        autoItem.target = self
        autoItem.state = isLaunchAtLoginEnabled() ? .on : .off
        menu.addItem(autoItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: mTxt.3, action: #selector(menuQuit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: btn.bounds.height + 4), in: btn)
    }

    private var googleBusy = false
    private var lastGoogleAttempt:TimeInterval = -.infinity
    private var googleInstalled:Bool {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return ["/Applications/Gemini.app/Contents/Helpers/agy",
                home.appendingPathComponent("Applications/Gemini.app/Contents/Helpers/agy").path,
                home.appendingPathComponent("Library/Application Support/TokenBorn/GoogleCLI/agy").path,
                home.appendingPathComponent(".local/bin/agy").path,
                home.appendingPathComponent(".gemini/antigravity-cli/bin/agy").path,
                "/opt/homebrew/bin/agy","/usr/local/bin/agy"].contains(where: FileManager.default.isExecutableFile(atPath:))
    }

    @objc private func connectGoogleQuota() {
        if !privacyConsented {
            openPopover()
            callJS("window.showPrivacyConsent")
            return
        }
        if googleInstalled { requestGoogle(explicit:true); return }
        let alert=NSAlert()
        alert.messageText=zh ? "接入 Antigravity 额度" : "Connect Antigravity usage"
        alert.informativeText=zh ? "从 Google 下载官方 agy 1.5.32（约 103 MB），仅放在 TokenBorn 的数据目录。将使用 Google 当前登录定期联网查询模型组额度。" : "Download Google's signed agy 1.5.32 (103 MB) for TokenBorn only. It will use the active Google session to check model-group quotas periodically."
        alert.addButton(withTitle:zh ? "下载并接入" : "Connect")
        alert.addButton(withTitle:zh ? "取消" : "Cancel")
        if alert.runModal() == .alertFirstButtonReturn { requestGoogle(explicit:true,install:true) }
    }

    private func requestGoogle(explicit:Bool=false, install:Bool=false, visible:Bool=false) {
        guard privacyConsented, !isPausedByUser, !googleBusy, !isPausedForSleep, let dir=Bundle.main.resourceURL else {return}
        let uptime=ProcessInfo.processInfo.systemUptime
        guard install || uptime-lastGoogleAttempt >= (explicit ? 8 : 60) else {return}
        guard install || googleInstalled else {return}
        let product=lastReading?.products.first(where:{$0.key=="antigravity"})
        let now=Date().timeIntervalSince1970
        let age=now-(product?.updated ?? 0)
        let delay:Double = visible ? 120 : 360
        if !explicit && !install {
            if let p=product, !p.stale, !p.windows.isEmpty, age>=0, age<delay {return}
            if uptime-lastGoogleAttempt < delay {return}
        }
        guard let interpreter = UsageWorker.resolvePython() else {
            worker.pythonMissing = true
            reportFailure()
            return
        }
        googleBusy=true
        lastGoogleAttempt=uptime
        let epoch=dataEpoch
        let script=dir.appendingPathComponent("scan_agents.py").path
        DispatchQueue.global(qos:.utility).async { [weak self] in
            func invoke(_ flag:String) -> Bool {
                let proc=Process()
                proc.executableURL=interpreter
                proc.arguments=["-I","-B","-S",script,flag]
                proc.qualityOfService = .background
                proc.standardInput=FileHandle.nullDevice
                proc.standardOutput=FileHandle.nullDevice
                proc.standardError=FileHandle.nullDevice
                do {try proc.run(); setpriority(PRIO_PROCESS, UInt32(proc.processIdentifier), 15); proc.waitUntilExit();return proc.terminationStatus==0}
                catch {return false}
            }
            let ready = !install || invoke("--ag-install")
            let ok = ready && invoke("--ag-update")
            DispatchQueue.main.async { [weak self] in
                guard let self=self, self.dataEpoch == epoch else {return}
                self.googleBusy=false
                self.runScan()
                if install && !ready {
                    let alert=NSAlert()
                    alert.messageText=self.zh ? "Google 组件下载或校验失败，请稍后重试。" : "Could not download or verify the Google helper."
                    alert.runModal()
                } else if install && ok { self.openPopover() }
            }
        }
    }

    @objc func menuRefresh() {
        requestGoogle(explicit:true)
        refreshPlan = true
        runScan()
        checkForUpdates(force: true)
    }

    @objc func menuToggleLaunchAtLogin() {
        setLaunchAtLogin(!isLaunchAtLoginEnabled())
    }

    @objc func menuQuit() {
        NSApp.terminate(nil)
    }

    func showEvolutionOverlay(oldLv: Int, newLv: Int, oldTier: Int, newTier: Int, preview: Bool = false) {
        guard oldTier>=0, newTier>oldTier, newTier<KnightAtlas.levels.count else { return }
        if popover.isShown { popover.performClose(nil) }
        endOverlay()

        guard let screen = NSScreen.main,
              let resDir = Bundle.main.resourceURL else { return }
        let frame = screen.frame

        let win = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.level = .screenSaver
        win.ignoresMouseEvents = true
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]

        let cfg = WKWebViewConfiguration()
        cfg.userContentController.addUserScript(art)
        cfg.userContentController.add(self, name: "evolution")
        cfg.userContentController.addUserScript(WKUserScript(
            source: "window.__SOUND_ON=\(UserDefaults.standard.bool(forKey: "tb_sound"));window.__EVO={oldLv:\(oldLv),newLv:\(newLv),oldTier:\(oldTier),newTier:\(newTier),preview:\(preview),reduced:\(NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)};",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))
        cfg.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: NSRect(origin: .zero, size: frame.size), configuration: cfg)
        wv.autoresizingMask = [.width, .height]
        wv.setValue(false, forKey: "drawsBackground")
        win.contentView = wv

        let baseURL = resDir.appendingPathComponent("evolution.html")
        wv.loadFileURL(baseURL, allowingReadAccessTo: resDir)

        win.orderFrontRegardless()
        self.supernovaWindow = win

        evolutionPlaying = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.8 * Double(newTier-oldTier) + 3) { [weak self, weak win] in
            if let win = win, self?.supernovaWindow === win { self?.endOverlay() }
        }
    }

    func showSupernovaOverlay(oldLv: Int, newLv: Int, gain: Int, tier: Int) {
        if popover.isShown { popover.performClose(nil) }
        endOverlay()

        guard let screen = NSScreen.main,
              let resDir = Bundle.main.resourceURL else { return }
        let frame = screen.frame

        let win = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.level = .screenSaver
        win.ignoresMouseEvents = true
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]

        let cfg = WKWebViewConfiguration()
        cfg.userContentController.addUserScript(art)
        cfg.userContentController.add(self, name: "supernova")
        cfg.userContentController.addUserScript(WKUserScript(
            source: "window.__SOUND_ON=\(UserDefaults.standard.bool(forKey: "tb_sound"));window.__SN={old:\(oldLv),new:\(newLv),gain:\(gain),tier:\(tier)};",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))
        cfg.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: NSRect(origin: .zero, size: frame.size), configuration: cfg)
        wv.autoresizingMask = [.width, .height]
        wv.setValue(false, forKey: "drawsBackground")
        win.contentView = wv

        let baseURL = resDir.appendingPathComponent("supernova.html")
        wv.loadFileURL(baseURL, allowingReadAccessTo: resDir)

        win.orderFrontRegardless()
        self.supernovaWindow = win

        // Timed haptic rumble synced to climb -> meteor slam (2.15s) -> second wave (2.57s)!
        triggerHaptic(.generic)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.95) { [weak self] in self?.triggerHaptic(.alignment) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.15) { [weak self] in self?.triggerHaptic(.levelChange) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.57) { [weak self] in self?.triggerHaptic(.levelChange) }

        // Safety cleanup timer
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.3) { [weak self, weak win] in
            if let win = win, self?.supernovaWindow === win {
                self?.endOverlay()
            }
        }
    }

    @objc func onActivateExistingInstance() {
        DispatchQueue.main.async { [weak self] in
            self?.openPopover()
        }
    }

    @objc func togglePopover(_ sender: Any?) {
        if evolutionPlaying { endOverlay(); return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            openPopover()
        }
    }

    func alignPopoverUnderStatusItem() {
        guard popover.isShown,
              let btn = statusItem.button,
              let btnWin = btn.window,
              let popWin = popover.contentViewController?.view.window else { return }
        let screen = btnWin.screen ?? NSScreen.main
        let vf = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let btnRect = btnWin.frame
        let popSize = popWin.frame.size
        let rawX = btnRect.midX - popSize.width / 2.0
        let x = min(max(vf.minX + 8, rawX), vf.maxX - popSize.width - 8)
        let y = btnRect.minY - popSize.height - 4
        if abs(popWin.frame.origin.x - x) > 6 || abs(popWin.frame.origin.y - y) > 6 {
            popWin.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }

    func popoverDidShow(_ notification: Notification) {
        if webReady { callJS("window.setPanelVisible", [true]) }
    }

    func popoverDidClose(_ notification: Notification) {
        openedOnHover = false
        hoverCloseTimer?.invalidate()
        hoverCloseTimer = nil
        if webReady { callJS("window.setPanelVisible", [false]) }
        renderMenuBarVisual()
    }

    func openPopover() {
        openedOnHover = false
        guard !evolutionPlaying else { return }
        if let btn = statusItem.button {
            btn.layoutSubtreeIfNeeded()
            refreshPlan = true
            runScan()
            checkForUpdates()
            if !popover.isShown {
                popover.show(relativeTo: btn.bounds, of: btn, preferredEdge: .minY)
            }
            if webReady, let cached = lastReading { sendPanel(cached) }
            alignPopoverUnderStatusItem()
            DispatchQueue.main.async { [weak self] in self?.alignPopoverUnderStatusItem() }
            NSApp.activate(ignoringOtherApps: true)
            if privacyConsented { startHoverWatch() }
        }
    }

    func startHoverWatch() {
        hoverCloseTimer?.invalidate()
        outsideTicks = 0
        hoverCloseTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }
            guard self.popover.isShown else {
                self.openedOnHover = false
                timer.invalidate()
                self.hoverCloseTimer = nil
                return
            }
            if !self.privacyConsented {
                self.outsideTicks = 0
                return
            }
            let mouse = NSEvent.mouseLocation
            var inside = false

            // Check top status bar button area (with generous bridge padding downward into popover)
            if let btn = self.statusItem.button, let btnWin = btn.window {
                let btnRect = btnWin.frame.insetBy(dx: -8, dy: -16)
                if btnRect.contains(mouse) { inside = true }
            }
            // Check popover window area
            if let popWin = self.popover.contentViewController?.view.window {
                if popWin.frame.insetBy(dx: -10, dy: -10).contains(mouse) { inside = true }
            }

            if inside {
                self.outsideTicks = 0
            } else {
                self.outsideTicks += 1
                // Close gracefully ~0.45s after cursor leaves both top icon and popover
                if self.outsideTicks >= 3 {
                    self.openedOnHover = false
                    self.popover.performClose(nil)
                    timer.invalidate()
                    self.hoverCloseTimer = nil
                }
            }
        }
    }

    private static let allowedOpenHosts: Set<String> = [
        "github.com", "x.com", "twitter.com",
        "instagram.com", "www.instagram.com",
        "tiktok.com", "www.tiktok.com",
        "facebook.com", "www.facebook.com",
        "threads.net", "www.threads.net"
    ]

    private func isAllowedExternalURL(_ urlStr: String) -> URL? {
        guard let u = URL(string: urlStr),
              u.scheme?.lowercased() == "https",
              let host = u.host?.lowercased(), !host.isEmpty,
              Self.allowedOpenHosts.contains(host) else { return nil }
        return u
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame else { return }
        if message.name == "supernova" || message.name == "evolution" {
            guard let source = message.webView, source === supernovaWindow?.contentView else { return }
            if let event = message.body as? [String: Any] {
                if event["impact"] != nil { triggerHaptic(.levelChange); return }
                if event["beat"] != nil { triggerHaptic(.alignment); return }
            }
            endOverlay()
            return
        }
        if message.name == "toast" {
            guard let source = message.webView, source === toastWindow?.contentView else { return }
            closeToastOverlay()
            return
        }
        guard message.name == "host",
              message.webView === self.webView,
              let resDir = Bundle.main.resourceURL,
              let pageURL = message.frameInfo.request.url,
              pageURL.isFileURL,
              pageURL.resolvingSymlinksInPath().path.precomposedStringWithCanonicalMapping
                .hasPrefix(resDir.resolvingSymlinksInPath().path.precomposedStringWithCanonicalMapping + "/"),
              let dict = message.body as? [String: Any] else { return }
        if let ev = dict["evolution"] as? [String: Any],
           let o = ev["oldLv"] as? Int,
           let n = ev["newLv"] as? Int,
           let ot = ev["oldTier"] as? Int,
           let nt = ev["newTier"] as? Int {
            showEvolutionOverlay(oldLv: o, newLv: n, oldTier: ot, newTier: nt)
        }
        if let sn = dict["supernova"] as? [String: Any],
           let o = sn["oldLv"] as? Int,
           let n = sn["newLv"] as? Int,
           let g = sn["gain"] as? Int {
            let t = (sn["tier"] as? Int) ?? displayTier()
            showSupernovaOverlay(oldLv: o, newLv: n, gain: g, tier: t)
        }
        if dict["ready"] != nil {
            webReady = true
            if privacyConsented && !isPausedByUser {
                runScan()
                checkForUpdates()
            }
        }
        if dict["grantPrivacy"] != nil {
            triggerHaptic(.levelChange)
            privacyConsented = true
            UserDefaults.standard.set(true, forKey: "tb_privacy_consented")
            if !isPausedByUser {
                startScanTimer()
                runScan()
                checkForUpdates()
            }
        }
        if let urlStr = dict["openUrl"] as? String,
           let u = isAllowedExternalURL(urlStr) {
            NSWorkspace.shared.open(u)
        }
        if dict["close"] != nil {
            popover.performClose(nil)
        }
        if dict["quit"] != nil {
            NSApp.terminate(nil)
        }
        if dict["refresh"] != nil {
            if !privacyConsented {
                callJS("window.showPrivacyConsent")
                return
            }
            requestGoogle(explicit:true)
            refreshPlan = true
            triggerHaptic(.generic)
            runScan()
            checkForUpdates(force: true)
        }
        if dict["chooseQuotaImage"] != nil {
            chooseQuotaImage()
        }
        if dict["toggleLaunchAtLogin"] != nil {
            triggerHaptic(.levelChange)
            setLaunchAtLogin(!isLaunchAtLoginEnabled())
        }
        if let h = dict["haptic"] as? String {
            if h == "level" { triggerHaptic(.levelChange) }
            else if h == "align" { triggerHaptic(.alignment) }
            else { triggerHaptic(.generic) }
        }
        if let lang = dict["setLang"] as? String,
           ["auto", "zh-CN", "zh-TW", "en", "ja", "ko"].contains(lang) {
            triggerHaptic(.alignment)
            UserDefaults.standard.set(lang, forKey: "tb_lang")
        }
        if let snd = dict["setSound"] as? Bool {
            triggerHaptic(.alignment)
            UserDefaults.standard.set(snd, forKey: "tb_sound")
            if !snd, let overlay = supernovaWindow?.contentView as? WKWebView {
                overlay.evaluateJavaScript("window.__SOUND_ON=false; window.tbAudio?.stop(); void 0", completionHandler: nil)
            }
        }
        if let ntf = dict["setNotify"] as? Bool {
            triggerHaptic(.alignment)
            UserDefaults.standard.set(ntf, forKey: "tb_notify")
        }
        if let paused = dict["setPaused"] as? Bool {
            triggerHaptic(.alignment)
            isPausedByUser = paused
            UserDefaults.standard.set(paused, forKey: "tb_paused")
            if paused {
                stopScanTimers()
                statusItem.button?.title = " ⏸"
            } else if privacyConsented {
                startScanTimer()
                runScan()
            }
        }
        if dict["clearLocalData"] != nil {
            clearAllLocalData()
        }
        if let sp = dict["sharePoster"] as? [String: Any],
           let mode = sp["mode"] as? String,
           let b64 = sp["png"] as? String,
           let pngData = Data(base64Encoded: b64) {
            triggerHaptic(.levelChange)
            if mode == "copy" || mode == "open" {
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.setData(pngData, forType: .png)
                if let img = NSImage(data: pngData) { pb.writeObjects([img]) }
            }
            if mode == "save" {
                let rawPlat = (sp["platform"] as? String) ?? "card"
                let safePlat = String(rawPlat.filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }.prefix(24))
                let plat = safePlat.isEmpty ? "card" : safePlat
                let lvNum = max(1, min(999_999, (sp["lv"] as? Int) ?? 1))
                let fname = "TokenBorn_\(plat)_Lv\(lvNum).png"
                let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
                let fileURL = desktop.appendingPathComponent(fname)
                do {
                    try pngData.write(to: fileURL, options: .atomic)
                    NSWorkspace.shared.activateFileViewerSelecting([fileURL])
                    DispatchQueue.main.async {
                        self.callJS("window.tbShareDone", ["save", true, fname])
                    }
                } catch {
                    let dl = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first!
                    let fallback = dl.appendingPathComponent(fname)
                    if (try? pngData.write(to: fallback, options: .atomic)) != nil {
                        NSWorkspace.shared.activateFileViewerSelecting([fallback])
                        DispatchQueue.main.async {
                            self.callJS("window.tbShareDone", ["save", true, "Downloads/\(fname)"])
                        }
                    } else {
                        let msg = error.localizedDescription
                        DispatchQueue.main.async {
                            self.callJS("window.tbShareDone", ["save", false, msg])
                        }
                    }
                }
            }
            if mode == "open",
               let urlStr = sp["url"] as? String,
               let u = isAllowedExternalURL(urlStr) {
                NSWorkspace.shared.open(u)
            }
        }
        if let selTier = dict["selectTier"] as? Int {
            triggerHaptic(.levelChange)
            let maxT = currentTier()
            if selTier >= 0 && selTier < maxT {
                saved.selectedTier = selTier
            } else {
                saved.selectedTier = nil
            }
            persist()
            renderMenuBarVisual()
            runScan()
        }
        if let newBudget = dict["budget"] as? Int {
            triggerHaptic(.generic)
            saved.budget = min(1_000_000_000_000, max(1_000_000, newBudget))
            persist()
            runScan()
        }
        if let addGrok = dict["addGrok"] as? Int {
            triggerHaptic(.generic)
            guard (1...1_000_000_000).contains(addGrok) else { return }
            if saved.manual == nil { saved.manual = [] }
            saved.manual?.append(ManualEntry(ts: Date().timeIntervalSince1970, tokens: addGrok))
            persist()
            runScan()
        }
        if let idx = dict["setAgentIdx"] as? Int, idx >= 0, idx < 16 {
            triggerHaptic(.levelChange)
            var l5 = saved.limit5h ?? [80_000_000, 60_000_000, 80_000_000, 50_000_000]
            var lw = saved.limitWeek ?? [250_000_000, 200_000_000, 250_000_000, 150_000_000]
            while l5.count <= idx { l5.append(60_000_000) }
            while lw.count <= idx { lw.append(200_000_000) }
            if let v5 = dict["l5h"] as? Int, v5 > 0 { l5[idx] = v5 }
            if let vw = dict["lwk"] as? Int, vw > 0 { lw[idx] = vw }
            saved.limit5h = l5
            saved.limitWeek = lw
            persist()
            runScan()
        }
        if let h = dict["resize"] as? CGFloat, h > 300, h < 900 {
            let newSize = NSSize(width: 400, height: min(820, ceil(h)))
            if abs(popover.contentSize.height - newSize.height) > 2 {
                if let popWin = popover.contentViewController?.view.window {
                    let topY = popWin.frame.maxY
                    let curX = popWin.frame.origin.x
                    popover.contentSize = newSize
                    popWin.setFrameOrigin(NSPoint(x: curX, y: topY - popWin.frame.height))
                } else {
                    popover.contentSize = newSize
                    alignPopoverUnderStatusItem()
                }
            }
        }
        if let id = dict["claimID"] as? String {
            var ok = false
            if let offer = offered, offer.id == id, !storageBlocked,
               saved.collect(offer.totals, keys: offer.keys), persist() {
                ok = true
                offered = nil
                triggerHaptic(.levelChange)
                updateMenuBar(away: barAway, working: barWorking, rateSum: barRateSum, pending: 0, lowQuota: barLowQuota)
            }
            webView.evaluateJavaScript("window.claimDone(\(ok))")
            runScan()
        }
    }

    func triggerHaptic(_ pattern: NSHapticFeedbackManager.FeedbackPattern) {
        NSHapticFeedbackManager.defaultPerformer.perform(pattern, performanceTime: .now)
    }

    func updateMenuBar(away: Bool, working: Bool, rateSum: Int, pending: Int, lowQuota: (name: String, pct: Int)? = nil) {
        barAway = away
        barWorking = working
        barRateSum = rateSum
        barPending = pending
        barLowQuota = lowQuota

        renderMenuBarVisual()

    }

    private func positionIcon() {
        guard let btn = statusItem.button else { return }
        btn.layoutSubtreeIfNeeded()
        let cellRect = btn.cell?.imageRect(forBounds: btn.bounds) ?? .zero
        let x = cellRect.width > 0 ? cellRect.midX - 11 : 3
        iconView.frame = NSRect(x:round(x), y:round(btn.bounds.midY-11), width:22, height:22)
    }

    func formatCompactTokens(_ n: Int) -> String {
        if n >= 1_000_000_000 {
            return String(format: "%.2fB", Double(n) / 1e9)
        }
        if n >= 1_000_000 {
            return String(format: "%.1fM", Double(n) / 1e6)
        }
        return n < 1000 ? String(n) : "\(n / 1000)K"
    }

    func renderMenuBarVisual() {
        guard let btn = statusItem.button else { return }
        let streaming = barRateSum > 0
        let standing = (barWorking || streaming) && !barAway
        let hasPending = barPending >= 100_000

        let key = "\(displayTier())-\(standing)-\(streaming)-\(barAway)"
        if key != lastIcon {
            lastIcon = key
            iconView.image = renderKnightIcon(tier: displayTier(), working: standing, away: barAway)
            iconView.layer?.removeAnimation(forKey:"work")
            if streaming && !barAway {
                let bounce = CAKeyframeAnimation(keyPath:"transform.translation.y")
                bounce.values = [0,1.5,0]
                bounce.keyTimes = [0,0.5,1]
                bounce.calculationMode = .discrete
                bounce.duration = 1.5
                bounce.repeatCount = .infinity
                iconView.layer?.add(bounce,forKey:"work")
            }
        }
        // Freeze status item text/width while popover is open so macOS NSPopover never shifts left/right during absorb!
        guard !popover.isShown else { return }
        let textKey = "\(barAway)-\(streaming)-\(formatCompactTokens(streaming ? barRateSum : barPending))-\(hasPending)-\(String(describing: barLowQuota))"
        guard lastBarText != textKey else { return }
        lastBarText = textKey
        let font = NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .semibold)
        let dimColor = NSColor.secondaryLabelColor
        let greenColor = NSColor(calibratedRed: 0.25, green: 0.90, blue: 0.62, alpha: 1.0)
        let goldColor = NSColor(calibratedRed: 0.98, green: 0.76, blue: 0.22, alpha: 1.0)

        let title = NSMutableAttributedString()
        func append(_ s: String, _ color: NSColor) {
            title.append(NSAttributedString(string: s, attributes: [.foregroundColor: color, .font: font]))
        }

        if barAway {
            append(" zZ", dimColor)
        } else if streaming {
            append(" +\(formatCompactTokens(barRateSum))", greenColor)
        } else if hasPending {
            append(" +\(formatCompactTokens(barPending))", goldColor)
        }

        if !btn.attributedTitle.isEqual(to:title) { btn.attributedTitle = title }
        DispatchQueue.main.async { [weak self] in self?.positionIcon() }
    }

    func isNewerVersion(_ remote: String, than local: String) -> Bool {
        let r = remote.trimmingCharacters(in: CharacterSet(charactersIn: "vV ")).split(separator: ".").compactMap { Int($0) }
        let l = local.trimmingCharacters(in: CharacterSet(charactersIn: "vV ")).split(separator: ".").compactMap { Int($0) }
        let n = max(r.count, l.count)
        for i in 0..<n {
            let rv = i < r.count ? r[i] : 0
            let lv = i < l.count ? l[i] : 0
            if rv != lv { return rv > lv }
        }
        return false
    }

    func checkForUpdates(force: Bool = false) {
        guard privacyConsented, !isPausedByUser else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let minInterval: TimeInterval = force ? 30 : 3600
        guard now - lastUpdateCheck >= minInterval else { return }
        lastUpdateCheck = now
        let repo = (Bundle.main.object(forInfoDictionaryKey: "TBGitHubRepo") as? String) ?? "simonsong9955-pixel/TokenBorn"
        let currentVer = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0.0"
        guard !repo.isEmpty, let url = URL(string: "https://api.github.com/repos/\(repo)/releases/latest") else { return }
        var req = URLRequest(url: url, timeoutInterval: 8)
        req.setValue("TokenBorn-macOS/\(currentVer)", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { [weak self] data, resp, _ in
            guard let self = self,
                  let http = resp as? HTTPURLResponse, http.statusCode == 200,
                  let data = data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = obj["tag_name"] as? String,
                  let htmlUrl = obj["html_url"] as? String else { return }
            if self.isNewerVersion(tag, than: currentVer) {
                DispatchQueue.main.async {
                    self.latestReleaseInfo = (tag, htmlUrl)
                    self.callJS("window.setUpdateState", [true, tag, htmlUrl])
                }
            }
        }.resume()
    }

    func clearAllLocalData() {
        let zh = (Locale.preferredLanguages.first ?? "").lowercased().hasPrefix("zh")
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = zh ? "确认清空全部本地数据？" : "Clear all local TokenBorn data?"
        alert.informativeText = zh ? "将删除 ~/Library/Application Support/TokenBorn 下的本地统计库、骑士存档与连接会话（不会影响 Codex / Antigravity / Claude 原始日志）。清空后可重新开始或干净卸载。" : "This removes TokenBorn's local database, knight save, and cached sessions under ~/Library/Application Support/TokenBorn (your AI tools' original logs are untouched)."
        alert.addButton(withTitle: zh ? "清空并重置" : "Clear & Reset")
        alert.addButton(withTitle: zh ? "取消" : "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        dataEpoch += 1
        privacyConsented = false
        isPausedByUser = false
        scanBusy = false
        repeatScan = false
        googleBusy = false
        lastUpdateCheck = -.infinity
        if let p = worker.task, p.isRunning { p.terminate() }
        worker.task = nil; worker.input = nil; worker.output = nil
        pendingLogScan?.invalidate(); pendingLogScan = nil
        scanTimer?.invalidate(); scanTimer = nil
        watchTimer?.invalidate(); watchTimer = nil
        if let stream = logStream {
            FSEventStreamStop(stream)
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
            logStream = nil
        }
        if fileLock >= 0 {
            close(fileLock)
            fileLock = -1
        }
        // Remove LaunchAgent plist directly (avoid triggering runScan while clearing)
        try? FileManager.default.removeItem(at: launchAgentURL)
        // Remove entire ~/Library/Application Support/TokenBorn directory (including GoogleCLI)
        let appSup = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!.appendingPathComponent("TokenBorn")
        try? FileManager.default.removeItem(at: appSup)
        // Recreate storage dir and re-acquire lock for clean post-reset state
        try? FileManager.default.createDirectory(at: appSup, withIntermediateDirectories: true)
        fileLock = open(appSup.appendingPathComponent("state_v3.lock").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
        if fileLock >= 0 { _ = flock(fileLock, LOCK_EX | LOCK_NB) }
        // Remove UserDefaults preferences (current + legacy bundle ID)
        if let bid = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bid)
        }
        UserDefaults.standard.removePersistentDomain(forName: "local.tokenborn.menuknight")
        UserDefaults.standard.synchronize()
        isPausedByUser = false
        privacyConsented = false
        storageBlocked = false
        fresh = true
        offered = nil
        saved = SavedState(budget: 300_000_000, claimed: [0,0,0,0], grokManualMonth: 0, grokManualDay: 0, limit5h: nil, limitWeek: nil, selectedTier: nil, accounted: nil, manual: [])
        lastSaved = saved
        lastReading = nil
        triggerHaptic(.levelChange)
        DispatchQueue.main.async {
            self.webView.evaluateJavaScript("window.__PRIVACY_OK=false;try{localStorage.clear();}catch{};location.reload();", completionHandler: nil)
        }
    }

    func runScan(activeOnly:Bool=false) {
        if !privacyConsented { return }
        if storageBlocked { reportFailure(); return }
        if isPausedForSleep || isPausedByUser { return }
        if scanBusy { repeatScan = true; return }
        guard let scriptPath = Bundle.main.resourceURL?.appendingPathComponent("scan_agents.py").path,
              let input = try? JSONEncoder().encode(DiscoveryInput(manual: saved.manual ?? [], bundles:
                  NSWorkspace.shared.runningApplications.compactMap { $0.bundleIdentifier }, force:refreshPlan, activeOnly:activeOnly && !refreshPlan)) else { return }
        pendingLogScan?.invalidate(); pendingLogScan = nil
        needsFullScan = false
        lastScanStart = ProcessInfo.processInfo.systemUptime
        refreshPlan = false
        scanBusy = true
        let epoch = dataEpoch
        let reader = worker
        DispatchQueue.global(qos:.utility).async { [weak self] in
            let scan = reader.read(scriptPath,input)
            DispatchQueue.main.async {
                guard let host = self, host.dataEpoch == epoch else { return }
                host.scanBusy = false
                guard host.privacyConsented, !host.isPausedByUser else { return }
                if let scan = scan, !host.storageBlocked { host.deliverScan(scan) }
                else { host.reportFailure() }
                if host.repeatScan { host.repeatScan = false; host.runScan() }
            }
        }
    }

    func closeToastOverlay() {
        if let view = toastWindow?.contentView as? WKWebView {
            view.stopLoading()
            view.configuration.userContentController.removeScriptMessageHandler(forName: "toast")
        }
        toastWindow?.orderOut(nil)
        toastWindow = nil
    }

    func showToastOverlay(kind: String, agent: String, pct: Int, resetText: String) {
        closeToastOverlay()
        guard let screen = NSScreen.main, let resDir = Bundle.main.resourceURL else { return }
        let w: CGFloat = 376, h: CGFloat = 118
        let vf = screen.visibleFrame
        let rect = NSRect(x: vf.maxX - w - 12, y: vf.maxY - h - 10, width: w, height: h)
        let panel = NSPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]

        let cfg = WKWebViewConfiguration()
        cfg.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        cfg.userContentController.add(self, name: "toast")
        let lc = resolvedLangCode()
        let tier = displayTier()
        let toastPayload: [String: Any] = ["kind": kind, "agent": agent, "pct": pct, "resetText": resetText, "tier": tier, "lang": lc]
        let toastJson = (try? JSONSerialization.data(withJSONObject: toastPayload)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        let initJS = "window.__TOAST=\(toastJson);"
        cfg.userContentController.addUserScript(WKUserScript(source: initJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let wv = WKWebView(frame: NSRect(x: 0, y: 0, width: w, height: h), configuration: cfg)
        wv.setValue(false, forKey: "drawsBackground")
        panel.contentView = wv
        wv.loadFileURL(resDir.appendingPathComponent("toast.html"), allowingReadAccessTo: resDir)
        panel.orderFrontRegardless()
        self.toastWindow = panel
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.2) { [weak self, weak panel] in
            if self?.toastWindow === panel { self?.closeToastOverlay() }
        }
    }

    func deliverScan(_ scan: ScanResult) {
        let totals = scan.total, n = totals.count
        let keys = scan.agents?.map { $0.key } ?? []
        guard n >= 4, n <= 16, keys.count == n, Set(keys).count == n,
              [scan.month,scan.week,scan.win5h,scan.day,scan.recent].allSatisfy({ $0.count == n }),
              scan.active.count == n, totals.allSatisfy({ $0 >= 0 && $0 <= 1_000_000_000_000_000 }) else { reportFailure(); return }
        while saved.claimed.count < n { saved.claimed.append(0) }
        if saved.accounted == nil {
            // A missing source during migration must not turn old XP into new claims.
            for i in 0..<3 where saved.claimed[i] > 0 && totals[i] == 0 {
                reportFailure()
                return
            }
            guard !scan.warning else { reportFailure(); return }
            saved.migrate(totals,keys: keys,fresh: fresh)
            guard persist(), !storageBlocked else { return }
        }
        let gains = saved.unclaimed(totals,keys: keys)
        let rates = scan.recent.map { $0 * 60 / 45 }
        if offered?.totals != totals || offered?.keys != keys {
            offered = (UUID().uuidString,keys,totals)
        }
        let tip = scan.warning ? "部分记录不可用，保留已采集数据" : "TokenBorn"
        if statusItem.button?.toolTip != tip { statusItem.button?.toolTip = tip }

        // Detect lowest 5h quota (< 15%) for top bar alert & Duolingo-style floating toast notifications
        let notifyOn = UserDefaults.standard.object(forKey: "tb_notify") as? Bool ?? true
        var lowestAlert: (name: String, pct: Int)? = nil
        for product in scan.products where !product.stale {
            for win in product.windows where win.remaining < 15 {
                let pct = Int(win.remaining.rounded())
                if pct < (lowestAlert?.pct ?? 15) { lowestAlert = (product.title, pct) }
            }
            let grouped = product.key == "antigravity" || product.key == "gemini_app"
            let alertWindows = grouped ? product.windows : [product.windows.first(where: { $0.label.lowercased().contains("5h") || $0.label.contains("5小时") }) ?? product.windows.first].compactMap {$0}
            for w5 in alertWindows {
                let alertKey = grouped ? product.key + "/" + w5.label : product.key
                let alertTitle = grouped ? ((product.key == "gemini_app" ? "Gemini · " : "AG · ") + w5.label) : product.title
                let rem = w5.remaining
                let prev = last5hPct[alertKey]
                last5hPct[alertKey] = rem
                if notifyOn {
                    let nowTs = Date().timeIntervalSince1970
                    let secLeft = Int(w5.reset - nowTs)
                    let cycleKey = "\(alertKey)_\(Int(w5.reset / 300))"
                    if rem < 99 && w5.reset > nowTs {
                        pendingReset[alertKey] = (title: alertTitle, resetAt: w5.reset, cycleKey: cycleKey)
                    }
                    if rem < 10 && !lowAlerted.contains(alertKey) {
                        lowAlerted.insert(alertKey)
                        let rtxt = secLeft > 3600 ? "\(secLeft/3600)h\((secLeft%3600)/60)m" : (secLeft > 0 ? "\(max(1, secLeft/60))m" : "")
                        showToastOverlay(kind: "low", agent: alertTitle, pct: Int(rem.rounded()), resetText: rtxt)
                    } else if rem < 99 && secLeft > 30 && secLeft <= 600 && !alerted10m.contains(cycleKey) {
                        alerted10m.insert(cycleKey)
                        alerted30m.insert(cycleKey)
                        showToastOverlay(kind: "t10m", agent: alertTitle, pct: Int(rem.rounded()), resetText: "10m")
                    } else if rem < 99 && secLeft > 600 && secLeft <= 1800 && !alerted30m.contains(cycleKey) {
                        alerted30m.insert(cycleKey)
                        showToastOverlay(kind: "t30m", agent: alertTitle, pct: Int(rem.rounded()), resetText: "30m")
                    } else if rem >= 99 && (lowAlerted.contains(alertKey) || (prev != nil && prev! < 95)) && !revivedCycles.contains(cycleKey) {
                        lowAlerted.remove(alertKey)
                        pendingReset.removeValue(forKey: alertKey)
                        revivedCycles.insert(cycleKey)
                        showToastOverlay(kind: "revive", agent: alertTitle, pct: 100, resetText: "")
                    }
                }
            }
        }
        // Trigger 100% revive immediately when a tracked reset timestamp arrives (even if the expired window vanished from scan output)
        if notifyOn {
            let nowTs = Date().timeIntervalSince1970
            let dueKeys = pendingReset.filter { nowTs >= $0.value.resetAt }.map { $0.key }
            for key in dueKeys {
                if let info = pendingReset.removeValue(forKey: key) {
                    lowAlerted.remove(key)
                    if !revivedCycles.contains(info.cycleKey) {
                        revivedCycles.insert(info.cycleKey)
                        showToastOverlay(kind: "revive", agent: info.title, pct: 100, resetText: "")
                        if key.hasPrefix("antigravity/") || key.hasPrefix("gemini_app/") { requestGoogle(explicit: true) }
                    }
                }
            }
        }

        let nowAct = Date().timeIntervalSince1970
        let rateSum = rates.reduce(0, +)
        if rateSum > 0 || scan.active.contains(true) {
            lastAgentActiveAt = nowAct
        }
        let agentActive = (rateSum > 0) || (nowAct - lastAgentActiveAt < 180)
        let mouseIdle = CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: .mouseMoved)
        let keyIdle = CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: .keyDown)
        let idleSec = min(mouseIdle, keyIdle)
        let userActive = idleSec >= 0 && idleSec < 120
        let isWorking = agentActive || userActive
        let away = !popover.isShown && !agentActive && idleSec > 600 && idleSec < 86400 * 7
        let pending = gains.reduce(0,+)
        updateMenuBar(away: away, working: isWorking, rateSum: rateSum, pending: pending, lowQuota: lowestAlert)

        activeLogs = scan.watchPaths ?? [:]
        lastReading = scan
        if scan.products.contains(where:{$0.key=="antigravity" || $0.key=="gemini_app"}) { requestGoogle(visible:popover.isShown) }
        guard webReady, popover.isShown else { return }
        sendPanel(scan)
    }
    private func sendPanel(_ scan:ScanResult) {
        let totals = scan.total, n = totals.count
        let gains = saved.unclaimed(totals,keys:(scan.agents ?? []).map { $0.key })
        let rates = scan.recent.map { $0 * 60 / 45 }
        let win5hs = scan.win5h
        let away = false
        var l5h = saved.limit5h ?? [80_000_000, 60_000_000, 80_000_000, 50_000_000]
        var lwk = saved.limitWeek ?? [250_000_000, 200_000_000, 250_000_000, 150_000_000]
        while l5h.count < n { l5h.append(60_000_000) }
        while lwk.count < n { lwk.append(200_000_000) }


        let agentsPayload: [[String: String]] = (scan.agents ?? []).map {
            ["key": $0.key, "name": $0.name, "logo": $0.logo, "color": $0.color]
        }
        guard let productData = try? JSONEncoder().encode(scan.products + imageRecords),
              let productList = try? JSONSerialization.jsonObject(with: productData) else { return }
        let payload: [String: Any] = [
            "products": productList,
            "agents": agentsPayload,
            "budget": saved.budget,
            "claimed": saved.claimed,
            "month": scan.month,
            "week": scan.week,
            "win5h": win5hs,
            "reset5h": scan.reset5h,
            "resetWkHr": scan.resetWkHr,
            "exactRem5h": scan.exactRem5h,
            "exactRemWk": scan.exactRemWk,
            "limit5h": l5h,
            "limitWeek": lwk,
            "day": scan.day,
            "total": totals,
            "rate": rates,
            "usd": scan.usd,
            "active": scan.active,
            "daily": scan.daily.map { ["day": $0.day, "tokens": $0.tokens] },
            "daily30": (scan.daily30 ?? scan.daily).map { ["day": $0.day, "tokens": $0.tokens] },
            "away": away,
            "working": barWorking,
            "warning": scan.warning,
            "gains": gains,
            "grok": scan.grok ?? [:],
            "plans": (scan.plans ?? [:]).mapValues { p -> [String:Any] in
                ["name":p.name, "updated":p.updated, "stale":p.stale]
            },
            "claimID": offered?.id ?? "",
            "launchAtLogin": isLaunchAtLoginEnabled(),
            "selectedTier": saved.selectedTier ?? -1
        ]
        if let jsonData = try? JSONSerialization.data(withJSONObject: payload),
           let jsonStr = String(data: jsonData, encoding: .utf8) {
            webView.evaluateJavaScript("window.sync && window.sync(\(jsonStr));", completionHandler: nil)
        }
    }
}

let app = NSApplication.shared
let delegate = HostAppDelegate()
app.delegate = delegate
app.run()

import Vision
import ImageIO

enum QuotaImage {
    static func percentages(_ lines:[String]) -> [(String,Double)] {
        guard let regex=try? NSRegularExpression(pattern:#"(?<![0-9.,+-])([0-9]{1,3}(?:[.,][0-9]{1,2})?)\s*[%％]"#) else { return [] }
        var values:[(String,Double)]=[]
        for line in lines {
            for match in regex.matches(in:line,range:NSRange(line.startIndex...,in:line)) {
                guard let range=Range(match.range(at:1),in:line),
                      let n=Double(line[range].replacingOccurrences(of:",",with:".")), (0...100).contains(n) else { continue }
                values.append(("\(n)%   "+String(line.prefix(52)),n))
            }
        }
        return values
    }
    static func recognize(_ file:URL) -> [(String,Double)] {
        guard let source=CGImageSourceCreateWithURL(file as CFURL,nil),
              let image=CGImageSourceCreateThumbnailAtIndex(source,0,[
                kCGImageSourceThumbnailMaxPixelSize:4096,
                kCGImageSourceCreateThumbnailFromImageAlways:true,
                kCGImageSourceCreateThumbnailWithTransform:true] as CFDictionary) else { return [] }
        let request=VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages=["zh-Hans","en-US"]
        request.usesLanguageCorrection=false
        do { try VNImageRequestHandler(cgImage:image).perform([request]) } catch { return [] }
        return percentages(request.results?.compactMap { $0.topCandidates(1).first?.string } ?? [])
    }
}

extension HostAppDelegate {
    private var imageRecords: [ProductQuota] {
        get {
            guard let data=UserDefaults.standard.data(forKey:"tb_confirmed_quotas"),
                  let items=try? JSONDecoder().decode([ProductQuota].self,from:data) else { return [] }
            return items.filter { $0.key.hasPrefix("photo_") && $0.stale && $0.windows.count==1 && (0...100).contains($0.windows[0].remaining) }
        }
        set {
            UserDefaults.standard.set(try? JSONEncoder().encode(newValue),forKey:"tb_confirmed_quotas")
            if let scan=lastReading, popover.isShown { sendPanel(scan) }
        }
    }
    private var zh:Bool { resolvedLangCode().hasPrefix("zh") }
    private func quotaMenu(_ menu:NSMenu) {
        let choose=NSMenuItem(title:zh ? "从额度截图读取…" : "Read quota screenshot…",action:#selector(chooseQuotaImage),keyEquivalent:"")
        choose.target=self
        menu.addItem(choose)
        let items=imageRecords
        if !items.isEmpty {
            let parent=NSMenuItem(title:zh ? "移除截图记录" : "Remove snapshot",action:nil,keyEquivalent:"")
            let sub=NSMenu()
            for r in items {
                let remove=NSMenuItem(title:r.title,action:#selector(removeImageQuota(_:)),keyEquivalent:"")
                remove.target=self;remove.representedObject=r.key;sub.addItem(remove)
            }
            parent.submenu=sub;menu.addItem(parent)
        }
    }
    @objc private func removeImageQuota(_ item:NSMenuItem) {
        guard let id=item.representedObject as? String else {return}
        imageRecords=imageRecords.filter { $0.key != id }
    }
    @objc private func chooseQuotaImage() {
        NSApp.activate(ignoringOtherApps:true)
        let panel=NSOpenPanel()
        panel.allowedContentTypes=[.png,.jpeg,.heic,.tiff]
        panel.message=zh ? "请选择官方额度截图。仅在本机识别，不保存图片。" : "Select a usage screenshot. Recognition stays on this Mac. The image is not saved."
        guard panel.runModal() == .OK, let file=panel.url else {return}
        DispatchQueue.global(qos:.userInitiated).async { [weak self] in
            let matches=QuotaImage.recognize(file)
            DispatchQueue.main.async { [weak self] in self?.confirmQuota(matches) }
        }
    }
    private func confirmQuota(_ matches:[(String,Double)]) {
        let alert=NSAlert()
        NSApp.activate(ignoringOtherApps:true)
        if matches.isEmpty {
            alert.messageText=zh ? "未识别到百分比，请选择清晰的额度截图。" : "No percentage detected. Choose a clearer usage screenshot."
            alert.runModal();return
        }
        alert.messageText=zh ? "核对模型与额度" : "Confirm model and quota"
        alert.informativeText=zh ? "选择截图中的数字及其含义。仅保存确认的快照，同名记录会更新。不同周期请分别命名。" : "Select a percentage and its meaning. Same names replace previous snapshots. Use different names for different windows."
        let view=NSView(frame:NSRect(x:0,y:0,width:338,height:112))
        let model=NSTextField(frame:NSRect(x:0,y:84,width:338,height:24))
        model.placeholderString=zh ? "模型与周期，例如 Gemini Pro 周额度" : "Model and window, e.g. Gemini Pro weekly"
        let list=NSPopUpButton(frame:NSRect(x:0,y:55,width:338,height:26))
        for entry in matches.prefix(100) {list.addItem(withTitle:"\(list.numberOfItems+1). "+entry.0)}
        let meaning=NSPopUpButton(frame:NSRect(x:0,y:26,width:338,height:26))
        meaning.addItems(withTitles:zh ? ["请选择含义","剩余百分比","已用百分比"] : ["Select meaning","Remaining %","Used %"])
        let error=NSTextField(labelWithString:"");error.frame=NSRect(x:0,y:0,width:338,height:21);error.textColor = .systemRed
        for control in [model,list,meaning,error] {view.addSubview(control)}
        alert.accessoryView=view
        alert.addButton(withTitle:zh ? "保存快照" : "Save snapshot")
        alert.addButton(withTitle:zh ? "取消" : "Cancel")
        alert.window.initialFirstResponder=model
        while alert.runModal() == .alertFirstButtonReturn {
            let name=model.stringValue.trimmingCharacters(in:.whitespacesAndNewlines)
            guard !name.isEmpty, name.count<=32, !name.contains(where:{$0.isNewline}), meaning.indexOfSelectedItem>0, matches.indices.contains(list.indexOfSelectedItem) else {
                error.stringValue=zh ? "请填写 1～32 字名称并选择含义。" : "Enter 1–32 characters and select a meaning."
                continue
            }
            let pct=matches[list.indexOfSelectedItem].1
            let remaining=meaning.indexOfSelectedItem==1 ? pct : 100-pct
            var all=imageRecords
            let id=all.first(where:{$0.title==name})?.key ?? "photo_"+UUID().uuidString
            all.removeAll { $0.key==id }
            let now=Date()
            let fmt=DateFormatter();fmt.dateFormat="MM/dd HH:mm"
            all.append(ProductQuota(key:id,title:name,plan:zh ? "截图":"Image",source:zh ? "本机截图导入时间":"Imported locally",reason:"",updated:now.timeIntervalSince1970,stale:true,running:false,windows:[.init(label:fmt.string(from:now),remaining:remaining,reset:0)]))
            imageRecords=all
            openPopover()
            return
        }
    }
}
