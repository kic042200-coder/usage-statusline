#!/bin/bash
# Claude Code 상태줄: 5시간/주간 사용량과 리셋 시각을 두 줄로 표시
input=$(cat)
printf '%s' "$input" | python3 -c '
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
def part(label,k,weekly):
    o=rl.get(k) or {}
    v=o.get("used_percentage"); r=o.get("resets_at")
    if not isinstance(v,(int,float)):
        return C_LBL+label+RS+" "+C_SUB+"첫 답변 후 표시"+RS, False
    s=C_LBL+label+RS+" "+bar(v)+col(v)+" "+str(int(round(v)))+"%"+RS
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
    if n>=1000000: r="%.1fM"%(n/1000000)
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
print(ctx_part()+sep+turn_part())
'
