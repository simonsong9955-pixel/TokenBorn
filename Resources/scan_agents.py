"""Local-only event ledger. Never persist prompt text, filenames or raw identifiers."""
import subprocess, datetime, json, os, time, hashlib, sqlite3, fcntl, math, shutil, platform
from pathlib import Path
STORE_DIR = Path.home() / 'Library/Application Support/TokenBorn'

USD_PER_M = {
    "codex": 0.72,
    "claude": 1.15,
    "antigravity": 0.58,
    "grokbot": 0.65,
    "cursor": 0.85,
    "gemini_cli": 0.55,
    "opencode": 0.80,
}

AGENT_META = {
    "codex": {"key": "codex", "name": "Codex", "logo": "logo_codex.png", "color": "#72dfc4"},
    "claude": {"key": "claude", "name": "Claude Code", "logo": "logo_claude.png", "color": "#faac7a"},
    "antigravity": {"key": "antigravity", "name": "Antigravity", "logo": "logo_antigravity.png", "color": "#69c6ff"},
    "grokbot": {"key": "grokbot", "name": "GrokBot", "logo": "logo_grokbot.png", "color": "#c59bff"},
    "cursor": {"key": "cursor", "name": "Cursor", "logo": "", "color": "#a78bfa"},
    "gemini_cli": {"key": "gemini_cli", "name": "Gemini CLI", "logo": "", "color": "#60a5fa"},
    "opencode": {"key": "opencode", "name": "OpenCode", "logo": "", "color": "#34d399"},
}

def digest(*args):
    return hashlib.sha256(json.dumps(args,sort_keys=True).encode()).hexdigest()

def stamp(v):
    if isinstance(v,str):
        v=datetime.datetime.fromisoformat(v.replace('Z','+00:00')).timestamp()
    if not isinstance(v,(float,int)) or not math.isfinite(v):
        raise ValueError('missing event time')
    if v>1e12: v/=1000
    if not 946684800 <= v < 4102444800: raise ValueError('invalid time')
    return v

def amount(u,*keys):
    vals=[u.get(k) or 0 for k in keys]
    if any(type(v)!=int or v<0 or v>10**12 for v in vals): raise ValueError('bad usage')
    return sum(vals)

def tokens(u):
    return amount(u,'input_tokens','output_tokens') or amount(u,'total_tokens')

CODEX_PLANS={v.lower():v for v in ('Free','Go','Plus','Pro','Team','Business','Enterprise','Edu')}
GOOGLE_PLANS={v.lower():v for v in ('Free','Plus','Pro','Ultra')}

# Display-only discovery: never append these products to the indexed XP ledger.
import concurrent.futures, re
PRODUCTS = {
 'codex':('Codex','codex','com.openai.codex','codex-cli'),
 'chatgpt':('ChatGPT','','com.openai.chat','com.openai.sky.cuaservice'),
 'claude':('Claude Code','claude','claude-code'),
 'claude_app':('Claude','claude','com.anthropic.claudefordesktop','claude desktop'),
 'antigravity':('Antigravity','antigravity','com.google.antigravity','agy'),
 'gemini_app':('Gemini','','com.google.geminimacos','gemini desktop'),
 'grokbot':('Grok Bot','','com.anysphere.sand','grokbot'),
 'grok':('Grok','grok'), 'cursor':('Cursor','cursor','com.todesktop.230313mzl4w4u92','cursor-agent'),
 'gemini_cli':('Gemini CLI','gemini','gemini'), 'opencode':('OpenCode','opencode'),
 'workbuddy':('WorkBuddy','workbuddy','com.tencent.workbuddy.mac','com.workbuddy.workbuddy'),
 'qwen':('Qwen','','com.qwen.chat'), 'tongyi':('千问','','com.alibaba.tongyi','qianwen'),
 'qwen_code':('Qwen Code','qwen-cloud','qwen-code'),
 'trae':('TRAE','','trae cn'), 'trae_solo':('TRAE SOLO','','cn.trae.solo.app','trae solo cn'),
 'copilot':('GitHub Copilot','copilot','copilot','github copilot for xcode'),
 'windsurf':('Windsurf','windsurf','com.exafunction.windsurf'),
 'kiro':('Kiro','kiro','kiro-cli'), 'warp':('Warp','warp','dev.warp.warp-stable'),
 'zed':('Zed','zed','dev.zed.zed'), 'ollama':('Ollama','ollama'), 'lmstudio':('LM Studio','','lm-studio'),
 'cherry':('Cherry Studio','','com.kangfenmao.cherry-studio'), 'jan':('Jan',''),
 'perplexity':('Perplexity','','ai.perplexity.mac'), 'comet':('Comet',''),
 'deepseek':('DeepSeek','deepseek'), 'kimi':('Kimi','kimi'), 'kimi_code':('Kimi Code','kimi','kimi-cli'),
 'doubao':('豆包','','doubao'), 'doubao_browser':('豆包浏览器','','doubao browser'),
 'yuanbao':('腾讯元宝','','yuanbao','元宝'), 'zhipu':('智谱清言','','智谱清言桌面版'),
 'manus':('Manus','manus'), 'codebuddy':('CodeBuddy','','codebuddy cn','codebuddy ide'),
 'aider':('Aider',''), 'goose':('Goose',''), 'cline':('Cline','clinepass'),
 'factory':('Droid','factory','factory'), 'augment':('Augment','augment','auggie'),
 'openclaw':('OpenClaw','','openclaw-gateway'), 'openmausbot':('OpenMausBot','','com.openmausbot.app','openmausbot','mausbot','openmaus'), 'mistral':('Le Chat','','mistral vibe'),
 'poe':('Poe','poe'), 'notion':('Notion AI','notion'), 'codex_atlas':('ChatGPT Atlas','','com.openai.atlas'),
 'tabby':('TabbyML','','tabbyml'), 'kilo':('Kilo Code','kilo','kilo'),
 'chatbox':('Chatbox','chatbox','chatbox ai'), 'msty':('Msty',''),
 'bolt':('Bolt AI','','boltai'), 'cici':('Cici',''), 'openwebui':('Open WebUI','','open-webui'),
 'muse':('Muse','','com.meta.endo','muse'),
}
ALIASES={a.casefold():k for k,(name,provider,*aliases) in PRODUCTS.items() for a in [name,*aliases]}
def running(bundles,paths):
    found={ALIASES[b.casefold()] for b in bundles if b.casefold() in ALIASES}
    for path in paths:
        path=path.strip()
        if '.app/' in path:
            base=path.split('.app/')[0].split('/')[-1].casefold()
            if base=='claude' and '/Resources/claude-code/' in path:base='claude-code'
            if base=='gemini':
                if path.endswith('/agy'):
                    found.add('antigravity')
                    found.add('gemini_app')
                    continue
                found.add('gemini_app')
                continue
        else:
            base=path.split('/')[-1].casefold()
            if base=='claude':base='claude-code'
            if base=='kimi':base='kimi-cli'
            if base=='qwen':base='qwen-code'
        if base in ALIASES:found.add(ALIASES[base])
    return found

_paths=None
def current_apps(bundles):
    global _paths
    now=time.monotonic()
    if _paths and now-_paths[0]<55 and bundles==_paths[1]:return running(bundles,_paths[2])
    try:
        paths=subprocess.check_output(['/bin/ps','-U',str(os.getuid()),'-o','comm='],timeout=2).decode(errors='replace').splitlines()
    except (OSError,subprocess.SubprocessError):paths=[]
    _paths=(now,bundles,paths)
    return running(bundles,paths)

def smart_label(text):
    text=str(text or '').strip()
    if not re.fullmatch(r'[a-zA-Z0-9 /+_.()-]{1,48}',text):return ''
    if not re.search(r'(?i)\b(plus|pro|max|enterprise|free|premium|business|ultra|individual|team|teams|edu|starter|trial|basic|standard|advanced|ultimate|personal|go|power|maximum)\b',text):return ''
    return text

def read_json(path):
    try:return json.loads(path.read_text())
    except (ValueError,OSError):return {}

def claude_local(home,now,desktop=False,result=None):
    # Do not merge desktop history and CLI identity across organizations.
    cj_path=home/'.claude.json'
    profile=read_json(cj_path).get('oauthAccount') or {}
    org=profile.get('organizationUuid')
    tier=str(profile.get('organizationType') or profile.get('billingType') or '').lower()
    plan_map={
        'claude_pro':'Claude Pro','pro':'Claude Pro',
        'claude_max':'Claude Max','max':'Claude Max',
        'claude_max_5x':'Claude Max 5x','claude_max_20x':'Claude Max 20x',
        'claude_team':'Claude Team','team':'Claude Team',
        'claude_enterprise':'Claude Enterprise','enterprise':'Claude Enterprise',
        'claude_free':'Claude Free','free':'Claude Free'
    }
    plan=plan_map.get(tier,'')
    try:at=stamp(profile.get('profileFetchedAt'))
    except (TypeError,ValueError):
        try:at=cj_path.stat().st_mtime if cj_path.is_file() else 0
        except OSError:at=0
    if at>now+60:at=now
    history=read_json(home/'Library/Application Support/Claude/plan-usage-history.json')
    samples=history.get('samples',[])
    last=max((v for v in samples if isinstance(v,dict) and isinstance(v.get('t'),(int,float))),key=lambda v:v['t'],default={})
    same=bool(org and last.get('org')==org)
    if desktop and not same:plan=''
    wins=[]
    src_name='Claude 本机记录'
    if last and (same or desktop):
        try:recorded=stamp(last['t'])
        except (TypeError,ValueError):recorded=0
        if 0<=now-recorded<=18000:
            for key,label in [('fh','5h'),('sd','周')]:
                used=(last.get('u') or {}).get(key)
                if type(used) in (float,int) and 0<=used<=100:
                    wins.append(dict(label=label,remaining=round(100-used,1),reset=0))
            if wins:
                at=recorded
    # Real-time Claude Code CLI local window calculation when Desktop history is absent
    if not wins and not desktop and isinstance(result,dict):
        idx=next((i for i,m in enumerate(result.get('agents') or []) if m.get('key')=='claude'),-1)
        if idx>=0:
            u5=(result.get('win5h') or [0]*(idx+1))[idx]
            uw=(result.get('week') or [0]*(idx+1))[idx]
            r5=(result.get('reset5h') or [0]*(idx+1))[idx]
            rw=(result.get('resetWkHr') or [0]*(idx+1))[idx]
            if u5>0 or uw>0:
                is_max='max' in plan.lower()
                is_20x='20x' in plan.lower()
                lim5=900_000_000 if is_20x else (225_000_000 if is_max else 45_000_000)
                limw=4_000_000_000 if is_20x else (1_000_000_000 if is_max else 200_000_000)
                wins=[
                    dict(label='5h',remaining=round(max(0.0,min(100.0,100.0*(1.0-u5/lim5))),1),reset=(now+r5*60) if r5>0 else 0),
                    dict(label='周',remaining=round(max(0.0,min(100.0,100.0*(1.0-uw/limw))),1),reset=(now+rw*3600) if rw>0 else 0)
                ]
                at=now
                src_name='Claude Code 实时统计'
    if not wins and not plan:return {}
    return dict(name=plan,updated=at,source=src_name,windows=wins,stale=now-at>900)

def ag_report(d,now):
    if 'command' in d:
        cmd=d['command']
        if d.get('status')!='SUCCESS' or cmd.get('name')!='usage':return {}
        d=cmd['data']
    elif 'status' in d:return {}
    wins=[]
    for group in d.get('groups',[]):
        name=group.get('display_name') or group.get('displayName') or group.get('name') or 'Quota'
        for b in group.get('buckets',[]):
            if b.get('disabled'):continue
            frac=None
            for src in (b,b.get('remaining') or {}):
                frac=src.get('remaining_fraction',src.get('remainingFraction'))
                if frac is not None:break
            if type(frac) not in (float,int) or not 0<=frac<=1:continue
            raw=b.get('reset_time') or b.get('resetTime')
            try:reset=stamp(raw) if raw else 0
            except ValueError:continue
            if reset and reset<=now:continue
            label=b.get('display_name') or b.get('displayName') or b.get('window') or b.get('bucket_id') or b.get('bucketId') or ''
            label=re.sub(r'[^\w /.+()-]','',str(name)+' '+str(label))[:54].strip()
            label=label.replace('Gemini Models','Gemini').replace('Claude and GPT models','Claude/GPT').replace('weekly','周')
            wins.append(dict(label=label,remaining=round(100*frac,1),reset=reset))
    if not wins:return {}
    wins.sort(key=lambda w:('5h' not in w['label'],w['remaining']))
    raw_plan=(d.get('plan_name') or d.get('planName') or d.get('tier') or d.get('subscription_tier')
              or d.get('user_tier') or (d.get('account') or {}).get('plan') or '')
    norm_plan=GOOGLE_PLANS.get(str(raw_plan).strip().lower().removeprefix('google ai ').removeprefix('antigravity '),'')
    return dict(windows=wins[:32],name=norm_plan or smart_label(raw_plan),updated=now,source='Antigravity CLI',stale=False)

AG_REL='Library/Application Support/TokenBorn/GoogleCLI/agy'
AG_FILE='google_quota_v1.json'
AG_URL='https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.32-6473668667244544/darwin-arm/cli_mac_arm64.tar.gz'
AG_HASH='deb377d78df310c2a03dfa93092bc56f20db4152a14d9eda9f81615334a2808f3869e27b4ddc63985dcabc23e88169f5b4a73db9aa26f9b93a3a3069dca09ec6'
def ag_exe(home):
    return next((p for p in (
        Path('/Applications/Gemini.app/Contents/Helpers/agy'),
        home/'Applications/Gemini.app/Contents/Helpers/agy',
        home/AG_REL,
        home/'.local/bin/agy',
        home/'.gemini/antigravity-cli/bin/agy',
        Path('/opt/homebrew/bin/agy'),
        Path('/usr/local/bin/agy')
    ) if p.is_file() and os.access(p,os.X_OK)),None)

def ag_verify(path):
    subprocess.run(['/usr/bin/codesign','--verify','--strict','-R=anchor apple generic and certificate leaf[subject.OU] = EQHXZ8M8AV',str(path)],check=True,timeout=12,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)

def ag_setup(home,archive=None):
    import tempfile
    if archive is None and platform.machine().lower() not in ('arm64', 'aarch64'):
        raise RuntimeError('Antigravity CLI auto-download currently supports Apple Silicon (arm64) only; install agy manually on Intel Mac.')
    target=home/AG_REL
    target.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as folder:
        if archive is None:
            archive=Path(folder)/'release.tar.gz'
            subprocess.run(['/usr/bin/curl','-q','--proto','=https','--proto-redir','=https','--max-time','300','--max-filesize','110000000','-fsSL',AG_URL,'-o',str(archive)],check=True,timeout=310)
        sha=hashlib.sha512()
        with archive.open('rb') as stream:
            for block in iter(lambda:stream.read(1048576),b''):sha.update(block)
        if sha.hexdigest()!=AG_HASH:raise ValueError('release checksum')
        subprocess.run(['/usr/bin/tar','-xzf',str(archive),'-C',folder,'antigravity'],check=True,timeout=20)
        exe=Path(folder)/'antigravity'
        ag_verify(exe)
        os.replace(exe,target)

def ag_cache(home,now):
    path=home/AG_REL
    data=read_json(path.parent.parent/AG_FILE)
    at=stamp(data.get('updated')) if data.get('updated') else 0
    if not 0<=now-at<1800:return {}
    wins=[]
    for w in data.get('windows',[]):
        if not isinstance(w,dict):continue
        label=w.get('label','')
        reset=w.get('reset',0)
        pct=w.get('remaining')
        if not isinstance(label,str) or not re.fullmatch(r'[\w /.+()-]{1,54}',label):continue
        if type(pct) not in (int,float) or not 0<=pct<=100:continue
        if type(reset) not in (int,float) or not math.isfinite(reset) or (reset and reset<=now):continue
        wins.append(dict(label=label,remaining=pct,reset=reset))
    if not wins:return {}
    pname=smart_label(data.get('name'))
    if not pname:
        # Enrich with cached plan (Pro / Ultra / Plus / Free) from antigravity_plan.json or provider_antigravity.json
        p1=read_json(STORE_DIR/'antigravity_plan.json')
        p2=(read_json(STORE_DIR/'provider_antigravity.json').get('snapshot') or {})
        raw=str(p1.get('name') or p2.get('name') or '').strip()
        pname=GOOGLE_PLANS.get(raw.lower().removeprefix('google ai '),'') or smart_label(raw)
    return dict(windows=wins,name=pname,updated=at,source='Google Antigravity · agy',stale=bool(data.get('error')) or now-at>900)

def ag_local(home,now,force):
    return ag_cache(home,now)

def ag_update(home):
    exe=ag_exe(home)
    if not exe:return 2
    root=home/AG_REL
    cache=root.parent.parent/AG_FILE
    cache.parent.mkdir(parents=True,mode=0o700,exist_ok=True)
    import tempfile
    with (cache.parent/'google_quota.lock').open('a') as lock:
        try:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:return 3
        error=''
        try:
            ag_verify(exe)
            proc=subprocess.run([str(exe),'usage','--json'],cwd=home,env=dict(os.environ,AGY_CLI_DISABLE_AUTO_UPDATE='true',BROWSER='/usr/bin/false'),stdin=subprocess.DEVNULL,capture_output=True,timeout=45)
            if len(proc.stdout)>1048576:raise ValueError('oversize')
            if proc.returncode:
                if re.search(rb'(?i)login|sign.in|unauthenticated|api key|not authenticated',proc.stderr+proc.stdout):error='login'
                raise ValueError('failed')
            snap=ag_report(json.loads(proc.stdout),time.time())
            if not snap:
                error='unavailable'
                raise ValueError('quota not supplied')
        except (OSError,ValueError,TypeError,KeyError,AttributeError,OverflowError,subprocess.SubprocessError) as e:
            error=error or ('timeout' if isinstance(e,subprocess.TimeoutExpired) else 'failed')
            try:snap=ag_cache(home,time.time()) if error in ('timeout','failed') else {}
            except Exception:snap={}
        snap.update(checked=time.time(),error=error)
        with tempfile.NamedTemporaryFile(mode='w',dir=cache.parent,delete=False) as f:
            json.dump(snap,f,allow_nan=False)
        os.replace(f.name,cache)
        return 1 if error else 0

def ag_reason(home):
    if not ag_exe(home):
        if platform.machine().lower() not in ('arm64', 'aarch64'):
            return 'Intel Mac detected: install the official agy CLI manually, then click Refresh.'
        return 'Right-click the menu bar knight and select "Connect Antigravity…" to enable official quota sync.'
    data=read_json((home/AG_REL).parent.parent/AG_FILE)
    error=data.get('error') if isinstance(data,dict) else None
    return {'login':'Sign in with your Google account in agy, then refresh. API keys do not expose subscription quotas.',
            'timeout':'Google quota request timed out. Please refresh later.','failed':'Quota sync failed. Check network & Google sign-in, then refresh.',
            'unavailable':'No displayable percentage quota returned for this account.'}.get(error,'Waiting for Google quota response (first sync may take a few seconds).')

def cursor_local(home,now,result=None):
    plan=''
    vscdb=home/'Library/Application Support/Cursor/User/globalStorage/state.vscdb'
    if vscdb.is_file():
        try:
            con=sqlite3.connect(vscdb.resolve().as_uri()+'?mode=ro',uri=True,timeout=1)
            try:
                for k in ('cursorAuth/stripeMembershipType','stripeMembershipType'):
                    row=con.execute('select value from ItemTable where key=?',(k,)).fetchone()
                    if row and row[0]:
                        raw=str(row[0]).strip().strip('"').lower()
                        plan={'free':'Free','pro':'Pro','pro_plus':'Pro+','ultra':'Ultra','business':'Business','enterprise':'Enterprise'}.get(raw,smart_label(raw))
                        if plan:break
            finally:con.close()
        except sqlite3.DatabaseError:pass
    wins=[]
    if isinstance(result,dict):
        idx=next((i for i,m in enumerate(result.get('agents') or []) if m.get('key')=='cursor'),-1)
        if idx>=0:
            u5=(result.get('win5h') or [0]*(idx+1))[idx]
            um=(result.get('month') or [0]*(idx+1))[idx]
            if u5>0 or um>0:
                lim_m=500_000_000 if plan in ('Ultra','Enterprise') else (150_000_000 if plan in ('Pro+','Business') else 60_000_000)
                wins=[dict(label='月度估算',remaining=round(max(0.0,min(100.0,100.0*(1.0-um/lim_m))),1),reset=0)]
    if not plan and not wins:return {}
    return dict(name=plan,updated=now,source='Cursor 本机采集',windows=wins,stale=False)

def gemini_cli_local(home,now,result=None):
    cfg=read_json(home/'.gemini/settings.json')
    auth=str(((cfg.get('security') or {}).get('auth') or {}).get('selectedType') or cfg.get('selectedAuthType') or '').lower()
    plan='Google OAuth' if 'oauth' in auth else ('Vertex AI' if 'vertex' in auth else ('API Key' if 'api' in auth else ''))
    wins=[]
    if isinstance(result,dict):
        idx=next((i for i,m in enumerate(result.get('agents') or []) if m.get('key')=='gemini_cli'),-1)
        if idx>=0:
            ud=(result.get('day') or [0]*(idx+1))[idx]
            if ud>0:
                wins=[dict(label='今日估算',remaining=round(max(0.0,min(100.0,100.0*(1.0-ud/50_000_000))),1),reset=0)]
    if not plan and not wins:return {}
    return dict(name=plan,updated=now,source='Gemini CLI 本机采集',windows=wins,stale=False)

def opencode_local(home,now,result=None):
    wins=[]
    if isinstance(result,dict):
        idx=next((i for i,m in enumerate(result.get('agents') or []) if m.get('key')=='opencode'),-1)
        if idx>=0:
            u5=(result.get('win5h') or [0]*(idx+1))[idx]
            if u5>0:
                wins=[dict(label='5h 统计',remaining=round(max(0.0,min(100.0,100.0*(1.0-u5/60_000_000))),1),reset=0)]
    if not wins:return {}
    return dict(name='Local',updated=now,source='OpenCode 本机采集',windows=wins,stale=False)

def chatgpt_local(home,now,result=None):
    # Share exact Codex 5h/week quota when unified ChatGPT/Codex desktop app is active.
    if isinstance(result,dict):
        plan=(result.get('plans') or {}).get('codex',{})
        wins=[]
        for label,exact in [('5h','exactRem5h'),('周','exactRemWk')]:
            vals=result.get(exact) or []
            if vals and vals[0]>=0:
                wins.append(dict(label=label,remaining=vals[0],reset=result.get(exact+'At',0)))
        if plan or wins:
            updated=plan.get('updated',result.get('quotaAt',0))
            return dict(name=plan.get('name',''),updated=updated,source='ChatGPT · Codex',windows=wins,
                        stale=plan.get('stale',False) or (now-result.get('quotaAt',updated)>900 if updated else False))
    return {}

def native_quota(k,home,now,force,result=None):
    try:
        if k in ('claude','claude_app'):return claude_local(home,now,k=='claude_app',result)
        if k in ('antigravity','gemini_app'):return ag_local(home,now,force)
        if k=='chatgpt':return chatgpt_local(home,now,result)
        if k=='cursor':return cursor_local(home,now,result)
        if k=='gemini_cli':return gemini_cli_local(home,now,result)
        if k=='opencode':return opencode_local(home,now,result)
    except (OSError,ValueError,TypeError,KeyError,AttributeError,OverflowError,subprocess.SubprocessError):pass
    return {}

def discover(result,live,store,home,force=False):
    now=time.time()
    tracked={m['key'] for i,m in enumerate(result['agents']) if result['total'][i] or result['month'][i] or result['active'][i]}
    if result.get('grok'):tracked.add('grokbot')
    wanted=tracked|live
    if 'codex' in result.get('plans',{}) or result.get('quotaAt'):wanted.add('codex')
    if (home/'.claude.json').is_file():wanted.add('claude')
    if ag_exe(home):wanted.add('antigravity')
    if (home/'Library/Application Support/com.google.GeminiMacOS').is_dir() or Path('/Applications/Gemini.app').is_dir():
        wanted.add('gemini_app')
    if (home/'Library/Application Support/com.openai.chat').is_dir() or ('chatgpt' in live):
        wanted.add('chatgpt')
    direct={k:native_quota(k,home,now,force,result) for k in wanted}
    products=[]
    for k,(name,p,*_) in sorted(PRODUCTS.items(),key=lambda pair: pair[0] not in live):
        if k not in wanted:continue
        snap=direct.get(k) or {}
        info=dict(key=k,title=name,running=k in live,plan=snap.get('name',''),windows=snap.get('windows',[]),
                  source=snap.get('source',''),updated=snap.get('updated',0),stale=snap.get('stale',False))
        if k=='codex':
            plan=result['plans'].get('codex',{})
            if plan or any(result[f][0]>=0 for f in ('exactRem5h','exactRemWk')):
                info.update(plan=plan.get('name',''),source='Codex',updated=plan.get('updated',result.get('quotaAt',0)),stale=plan.get('stale',False) or now-result.get('quotaAt',plan.get('updated',0))>900,windows=[])
                for label,exact in [('5h','exactRem5h'),('周','exactRemWk')]:
                    if result[exact][0]>=0:
                        info['windows'].append(dict(label=label,remaining=result[exact][0],reset=result.get(exact+'At',0)))
        if k=='grokbot' and result.get('grok'):
            g=result['grok']
            info.update(plan=result.get('grokPlan',''),updated=g['updated'],source='Grok Bot',stale=now-g['updated']>900,
               windows=[dict(label='当前周期',remaining=round(100-g['used'],1),reset=g['reset'])])
        info['reason']={
            'codex':'No active Codex quota snapshot yet. Use Codex and refresh.',
            'chatgpt':'ChatGPT desktop does not expose local quota logs. Click "Import Screenshot" below to track remaining quota.',
            'antigravity':ag_reason(home) if k=='antigravity' else '',
            'gemini_app':ag_reason(home) if k=='gemini_app' else '',
            'claude':'No recent Claude usage found for the same org; plan and balance sync separately.',
            'claude_app':'No recent valid Claude usage records found.',
            'grokbot':'No unexpired Grok Bot quota record found.',
            'openmausbot':'OpenMausBot detected — tokens used via its Codex / Claude Code backends are tracked automatically under those cards.',
            'lmstudio':'Local runtime — no subscription quota available.','jan':'Local runtime — no subscription quota available.'
        }.get(k,'No verifiable quota from this source; token count does not equal plan balance.')
        products.append(info)
    result['products']=products

def parse(path,key,cursor=None):
    events=[]
    snapshots=[]
    session=path.stem
    partial=False
    # New Codex response records supersede the adjacent cumulative snapshots.
    # Keep the older prefix when a client upgrades mid-session.
    modern=False
    peak=0
    with path.open('rb') as stream:
        # Verify the prefix before resuming. Persist only counts and a hash,
        # never session IDs, paths or conversation text.
        offset=0
        resumable=cursor is not None and path.suffix=='.jsonl'
        h=hashlib.sha256()
        verified=time.monotonic()
        inode=os.fstat(stream.fileno()).st_ino
        if resumable and cursor:
            size=cursor['size']
            if os.fstat(stream.fileno()).st_size>size:
                first=stream.readline()
                if key=='codex':
                    try:
                        meta=json.loads(first)
                        if meta.get('type')=='session_meta':
                            p=meta.get('payload') or {}
                            session=p.get('session_id') or p.get('id') or session
                    except (ValueError,AttributeError):pass
                stream.seek(0)
                left=size
                # Cache the incremental digest only within this worker. Verify a
                # continuous append by inode, first/last block and prior digest.
                # Periodically check the whole prefix even if appends stop.
                entry=_hashes.get(path)
                if entry and entry[0]==inode and entry[1]==size and verified-entry[2]<55 and entry[3].hexdigest()==cursor['hash']:
                    first_block=stream.read(min(size,4096))
                    stream.seek(max(0,size-4096))
                    tail=stream.read(min(size,4096))
                    if hashlib.sha256(first_block+tail).digest()==entry[4]:
                        left=0
                        h=entry[3].copy()
                        verified=entry[2]
                        _unverified.add(path)
                    else:stream.seek(0)
                while left:
                    block=stream.read(min(left,1048576))
                    if not block:break
                    h.update(block)
                    left-=len(block)
                if not left and h.hexdigest()==cursor['hash']:
                    offset=size
                    modern,peak=cursor['modern'],cursor['peak']
                else:
                    stream.seek(0)
                    h=hashlib.sha256()
                    session=path.stem
        if cursor is not None:cursor.clear()
        good_offset=offset
        good_hash=h.copy() if resumable else None
        good_modern=modern
        good_peak=peak
        lines=stream if path.suffix=='.jsonl' else [stream.read()]
        for line in lines:
            at_start=offset==0
            has_nl=line.endswith(b'\n')
            if resumable and has_nl:
                h.update(line)
                offset+=len(line)
            if not line.strip():
                if resumable and has_nl:
                    good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                continue
            line_failed=False
            try:
                d=json.loads(line)
                if not isinstance(d,dict):
                    if resumable and has_nl:
                        good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                    continue
                t=d.get('timestamp') or d.get('created_at') or d.get('ts') or d.get('createdAt')
                if key=='codex':
                    p=d.get('payload') or {}
                    if d.get('type')=='session_meta':
                        if not at_start:resumable=False
                        session=p.get('session_id') or p.get('id') or session
                        if resumable and has_nl:
                            good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                        continue
                    if d.get('type')=='token_usage_record':
                        u=p.get('usage') or {}
                        n=tokens(u)
                        if not n:
                            if resumable and has_nl:
                                good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                            continue
                        eid=p.get('response_id') or digest(session,t,u)
                        modern=True
                    else:
                        if not isinstance(p,dict):
                            if resumable and has_nl:
                                good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                            continue
                        rl=p.get('rate_limits')
                        if isinstance(rl,dict) and rl.get('primary'):
                            safe={k:{f:q.get(f) for f in ('used_percent','resets_at','window_minutes')} for k,q in rl.items() if k in ('primary','secondary') and isinstance(q,dict)}
                            safe["plan"]=CODEX_PLANS.get(str(rl.get("plan_type")).lower(),"")
                            snapshots.append((stamp(t),safe))
                        info=p.get('info')
                        if modern or not isinstance(info,dict):
                            if resumable and has_nl:
                                good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                            continue
                        cumulative=info.get('total_token_usage')
                        last=info.get('last_token_usage') or {}
                        if cumulative:
                            cur=tokens(cumulative)
                            if cur<=peak:
                                if resumable and has_nl:
                                    good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                                continue
                            n=cur-peak if peak or not tokens(last) else min(cur,tokens(last))
                            peak=cur
                            eid=digest(session,cur)
                        elif last:
                            n=tokens(last)
                            eid=digest(session,t,last)
                            peak+=n
                        else:
                            if resumable and has_nl:
                                good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                            continue
                elif key=='claude':
                    m=d.get('message') or {}
                    if not isinstance(m,dict) or not m.get('usage'):
                        if resumable and has_nl:
                            good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                        continue
                    u=m['usage']
                    n=amount(u,'input_tokens','cache_creation_input_tokens','cache_read_input_tokens','output_tokens')
                    eid=d.get('requestId') or m.get('id') or d.get('uuid') or digest(t,u)
                elif key=='antigravity':
                    if 'input_tokens' not in d and 'output_tokens' not in d:
                        if resumable and has_nl:
                            good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                        continue
                    # Transcript fields match distinct generation metadata counters.
                    n=amount(d,'input_tokens','cache_read_tokens','cache_write_tokens','output_tokens')
                    eid=digest(path.parents[2].name,d.get('step_index',t),d.get('type'))
                else:
                    for msg in d.get('messages') or [d]:
                        if not isinstance(msg,dict):continue
                        u=msg.get('usage') or msg.get('usageMetadata') or msg.get('tokens') or msg
                        if not isinstance(u,dict):continue
                        v=amount(u,'totalTokenCount') or amount(u,'total_tokens')
                        v=v or tokens(u) or amount(u,'inputTokens','outputTokens') or amount(u,'promptTokenCount','candidatesTokenCount') or amount(u,'input','output')
                        if v:
                            ts=stamp(msg.get('timestamp') or msg.get('createdAt') or t)
                            events.append((digest(key,msg.get('id') or digest(ts,u)),key,ts,v))
                    if resumable and has_nl:
                        good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
                    continue
                if n:events.append((digest(key,eid),key,stamp(t),n))
            except (ValueError,AttributeError,TypeError,OverflowError,KeyError):
                line_failed=True
                partial=True
            if resumable and has_nl:
                # Advance past complete newline-terminated lines even if malformed so we don't re-read forever
                good_offset,good_hash,good_modern,good_peak=offset,h.copy(),modern,peak
            elif resumable and not has_nl and line_failed:
                # Trailing unterminated partial line: keep cursor at previous complete newline boundary
                break
    if resumable and good_offset>0 and good_hash is not None:
        cursor.update(size=good_offset,hash=good_hash.hexdigest(),modern=good_modern,peak=good_peak)
        if good_offset>=1048576 and not partial:
            with path.open('rb') as f:
                first_block=f.read(4096)
                f.seek(good_offset-4096)
                tail=f.read(4096)
            if len(_hashes)>=24 and path not in _hashes:
                evict=next((k for k in _hashes if k not in _unverified),None)
                if evict is not None:_hashes.pop(evict)
            if len(_hashes)<24 or path in _hashes:
                _hashes[path]=(inode,good_offset,verified,good_hash,hashlib.sha256(first_block+tail).digest())
    return events,snapshots,partial

ROOTS=[
 ('codex','.codex/sessions','**/*.jsonl'),
 ('codex','.codex/archived_sessions','**/*.jsonl'),
 ('claude','.claude/projects','**/*.jsonl'),
 ('antigravity','.gemini/antigravity/brain','*/.system_generated/logs/transcript.jsonl'),
 ('cursor','.cursor/projects','**/*.jsonl'),
 ('gemini_cli','.gemini/tmp','**/*.json*'),
 ('opencode','.local/share/opencode/storage/message','**/*.json')]

_watch={}
_hashes={}
_unverified=set()
_last_backup=0.0
def ingest(db,home,active=False):
    warning=False
    known={k for k, in db.execute('select distinct agent from events')}
    found=set()
    if not active:_watch.clear()
    for key,folder,pattern in ROOTS:
        root=home/folder
        if active:
            paths=[Path(f) for f in _watch if f.startswith(str(root)+'/')]
        else:paths=root.glob(pattern)
        for path in paths:
            if path.suffix not in ('.json','.jsonl'):continue
            try:
                stat=path.stat()
                found.add(key)
                if path.suffix=='.jsonl' and time.time()-stat.st_mtime<86400 and not path.is_symlink():
                    _watch[str(path)]=(stat.st_mtime,stat.st_size)
                fid=digest(str(path))
                sig=f'{stat.st_ino}:{stat.st_size}:{stat.st_mtime_ns}'
                if key=='codex':sig='plan1:'+sig
                prev=db.execute('select sig from files where id=?',(fid,)).fetchone()
                unchanged=prev and (prev[0]==sig or (prev[0]=='pending:'+sig and path in _unverified))
                check=path in _unverified and time.monotonic()-_hashes[path][2]>=55
                if unchanged and not check:continue
                if check:
                    _unverified.discard(path)
                    if unchanged:
                        with path.open('rb') as f:
                            hasher=hashlib.sha256()
                            for block in iter(lambda:f.read(1048576),b''):hasher.update(block)
                        if hasher.digest()==_hashes[path][3].digest():
                            db.execute('update files set sig=? where id=?',(sig,fid))
                            _hashes[path]=(*_hashes[path][:2],time.monotonic(),*_hashes[path][3:])
                            continue
                        _hashes.pop(path)
                saved=db.execute('select state from offsets where id=?',(fid,)).fetchone()
                cursor=json.loads(saved[0]) if saved else {}
                rows,limits,partial=parse(path,key,cursor)
                if path.suffix=='.jsonl' and path.stat().st_size!=stat.st_size:
                    partial=True
                if cursor:
                    db.execute('insert or replace into offsets values(?,?)',(fid,json.dumps(cursor)))
                elif saved and not partial:
                    db.execute('delete from offsets where id=?',(fid,))
                db.executemany('''insert into events values(?,?,?,?)
                    on conflict(id) do update set n=max(n,excluded.n), ts=min(ts,excluded.ts)
                    where excluded.n>n or excluded.ts<ts''',rows)
                if limits:
                    t,q=max(limits,key=lambda item:item[0])
                    db.execute('insert into quota values(1,?,?) on conflict(id) do update set ts=excluded.ts,data=excluded.data where excluded.ts>=ts',(t,json.dumps(q)))
                if partial: warning=True
                else:db.execute('insert or replace into files values(?,?)',(fid,'pending:'+sig if path in _unverified else sig))
            except OSError:warning=True
    return warning or (not active and bool(known-found))

def summarize(db,now_ts,manual,warning):
    now=datetime.datetime.fromtimestamp(now_ts)
    today=now.replace(hour=0,minute=0,second=0,microsecond=0)
    windows={'day':today.timestamp(),'month':today.replace(day=1).timestamp(),
             'week':(today-datetime.timedelta(days=today.weekday())).timestamp(),'win5h':now_ts-18000}
    daily={(today-datetime.timedelta(days=i)).strftime('%Y-%m-%d'):0 for i in reversed(range(30))}
    stats={k:dict(total=0,recent=0,**dict.fromkeys(windows,0)) for k in AGENT_META}
    def add(k,t,n,auto):
        if t>now_ts:return
        if auto:
            stats[k]['total']+=n
            if now_ts-t<45:stats[k]['recent']+=n
        for name,start in windows.items():
            if t>=start:stats[k][name]+=n
        date=datetime.datetime.fromtimestamp(t).date().isoformat()
        if date in daily:daily[date]+=n
    sql='''select agent,sum(n),sum(case when ts>? then n else 0 end),
         sum(case when ts>=? then n else 0 end),sum(case when ts>=? then n else 0 end),
         sum(case when ts>=? then n else 0 end),sum(case when ts>=? then n else 0 end)
         from events where ts<=? group by agent'''
    for key,*counts in db.execute(sql,(now_ts-45,*windows.values(),now_ts)):
        if key not in stats:
            stats[key]=dict(total=0,recent=0,**dict.fromkeys(windows,0))
        stats[key].update(zip(('total','recent',*windows),counts))
    start=today-datetime.timedelta(days=29)
    start_ts=start.timestamp()
    day_keys=list(daily.keys())
    day_bounds=[(start+datetime.timedelta(days=i)).timestamp() for i in range(31)]
    for ts_val,tok_val in db.execute('select ts,n from events where ts>=? and ts<=?',(start_ts,now_ts)):
        idx=int((ts_val-start_ts)//86400)
        if 0<=idx<30:
            # Adjust for DST boundaries if any
            while idx>0 and ts_val<day_bounds[idx]: idx-=1
            while idx<29 and ts_val>=day_bounds[idx+1]: idx+=1
            if day_bounds[idx]<=ts_val<day_bounds[idx+1]:
                daily[day_keys[idx]]+=tok_val
    for item in manual:
        add('grokbot',stamp(item['ts']),amount(item,'tokens'),False)
    # Preserve agent positions when additional sources appear or disappear.
    for k in stats:
        if k in ('codex','claude','antigravity','grokbot') or stats[k]['total']:
            db.execute('insert or ignore into agents values(?)',(k,))
    keys=[row[0] for row in db.execute('select agent from agents order by rowid')]
    for k in keys:
        if k not in stats:
            stats[k]=dict(total=0,recent=0,**dict.fromkeys(windows,0))
    out={name:[stats[k][name] for k in keys] for name in stats['codex']}
    series=[dict(day=k[5:],tokens=v) for k,v in daily.items()]
    out.update(agents=[AGENT_META.get(k,{'key':k,'name':k,'logo':'','color':'#9fc8ff'}) for k in keys],daily30=series,daily=series[-7:],warning=warning,
               active=[v>0 for v in out['recent']],usd=[round(stats[k]['month']/1e6*USD_PER_M.get(k,0.0),2) for k in keys])
    quota=db.execute('select ts,data from quota').fetchone()
    out['plans']={}
    if quota and 0<=now_ts-quota[0]<7*86400:
        plan=json.loads(quota[1]).get('plan','')
        if plan in CODEX_PLANS.values():
            out['plans']['codex']=dict(name=plan,updated=quota[0],stale=now_ts-quota[0]>86400)
    for label,field,reset,unit,minutes in [('primary','exactRem5h','reset5h',60,300),('secondary','exactRemWk','resetWkHr',3600,10080)]:
        out[field]=[-1]*len(keys)
        out[reset]=[0]*len(keys)
        if quota and quota[0]<=now_ts:
            q=json.loads(quota[1]).get(label,{})
            ra,pct=q.get('resets_at'),q.get('used_percent')
            if isinstance(ra,(float,int)) and ra>now_ts and isinstance(pct,(float,int)) and 0<=pct<=100 and q.get('window_minutes') in (None,minutes):
                out[field][0]=round(100-pct)
                out[field+'At']=ra
                out['quotaAt']=quota[0]
                out[reset][0]=math.ceil((ra-now_ts)/unit)
    if max(sum(out[k]) for k in ('total','month','week','day','win5h'))>10**15:raise ValueError('invalid aggregate')
    return out

def grok_snapshot(home,now):
    latest={}
    root=home/'Library/Application Support/Grok Bot/sand-client-persistence'
    for f in root.glob('*.blob'):
        try:
            stat=f.stat()
            if stat.st_size>4096 or stat.st_mtime>now or stat.st_mtime<=latest.get('updated',0):continue
            raw=f.read_bytes()
            if b'percentUsed' not in raw:continue
            q=json.loads(raw)['value']['reading']['usage']
            pct=float(q['percentUsed'])
            reset=stamp(q['nextResetMs'])
            if 0<=pct<=100 and reset>now:
                latest=dict(used=pct,reset=reset,updated=stat.st_mtime,plan=smart_label(q.get('unifiedPlanName') or q.get('grokPlanLabel')))
        except (OSError,KeyError,ValueError,TypeError):continue
    return latest

def scan(home=Path.home(),store=STORE_DIR,now=None,manual=(),active=False):
    global _last_backup
    store.mkdir(parents=True,exist_ok=True,mode=0o700)
    file=store/'events_v6.sqlite'
    backup=store/'events_v6.backup'
    with (store/'events_v6.lock').open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX)
        recovered=False
        if not file.exists() and not backup.exists() and (store/'events_v6.initialized').exists():
            raise RuntimeError('both ledger copies missing')
        if file.exists() or backup.exists():
            for candidate in (file,backup):
                if not candidate.exists():continue
                try:
                    check=sqlite3.connect(candidate.resolve().as_uri()+'?mode=ro',uri=True)
                    try:
                        if check.execute('pragma quick_check').fetchone()!=('ok',):continue
                        check.execute('select id,agent,ts,n from events limit 1')
                    finally:check.close()
                except sqlite3.DatabaseError:continue
                if candidate==backup:
                    if file.exists():file.rename(store/('damaged-'+str(time.time_ns())))
                    shutil.copyfile(backup,file)
                    recovered=True
                break
            else:raise RuntimeError('ledger unavailable')
        db=sqlite3.connect(str(file))
        try:
            with db:
                db.execute('create table if not exists events(id text primary key,agent text,ts real,n integer)')
                db.execute('create table if not exists files(id text primary key,sig text)')
                db.execute('create table if not exists quota(id integer primary key,ts real,data text)')
                db.execute('create table if not exists agents(agent text primary key)')
                db.execute('create table if not exists offsets(id text primary key,state text)')
                db.execute('create index if not exists event_dates on events(ts,n)')
                warning=ingest(db,home,active and bool(_watch) and not recovered)
                result=summarize(db,time.time() if now is None else now,manual,warning or recovered)
            now_mono=time.monotonic()
            need_backup=(not backup.exists()) or (db.total_changes>0 and (now_mono-_last_backup>=300))
            if need_backup:
                tmp=backup.with_suffix('.tmp')
                if tmp.exists(): tmp.unlink()
                bcon=sqlite3.connect(str(tmp))
                try:
                    db.backup(bcon)
                finally:
                    bcon.close()
                os.replace(tmp,backup)
                _last_backup=now_mono
            if not (store/"events_v6.initialized").exists(): (store/"events_v6.initialized").touch()
            result["grok"]=grok_snapshot(home,time.time() if now is None else now)
            result["grokPlan"]=result["grok"].pop("plan","")
            return result
        finally:db.close()

if __name__=='__main__':
    import sys
    os.umask(0o077)
    if '--ag-install' in sys.argv:
        ag_setup(Path.home())
        sys.exit(0)
    if '--ag-update' in sys.argv:
        try:os.nice(12)
        except OSError:pass
        sys.exit(ag_update(Path.home()))
    if '--worker' in sys.argv:
        try:os.nice(12)
        except OSError:pass
        prior_warning=True
        for line in sys.stdin.buffer:
            try:
                data=json.loads(line)
                force=data.get('force',False)
                active=not prior_warning and data.get('activeOnly',False)
                result=scan(manual=data.get('manual',[]),active=active)
                prior_warning=result['warning']
                if force:_paths=None
                discover(result,current_apps(data.get('bundles',[])),STORE_DIR,Path.home(),force)
                result['watchPaths']={p:_watch[p][1] for p in sorted(_watch,key=_watch.get,reverse=True)[:24]}
                output=json.dumps(result,allow_nan=False)
            except Exception:
                prior_warning=True
                output='{}'
            print(output,flush=True)
    else:
        data=json.load(sys.stdin) if '--manual' in sys.argv else []
        result=scan(manual=data['manual'] if isinstance(data,dict) else data)
        bundles=data.get('bundles',[]) if isinstance(data,dict) else []
        discover(result,current_apps(bundles),STORE_DIR,Path.home(),'--refresh-plan' in sys.argv)
        print(json.dumps(result))
