# TokenStream Plugin for Claude Code

Claude Code를 **TokenStream 마켓플레이스 프록시**와 연결하는 공식 플러그인. 기존 원라이너 설치 스크립트(shell rc 오염)와 수동 `~/.claude/.config.json` 편집을 대체합니다.

- 🌐 TokenStream 서버(기본): http://158.179.166.229:9090
- 🔑 인증: Platform API Key (`cpk_` 접두사)
- 💳 모델: 크레딧 충전 → 사용량만큼 차감 (셀러 자동 배정)

## 요구사항

- Claude Code CLI (최신 버전 권장, `/plugin` 명령어 지원)
- `jq` — 기존 `~/.claude/.config.json`이 있는 경우 병합용
  - macOS: `brew install jq`
  - Linux(Debian/Ubuntu): `sudo apt install jq`

## 설치

Claude Code 안에서:

```text
/plugin marketplace add jdibuilder2026-collab/tokenstream-plugin
/plugin install tokenstream@tokenstream-plugin
/tokenstream:setup
```

`/tokenstream:setup` 대화에서 TokenStream 웹에서 발급받은 API Key(`cpk_...`)를 입력하면:

1. `~/.tokenstream/env` 파일 생성 (권한 0600)
   - `ANTHROPIC_BASE_URL=<서버>/proxy`
   - `ANTHROPIC_API_KEY=<API Key>`
2. `~/.claude/.config.json` 생성/병합 — `customApiKeyResponses.approved`에 API Key의 마지막 20자 등록 (CLI 로그인 화면 우회)

**새 터미널**에서 `claude`를 실행하면 이후 모든 요청이 TokenStream 프록시로 자동 연결됩니다. 현재 셸에서 즉시 반영하려면 `source ~/.tokenstream/env`.

## 포함된 스킬

| 스킬 | 용도 |
|---|---|
| `/tokenstream:setup` | 최초 설정 (API Key 등록, .config.json 생성) |
| `/tokenstream:login` | API Key 교체 |
| `/tokenstream:balance` | 크레딧 잔액 + 배정된 셀러의 OAuth 상태 |
| `/tokenstream:usage [days]` | 최근 N일 사용량 (API Key별 요약, 기본 7일) |

## 동작 원리

**SessionStart hook** (`hooks/hooks.json`): Claude Code 세션이 시작·재개·clear될 때마다 `~/.tokenstream/env`의 `export` 문을 `$CLAUDE_ENV_FILE`에 이어붙여 세션 환경에 주입합니다. shell rc를 오염시키지 않습니다.

**`bin/setup-config.sh`**: API Key를 받아 위 두 파일을 생성·병합합니다. jq가 있으면 기존 `.config.json`의 다른 필드(예: `theme`)를 보존합니다.

**`bin/tokenstream-api.sh`**: 잔액·사용량 스킬이 쓰는 공통 curl 래퍼. `~/.tokenstream/env`에서 인증 정보를 읽어 `Authorization: Bearer cpk_...` 헤더로 서버 REST API를 호출합니다.

## 디렉터리 구조

```
tokenstream-plugin/
├── .claude-plugin/
│   ├── plugin.json            # 플러그인 매니페스트
│   └── marketplace.json       # 셀프호스팅 마켓플레이스 정의
├── hooks/
│   └── hooks.json             # SessionStart → $CLAUDE_ENV_FILE 주입
├── bin/                       # Claude Bash 툴의 PATH에 자동 등록
│   ├── setup-config.sh        # 최초 설정/교체
│   └── tokenstream-api.sh     # REST API 래퍼
├── skills/
│   ├── setup/SKILL.md
│   ├── login/SKILL.md
│   ├── balance/SKILL.md
│   └── usage/SKILL.md
└── README.md
```

## 제거

```text
/plugin uninstall tokenstream@tokenstream-plugin
```

그리고 (선택) 설정 파일 정리:

```bash
rm -rf ~/.tokenstream
# ~/.claude/.config.json에서 customApiKeyResponses.approved 항목만 편집하거나
# 파일 전체 삭제 후 CLI 재실행 시 온보딩부터 다시 시작
```

## 로컬 개발/테스트

```bash
# 이 레포를 클론한 디렉터리에서
claude --plugin-dir ./
# 플러그인이 로드되면 /tokenstream:setup 실행
```

변경 사항 반영: `/reload-plugins`

## 라이선스

MIT
