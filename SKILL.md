---
name: usage-statusline
description: Claude Code 하단 상태줄에 5시간·주간 사용량(색 막대, 실제 사용 토큰)과 남은 리셋 시간, 둘째 줄에 대화 맥락 사용량·세션·이번 작업 토큰을 표시하도록 설치합니다. 사용자가 /usage-statusline 을 입력하거나 사용량 상태줄 설치를 원할 때 사용.
---

# 사용량 상태줄 설치

아래 순서대로 진행한다. 사용자에게는 쉬운 한국어로 짧게 안내한다.

1. **환경 확인**: `uname -s` 로 OS를 확인한다. Windows(MINGW/CYGWIN 등 포함)면 "Windows는 지원하지 않아요"라고 안내하고 중단한다. `python3 --version` 으로 python3가 있는지 확인하고, 없으면 설치가 필요하다고 안내하고 중단한다.
2. **스크립트 복사**: 이 스킬 폴더의 `statusline.sh` 를 `~/.claude/usage-statusline/statusline.sh` 로 복사하고(폴더가 없으면 만든다) `chmod +x` 를 준다.
3. **백업**: `~/.claude/settings.json` 이 있으면 `~/.claude/settings.json.bak-<YYYYMMDD-HHMMSS>` 로 복사해 백업한다. 없으면 `{}` 내용으로 새로 만든다.
4. **기존 설정 확인**: settings.json 에 이미 `statusLine` 이 있으면 그 내용을 사용자에게 보여 주고, 바꿔도 되는지 먼저 묻는다. 거절하면 여기서 중단한다.
5. **설정 적용**: `statusLine` 을 `{"type":"command","command":"<홈 절대경로>/.claude/usage-statusline/statusline.sh"}` 로 설정한다(`~` 를 실제 절대경로로 펼쳐서). 다른 설정은 그대로 보존한다(JSON을 읽어 키만 바꾸고 다시 저장).
6. **동작 확인**: 샘플 JSON으로 스크립트를 실행해 두 줄이 나오는지 확인한다.
   `echo '{"model":{"display_name":"Opus"},"rate_limits":{"five_hour":{"used_percentage":22,"resets_at":1999999999},"seven_day":{"used_percentage":61,"resets_at":1999999999}}}' | ~/.claude/usage-statusline/statusline.sh`
   표시 예시:
   ```
   Opus 5.5 │ 5시간 █▌░░░░ 24% · 1.2M  2h 49m 후 리셋 │ 주간 ███▊░░ 62% · 30.1M  4d 후 리셋
   맥락 ▌░░░░░ 8% 84k/1M │ 세션 3.4M │ 이번 작업 4.8k │ 캐시 재사용 412.6k
   ```
   첫 줄 `· 1.2M` = 실제 사용 토큰(대화 기록 합산, 처음엔 퍼센트만 보일 수 있음). 한도 토큰 수는 Anthropic이 공개하지 않고 토큰 종류별로 다르게 계산되므로 표시하지 않습니다. 사용량은 이 맥의 기록 기준이라 웹·모바일 사용분은 빠집니다. 둘째 줄: 세션 = 이 대화 전체 토큰, 맥락 = 지금 대화가 Claude 기억 공간을 얼마나 썼는지, 이번 작업 = 방금 질문에 쓴 토큰, 캐시 재사용 = 이미 읽어 둔 내용을 다시 쓴 양(훨씬 저렴).
7. **안내**: "메시지를 하나 보내면 하단에 나타나요. 첫 답변 전에는 '첫 답변 후 표시'라고 보이는 게 정상이에요."

## 제거 방법

- 백업 복원: `cp ~/.claude/settings.json.bak-<날짜시각> ~/.claude/settings.json`
- 또는 `~/.claude/settings.json` 에서 `statusLine` 키만 삭제
- 그리고 `~/.claude/usage-statusline/` 폴더 삭제 (원하면 `~/.claude/skills/usage-statusline/` 도)
