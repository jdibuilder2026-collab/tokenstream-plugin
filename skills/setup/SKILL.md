---
description: TokenStream 플러그인 최초 설정. TokenStream 계정으로 브라우저에서 승인하면 API Key가 자동 발급·저장되어 다음 세션부터 TokenStream 프록시가 자동으로 사용됩니다. 플러그인 설치 직후 한 번만 실행하세요.
---

# TokenStream 플러그인 설정 (계정 기반)

유저가 Claude Code 채팅에 비밀번호를 입력하지 않고도 브라우저에서 안전하게 승인하는 **device-code 플로우**입니다.

## 수행 순서

1. **선택: 서버 URL 확인**
   - 기본값은 `http://158.179.166.229:9090` — 자체 호스팅 서버를 쓴다면 유저에게 URL을 물어보세요.

2. **Bash 툴로 `device-login.sh` 실행**
   - 플러그인 `bin/`은 Claude Bash 툴의 PATH에 자동 등록되므로 이름으로 호출할 수 있습니다.
   - 기본: `device-login.sh`
   - 커스텀 서버: `device-login.sh http://your-server:9090`

3. **스크립트 출력에서 나온 URL과 8자리 승인 코드를 유저에게 그대로 전달하세요.**
   - 유저가 브라우저를 열어 TokenStream 계정으로 로그인하고 승인 코드를 입력하도록 안내합니다.
   - 출력에는 "한번에 URL+코드가 들어간 링크"도 포함되므로 그걸 우선 추천하면 편합니다.

4. **스크립트가 폴링 중인 동안 기다립니다** (최대 10분)
   - 유저가 브라우저에서 "승인하기" 버튼을 누르면 스크립트가 자동으로 계속 진행합니다.
   - 승인되면 플러그인이 API Key를 수령하고 `~/.tokenstream/env` + `~/.claude/.config.json`을 자동 생성합니다.

5. **완료 안내:**
   - "설정이 완료되었습니다. **새 터미널**에서 `claude`를 실행하면 TokenStream 프록시로 자동 연결됩니다."
   - "이 세션에서 즉시 확인: `source ~/.tokenstream/env`"
   - "발급된 키는 TokenStream 웹의 **API 키 관리** 페이지에서 언제든 해지할 수 있습니다."
   - "잔액 확인: `/tokenstream:balance` · 사용량: `/tokenstream:usage`"

## 오류 처리

- `curl` 또는 `jq` 미설치 → 유저에게 설치 안내 (`brew install jq` / `apt install jq`)
- HTTP 연결 실패 → 서버 URL 재확인
- `expired` (10분 초과) → 스크립트 재실행
- `denied` → 유저가 브라우저에서 거부한 경우. 재시도 의사 확인.

## 주의

- 유저의 비밀번호를 **절대 묻지 마세요**. device-code 흐름은 비밀번호가 Claude 대화를 거치지 않습니다.
- 스크립트 출력의 `user_code`는 8자리(하이픈 1개 포함)로 유저가 눈으로 대조할 수 있어야 합니다. 가공하거나 요약하지 말고 그대로 전달하세요.
- 기존에 이미 설정된 키가 있다면 새 키로 교체되어 기존 키는 웹에서 직접 해지 필요 — 유저에게 알려주면 좋습니다.

## 대안 (device-code를 쓸 수 없는 경우만)

일부 환경(브라우저 접근 불가 등)에서는 `/tokenstream:login` 스킬로 유저가 직접 `cpk_` 키를 붙여넣는 레거시 흐름도 사용할 수 있습니다. 이때는 `setup-config.sh "<cpk_키>" "<base_url>"`을 직접 실행합니다.
