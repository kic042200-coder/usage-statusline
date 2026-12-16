#!/bin/bash
# Claude Code 상태줄: 5시간/주간 사용량(실제 토큰/추정 한도)·세션·맥락을 두 줄로 표시
input=$(cat)
read -r -d '' PY <<'PYEOF'
import json,sys,time,os,datetime
try: d=json.load(sys.stdin)
except Exception: d={}
rl=d.get("rate_limits") or {}
RS="\033[0m"
C_MODEL="\033[1;38;5;255m"
C_WHITE="\033[38;5;255m"
C_LBL="\033[38;5;252m"
C_SUB="\033[38;5;245m"
C_SEP="\033[38;5;240m"
C_EMP="\033[38;5;239m"
SEP=C_SEP+" │ "+RS
def col(v):
    return "\033[38;5;153m" if v<50 else ("\033[33m" if v<80 else "\033[31m")
def bar(v):
    e=int(round(max(0,min(100,v))/100*6*8))
    if v>0 and e==0: e=1
    f,r=divmod(e,8)
    b="█"*f+("▏▎▍▌▋▊▉"[r-1] if r else "")
    return col(v)+b+RS+C_EMP+"░"*(6-len(b))+RS

HOME_C=os.path.expanduser("~/.claude")
RC_PATH=HOME_C+"/usage_statusline_cache.json"
FS_PATH=HOME_C+"/usage_statusline_files.json"
LK_PATH=HOME_C+"/usage_statusline.lock"
def _num(x): return isinstance(x,(int,float)) and not isinstance(x,bool)
def _ts(s):
    try: return datetime.datetime.fromisoformat(s.replace("Z","+00:00")).timestamp()
    except Exception: return 0
def _scan(path,st):
    # 파일 끝까지 새로 늘어난 부분만 읽어 assistant 사용량을 (중복 제거해) 모은다
    try: sz=os.path.getsize(path)
    except Exception: return
    if st.get("sz",0)>sz: st["off"]=0; st["e"]={}
    off=st.get("off",0)
    if sz>off:
        with open(path,"rb") as f:
            f.seek(off); raw=f.read(sz-off)
        cut=raw.rfind(b"\n")
        if cut>=0:
            st["off"]=off+cut+1
            e=st.setdefault("e",{})
            for ln in raw[:cut].split(b"\n"):
                if b"\"usage\"" not in ln: continue
                try: o=json.loads(ln)
                except Exception: continue
                if o.get("type")!="assistant": continue
                m=o.get("message") or {}
                u=m.get("usage")
                if not isinstance(u,dict): continue
                tok=sum(u.get(k) or 0 for k in ("input_tokens","output_tokens","cache_creation_input_tokens","cache_read_input_tokens"))
                key=(m.get("id") or o.get("uuid") or "")+":"+(o.get("requestId") or "")
                e[key]=[_ts(o.get("timestamp") or ""),tok]
    st["sz"]=sz
def _session_files(tp):
    fl=[]
    if isinstance(tp,str) and tp.endswith(".jsonl"):
        fl.append(tp)
        sd=tp[:-6]+"/subagents"
        try: fl+=[sd+"/"+x for x in os.listdir(sd) if x.endswith(".jsonl")]
        except Exception: pass
    return fl
def refresh_usage():
    import fcntl
    lk=open(LK_PATH,"a")
    try: fcntl.flock(lk,fcntl.LOCK_EX|fcntl.LOCK_NB)
    except Exception: return
    now=time.time()
    r5=(rl.get("five_hour") or {}).get("resets_at"); r7=(rl.get("seven_day") or {}).get("resets_at")
    t5=r5-5*3600 if _num(r5) else now-5*3600
    t7=r7-7*86400 if _num(r7) else now-7*86400
    tp=d.get("transcript_path")
    sfiles=_session_files(tp)
    files=set(sfiles)
    for root,dirs,fs in os.walk(HOME_C+"/projects"):
        for x in fs:
            if x.endswith(".jsonl"):
                p=root+"/"+x
                try:
                    if os.path.getmtime(p)>=t7: files.add(p)
                except Exception: pass
    try: allst=json.load(open(FS_PATH))
    except Exception: allst={}
    allst={p:s for p,s in allst.items() if p in files}
    for p in files:
        _scan(p,allst.setdefault(p,{}))
    def total(fl,since):
        seen={}
        for p in fl:
            for k,(t,n) in (allst.get(p) or {}).get("e",{}).items():
                if t>=since: seen[k]=n
        return sum(seen.values())
    try: rc=json.load(open(RC_PATH))
    except Exception: rc={}
    sess=rc.get("s") or {}
    if sfiles: sess[tp]=total(sfiles,0)
    if len(sess)>20: sess=dict(list(sess.items())[-20:])
    out={"t":now,"r5":int(r5) if _num(r5) else None,"r7":int(r7) if _num(r7) else None,
         "u5":total(files,t5),"u7":total(files,t7),"s":sess}
    for pth,obj in ((FS_PATH,allst),(RC_PATH,out)):
        tmp=pth+".tmp"+str(os.getpid())
        with open(tmp,"w") as f: json.dump(obj,f,separators=(",",":"))
        os.replace(tmp,pth)
try: RC=json.load(open(RC_PATH))
except Exception: RC={}
def usage_text(k,u,v):
    # 실제 사용량/추정 한도 (퍼센트가 1% 미만이면 한도는 숨김)
    if not _num(u): return ""
    s=kfmt(u)
    if v>=1 and u>0: s+="/≈"+kfmt(u*100.0/v)
    return " "+C_SUB+s+RS
def part(label,k,weekly):
    o=rl.get(k) or {}
    v=o.get("used_percentage"); r=o.get("resets_at")
    if not isinstance(v,(int,float)):
        return C_LBL+label+RS+" "+C_SUB+"첫 답변 후 표시"+RS, False
    s=C_LBL+label+RS+" "+bar(v)+col(v)+" "+str(int(round(v)))+"%"+RS
    if _num(r) and RC.get("r7" if weekly else "r5")==int(r):
        s+=usage_text(k,RC.get("u7" if weekly else "u5"),v)
    if isinstance(r,(int,float)):
        t=time.localtime(r)
        if weekly:
            dd=(datetime.date.fromtimestamp(r)-datetime.date.today()).days
            s+="  "+C_SUB+("오늘 리셋" if dd<=0 else str(dd)+"d 후 리셋")+RS
        else:
            left=int(r-time.time())
            if left<=0: rem="곧 리셋"
            elif left<3600: rem=str(left//60)+"m 후 리셋"
            else: rem=str(left//3600)+"h "+str(left%3600//60)+"m 후 리셋"
            s+="  "+C_SUB+rem+RS
    return s, True
def kfmt(n):
    if n>=1000000000: r="%.1fB"%(n/1000000000)
    elif n>=1000000: r="%.1fM"%(n/1000000)
    elif n>=1000: r="%.1fk"%(n/1000)
    else: return str(int(n))
    return r.replace(".0","")
def ctx_part():
    try:
        cw=d.get("context_window") or {}
        cu=cw.get("current_usage") or {}
        size=cw.get("context_window_size")
        used=cw.get("total_input_tokens")
        if not isinstance(used,(int,float)) or used<=0:
            used=sum(cu.get(k) or 0 for k in ("input_tokens","cache_creation_input_tokens","cache_read_input_tokens"))
        v=cw.get("used_percentage")
        if not isinstance(v,(int,float)) and isinstance(size,(int,float)) and size>0 and used>0:
            v=used*100.0/size
        if not isinstance(v,(int,float)): raise ValueError
        s=C_LBL+"맥락"+RS+" "+bar(v)+col(v)+" "+str(int(round(v)))+"%"+RS
        if isinstance(size,(int,float)) and size>0 and used>0:
            s+=" "+C_SUB+kfmt(used)+"/"+kfmt(size)+RS
        return s
    except Exception:
        return C_LBL+"맥락"+RS+" "+C_SUB+"첫 답변 후 표시"+RS
def sess_part():
    u=(RC.get("s") or {}).get(d.get("transcript_path"))
    if not _num(u): return ""
    return C_WHITE+"세션 "+kfmt(u)+RS+SEP
def turn_part():
    try:
        p=d.get("transcript_path")
        if not isinstance(p,str) or not p: raise ValueError
        sz=os.path.getsize(p)
        with open(p,"rb") as f:
            f.seek(max(0,sz-1048576))
            raw=f.read()
        lines=raw.split(b"\n")
        if sz>1048576: lines=lines[1:]
        msgs=[]
        for ln in lines:
            if not ln.strip(): continue
            try: msgs.append(json.loads(ln))
            except Exception: pass
        start=-1
        for i,e in enumerate(msgs):
            if e.get("type")!="user" or e.get("isSidechain") or e.get("isMeta"): continue
            c=(e.get("message") or {}).get("content")
            if isinstance(c,list):
                if any(isinstance(x,dict) and x.get("type")=="tool_result" for x in c): continue
                if not any(isinstance(x,dict) and x.get("type") in ("text","image") for x in c): continue
            elif not isinstance(c,str) or not c.strip(): continue
            start=i
        if start<0: raise ValueError
        seen={}
        for e in msgs[start+1:]:
            if e.get("type")!="assistant": continue
            m=e.get("message") or {}
            u=m.get("usage")
            if not isinstance(u,dict): continue
            seen[m.get("id") or e.get("uuid") or str(len(seen))]=u
        if not seen: raise ValueError
        big=cr=0
        for u in seen.values():
            big+=(u.get("input_tokens") or 0)+(u.get("cache_creation_input_tokens") or 0)+(u.get("output_tokens") or 0)
            cr+=u.get("cache_read_input_tokens") or 0
        return C_WHITE+"이번 작업 "+kfmt(big)+RS+SEP+C_SUB+"캐시 재사용 "+kfmt(cr)+RS
    except Exception:
        return C_WHITE+"이번 작업"+RS+" "+C_SUB+"첫 답변 후 표시"+RS
m=(d.get("model") or {}).get("display_name","")
a,ha=part("5시간","five_hour",False)
b,hb=part("주간","seven_day",True)
sep=SEP
if not ha and not hb:
    print(C_MODEL+m+RS+sep+C_SUB+"사용량: 첫 답변 후 표시"+RS)
else:
    print(C_MODEL+m+RS+sep+a+sep+b)
print(ctx_part()+sep+sess_part()+turn_part())
try:
    r5=(rl.get("five_hour") or {}).get("resets_at"); r7=(rl.get("seven_day") or {}).get("resets_at")
    stale=(time.time()-RC.get("t",0)>60) or (_num(r5) and RC.get("r5")!=int(r5)) or (_num(r7) and RC.get("r7")!=int(r7)) or (d.get("transcript_path") not in (RC.get("s") or {}))
    if stale:
        sys.stdout.flush()
        if os.fork()==0:
            os.setsid()
            dn=os.open(os.devnull,os.O_RDWR)
            for fd in (0,1,2): os.dup2(dn,fd)
            try: refresh_usage()
            except Exception: pass
            os._exit(0)
except Exception: pass
PYEOF
printf '%s' "$input" | python3 -c "$PY"
