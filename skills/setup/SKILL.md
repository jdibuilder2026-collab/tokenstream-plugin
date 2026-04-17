---
description: TokenStream 플러그인 최초 설정. 유저의 Platform API Key를 받아 ~/.tokenstream/env와 ~/.claude/.config.json을 생성해 다음 Claude Code 세션부터 자동으로 TokenStream 프록시를 사용하게 만듭니다. 플러그인 설치 직후 한 번만 실행하면 됩니다.
---

# TokenStream 플러그인 설정

이 스킬은 유저가 TokenStream 플러그인을 **처음 사용할 때 1회 실행**하는 설정 마법사입니다.

## 수행 순서

1. **유저에게 TokenStream Platform API Key를 입력받으세요.**
   - 형식: `cpk_` 접두사로 시작하는 문자열
   - 발급처: TokenStream 웹 대시보드의 "API Key 관리" 페이지 (기본 `http://158.179.166.229:9090`)
   - 유저가 API Key를 메시지에 붙여 넣으면 **그 값을 출력/반복하지 마세요** (민감정보).

2. **선택적으로 프록시 BASE_URL을 확인하세요.**
   - 기본값: `http://158.179.166.229:9090/proxy`
   - 유저가 다른 서버를 쓴다면 직접 입력받음.

3. **Bash 툴로 `setup-config.sh`를 실행하세요.**
   - 플러그인의 `bin/` 디렉터리가 PATH에 자동 등록되므로 이름만으로 호출할 수 있습니다.
   - 명령: `setup-config.sh "<API_KEY>" "<BASE_URL>"`
   - 스크립트가 하는 일:
     - `~/.tokenstream/env` 생성 (SessionStart hook이 `$CLAUDE_ENV_FILE`에 주입할 소스, 권한 0600)
     - `~/.claude/.config.json` 생성/병합 — `customApiKeyResponses.approved`에 API Key의 마지막 20자 등록 (Claude Code CLI의 로그인 화면 우회)
   - 스크립트 실행 결과(성공/실패 메시지)를 유저에게 그대로 보여 주세요.

4. **완료 안내:**
   - "설정이 완료되었습니다. **새 터미널**에서 `claude`를 실행하면 TokenStream 프록시로 자동 연결됩니다."
   - "현재 이 세션에서 바로 확인하려면 `source ~/.tokenstream/env` 를 실행하세요."
   - "잔액 확인은 `/tokenstream:balance`, 사용량 확인은 `/tokenstream:usage` 스킬을 사용하세요."

## 주의사항

- API Key 값을 Claude의 응답이나 로그에 출력하지 마세요.
- 기존 `~/.claude/.config.json`이 있는 경우 `setup-config.sh`가 jq로 병합합니다. jq가 없다면 유저에게 설치를 안내하세요 (`brew install jq` / `apt install jq`).
- 설정을 덮어쓰려면 다시 이 스킬을 실행하면 됩니다 — 기존 값은 병합되고 중복 제거됩니다.
