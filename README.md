# TokenStream Plugin for Claude Code

Claude Code를 **TokenStream 마켓플레이스 프록시**와 연결하는 공식 플러그인. 기존 원라이너 설치 스크립트(shell rc 오염)와 수동 `~/.claude/.config.json` 편집을 대체합니다.

- 🌐 TokenStream 서버(기본): http://158.179.166.229:9090
- 🔑 인증: Platform API Key (`cpk_` 접두사)
- 💳 모델: 크레딧 충전 → 사용량만큼 차감 (셀러 자동 배정)

## 요구사항

- Claude Code CLI (최신 버전 권장, `/plugin` 명령어 지원)
- `curl` 및 `jq` — device-code 플로우와 `.config.json` 병합용
  - macOS: `brew install jq`
  - Linux(Debian/Ubuntu): `sudo apt install jq`
- 브라우저 접근 — 승인 UI를 열어야 함 (SSH 전용 환경은 레거시 키-붙여넣기 흐름 사용)

## 설치

Claude Code 안에서:

```text
/plugin marketplace add jdibuilder2026-collab/tokenstream-plugin
/plugin install tokenstream@tokenstream-plugin
/tokenstream:setup
```

`/tokenstream:setup`는 **device-code 플로우**를 시작합니다:

1. 플러그인이 서버에서 8자리 승인 코드(예: `ABCD-EFGH`)와 URL을 받아 옴
2. 유저가 브라우저에서 TokenStream 계정으로 로그인 → 승인 코드 입력 → "승인하기"
3. 서버가 이 계정의 API Key를 새로 발급해 플러그인에 전달
4. 플러그인이 자동으로 `~/.tokenstream/env`와 `~/.claude/.config.json`을 구성

**비밀번호가 Claude 대화를 거치지 않습니다** — 서버와 브라우저만 주고받습니다.

**새 터미널**에서 `claude`를 실행하면 이후 모든 요청이 TokenStream 프록시로 자동 연결됩니다. 현재 셸에 즉시 반영: `source ~/.tokenstream/env`.

## 포함된 스킬

| 스킬 | 용도 |
|---|---|
| `/tokenstream:setup` | 최초 설정 (device-code 플로우로 계정 기반 승인) |
| `/tokenstream:login` | API Key 수동 붙여넣기 (레거시, 브라우저 불가 환경용) |
| `/tokenstream:balance` | 크레딧 잔액 + 배정된 셀러의 OAuth 상태 |
| `/tokenstream:usage [days]` | 최근 N일 사용량 (API Key별 요약, 기본 7일) |

## 동작 원리

**SessionStart hook** (`hooks/hooks.json`): Claude Code 세션이 시작·재개·clear될 때마다 `~/.tokenstream/env`의 `export` 문을 `$CLAUDE_ENV_FILE`에 이어붙여 세션 환경에 주입합니다. shell rc를 오염시키지 않습니다.

**`bin/device-login.sh`**: device-code 플로우의 메인 스크립트. 서버에서 승인 코드+URL을 받아 유저에게 표시하고, 5초 간격으로 최대 10분간 폴링하여 승인 시 서버로부터 새 `cpk_` 키를 수령합니다. 그 즉시 `setup-config.sh`를 호출해 저장합니다.

**`bin/setup-config.sh`**: API Key + base URL을 받아 `~/.tokenstream/env`와 `~/.claude/.config.json`을 생성·병합합니다. jq가 있으면 기존 `.config.json`의 다른 필드(예: `theme`)를 보존합니다. device-login.sh가 내부에서 호출하며, 레거시 수동 경로에서도 직접 호출 가능합니다.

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
│   ├── device-login.sh        # device-code 플로우 (메인 설정 경로)
│   ├── setup-config.sh        # env + .config.json 생성 (내부 호출용 + 레거시)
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
