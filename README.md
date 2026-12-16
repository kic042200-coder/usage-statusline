# 사용량 상태줄 (usage-statusline)

Claude Code 화면 아래에 5시간·주간 사용량(퍼센트와 토큰 수)과 남은 리셋 시간, 그리고 대화 맥락·세션·이번 작업 토큰을 두 줄로 보여 줍니다.

```
Opus 5.5 │ 5시간 █▌░░░░ 24% · 1.2M  2h 49m 후 리셋 │ 주간 ███▊░░ 62% · 30.1M  4d 후 리셋
맥락 ▌░░░░░ 8% 84k/1M │ 세션 3.4M │ 이번 작업 4.8k │ 캐시 재사용 412.6k
```

## 업데이트 내역

- **2026-12-16**: 5시간·주간 퍼센트 옆에 실제 사용 토큰(` · 1.2M`)을 표시하고, 둘째 줄에 `세션`(이 대화 총 토큰, 서브에이전트 포함)을 추가했습니다. 단위는 맥락과 같은 k·M·B입니다.
  - 한도 총 토큰은 표시하지 않습니다. Anthropic이 한도를 공개하지 않고 토큰 종류별로 다르게 계산되는 것으로 보여, 사용량÷퍼센트로 추정하면 맞지 않기 때문입니다.
  - 맥 부담은 없습니다. 기록 합산은 60초에 한 번 백그라운드에서 하고, 상태줄 표시는 0.1초 이내에 끝납니다.
  - 설치 직후 1~2회는 합산 전이라 퍼센트만 보입니다.
- (그 이전) 두 줄 상태줄: 맥락·이번 작업·캐시 재사용 표시, 6칸 막대.

막대와 퍼센트는 50% 미만 연한 하늘색, 80% 미만 노랑, 그 이상 빨강입니다.

첫 줄의 `· 1.2M` 은 **실제 사용 토큰**입니다(단위는 k, M, B). **세션**은 이 대화(서브에이전트 포함)에서 지금까지 쓴 토큰 합계입니다.

둘째 줄 설명: **맥락**은 지금 대화가 Claude의 기억 공간(맥락 창)을 얼마나 차지했는지(사용/전체 토큰)입니다. **이번 작업**은 방금 한 질문에 쓰인 토큰 수이고, **캐시 재사용**은 이미 읽어 둔 내용을 다시 쓴 양이라 새로 쓴 것보다 훨씬 싸게 처리됩니다.

## 설치

**방법 1 (명령 한 줄)**

터미널에서 아래 명령을 실행한 뒤, Claude Code에서 `/usage-statusline` 을 입력합니다.

```
git clone https://github.com/kic042200-coder/usage-statusline ~/.claude/skills/usage-statusline
```

**방법 2 (명령어 없이)**

1. 이 페이지의 초록색 Code 버튼 → Download ZIP
2. 압축을 풀어 나온 폴더 이름을 `usage-statusline` 으로 바꿔 `~/.claude/skills/` 안에 넣습니다.
3. Claude Code에서 `/usage-statusline` 을 입력합니다.

**더 쉬운 방법**

Claude Code에게 "https://github.com/kic042200-coder/usage-statusline 이 스킬 설치해 줘" 라고 말하세요.

## 업데이트 방법 (이미 설치한 경우)

실제로 돌아가는 스크립트는 `~/.claude/usage-statusline/statusline.sh` 입니다. 그래서 파일을 받은 뒤에는 **`/usage-statusline` 을 다시 실행**해야 새 버전이 적용됩니다.

**방법 1로 설치했다면**

터미널에서 `git -C ~/.claude/skills/usage-statusline pull` 을 실행한 뒤, Claude Code에서 `/usage-statusline` 을 다시 실행합니다.

**ZIP으로 설치했다면**

새 ZIP을 받아 같은 폴더(`~/.claude/skills/usage-statusline`)를 덮어쓴 뒤, Claude Code에서 `/usage-statusline` 을 다시 실행합니다.

**더 쉬운 방법**

Claude Code에게 "usage-statusline 스킬 최신 버전으로 업데이트해 줘"라고 말하세요.

## 조건

- Claude Pro/Max 구독이면 사용량이 표시됩니다.
- macOS 또는 Linux (Windows 미지원), python3 필요
- 토큰이 소모되지 않습니다.

## 토큰 수는 어떻게 구하나

- Claude Code는 상태줄에 퍼센트와 리셋 시각만 알려 줍니다.
- 그래서 **실제 사용량**은 이 컴퓨터의 `~/.claude/projects/` 대화 기록에서 5시간·주간 구간의 토큰(입력+출력+캐시 생성+캐시 읽기)을 합산해 구합니다.
- 계산 결과는 `~/.claude/usage_statusline_cache.json` 에 60초 동안 저장해 두고, 갱신은 백그라운드에서 합니다(새로 늘어난 기록만 읽어서 가볍습니다). 처음 한두 번은 숫자 없이 퍼센트만 보일 수 있습니다.
- 한도 토큰 수는 Anthropic이 공개하지 않고 토큰 종류별로 다르게 계산되므로 표시하지 않습니다. 사용량은 이 맥의 기록 기준이라 웹·모바일 사용분은 빠집니다.

## 참고

설치 직후 첫 답변 전에는 "첫 답변 후 표시"라고 나오는데, 정상입니다. 메시지를 하나 보내면 나타납니다.

## 제거

Claude에게 "사용량 상태줄 제거해 줘"라고 하거나, `~/.claude/settings.json` 의 `statusLine` 항목을 지우고(또는 `settings.json.bak-...` 백업으로 복원) `~/.claude/usage-statusline/` 폴더를 삭제하세요.
