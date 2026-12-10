#!/bin/bash
# Claude Code 상태줄: 5시간/주간 사용량과 리셋 시각을 한 줄로 표시
input=$(cat)
printf '%s' "$input" | python3 -c '
import json,sys,time,os,datetime
try: d=json.load(sys.stdin)
except Exception: d={}
rl=d.get("rate_limits") or {}
RS="\033[0m"
DIM="\033[2m"
def col(v):
    return "\033[32m" if v<50 else ("\033[33m" if v<80 else "\033[31m")
def bar(v):
    n=max(0,min(8,int(round(v/100*8))))
    return "█"*n+"░"*(8-n)
def part(label,k,weekly):
    o=rl.get(k) or {}
    v=o.get("used_percentage"); r=o.get("resets_at")
    if not isinstance(v,(int,float)):
        return label+" "+DIM+"첫 답변 후 표시"+RS, False
    s=label+" "+col(v)+bar(v)+" "+str(int(round(v)))+"%"+RS
    if isinstance(r,(int,float)):
        t=time.localtime(r)
        if weekly:
            dd=(datetime.date.fromtimestamp(r)-datetime.date.today()).days
            dl="D-day" if dd==0 else "D-"+str(dd)
            s+=DIM+" · "+dl+" 리셋 ("+"월화수목금토일"[t.tm_wday]+" "+time.strftime("%H:%M",t)+")"+RS
        else:
            left=int(r-time.time())
            if left<=0: rem="곧"
            elif left<3600: rem=str(left//60)+"분 후"
            else: rem=str(left//3600)+"시간 "+str(left%3600//60)+"분 후"
            s+=DIM+" · "+time.strftime("%H:%M",t)+" 리셋 ("+rem+")"+RS
    return s, True
m=(d.get("model") or {}).get("display_name","")
a,ha=part("5시간","five_hour",False)
b,hb=part("주간","seven_day",True)
sep=" │ "
if not ha and not hb:
    print(m+sep+DIM+"사용량: 첫 답변 후 표시"+RS)
else:
    print(m+sep+a+sep+b)
'
