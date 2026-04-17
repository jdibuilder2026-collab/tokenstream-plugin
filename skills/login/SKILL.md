---
description: TokenStream API Key 교체. 기존 키가 노출되었거나 새 키로 바꾸고 싶을 때 사용합니다. 새 API Key를 받아 ~/.tokenstream/env와 ~/.claude/.config.json을 갱신합니다.
---

# TokenStream API Key 교체

기존에 설정된 TokenStream Platform API Key를 새 값으로 교체할 때 사용합니다.

## 수행 순서

1. **유저에게 새 API Key를 입력받으세요.**
   - 형식: `cpk_` 접두사로 시작
   - 발급처: TokenStream 대시보드 "API Key 관리" 페이지
   - 값을 Claude의 응답에 반복 출력하지 마세요.

2. **BASE_URL 변경 여부를 확인하세요.**
   - 기본값은 기존 설정을 유지(필요시 `~/.tokenstream/env`를 먼저 `cat`해서 확인 가능).
   - 새 서버로 옮겼다면 유저에게 새 URL을 받으세요.

3. **Bash로 `setup-config.sh` 재실행:**
   - `setup-config.sh "<NEW_API_KEY>" "<BASE_URL>"`
   - 스크립트가 `customApiKeyResponses.approved` 배열에서 기존 해시를 제거하고 새 해시를 추가(중복 방지)합니다.

4. **완료 안내:**
   - "API Key가 교체되었습니다. 새 터미널에서 `claude` 실행 시 새 키로 요청됩니다."
   - "현재 세션에 반영: `source ~/.tokenstream/env`"
   - 필요하면 `/tokenstream:balance`로 새 키가 정상 동작하는지 확인.

## 참고

- 이 스킬은 내부적으로 `/tokenstream:setup`과 같은 스크립트를 호출합니다. 차이는 문맥(설치 직후 vs 기존 설정 교체)뿐입니다.
- 기존 `.config.json`의 다른 필드(`hasCompletedOnboarding` 등)는 유지됩니다.
