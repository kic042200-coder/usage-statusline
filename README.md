# 사용량 상태줄 (usage-statusline)

Claude Code 화면 아래에 5시간·주간 사용량과 남은 리셋 시간, 그리고 대화 맥락·이번 작업 토큰을 두 줄로 보여 줍니다.

```
Opus 5.5 │ 5시간 █▌░░░░ 24%  2h 49m 후 리셋 │ 주간 ███▊░░ 62%  4d 후 리셋
맥락 ▌░░░░░ 8% 84k/1M │ 이번 작업 4.8k │ 캐시 재사용 412.6k
```

막대와 퍼센트는 50% 미만 연한 하늘색, 80% 미만 노랑, 그 이상 빨강입니다.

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

## 조건

- Claude Pro/Max 구독이면 사용량이 표시됩니다.
- macOS 또는 Linux (Windows 미지원), python3 필요
- 토큰이 소모되지 않습니다.

## 참고

설치 직후 첫 답변 전에는 "첫 답변 후 표시"라고 나오는데, 정상입니다. 메시지를 하나 보내면 나타납니다.

## 제거

Claude에게 "사용량 상태줄 제거해 줘"라고 하거나, `~/.claude/settings.json` 의 `statusLine` 항목을 지우고(또는 `settings.json.bak-...` 백업으로 복원) `~/.claude/usage-statusline/` 폴더를 삭제하세요.
