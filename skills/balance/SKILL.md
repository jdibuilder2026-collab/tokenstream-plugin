---
description: TokenStream 크레딧 잔액과 배정된 셀러 상태를 조회합니다. 남은 토큰, 최근 사용량, 현재 배정된 셀러의 OAuth 연결 상태를 확인할 수 있습니다.
---

# TokenStream 잔액 조회

유저의 TokenStream 크레딧 잔액과 셀러 배정 상태를 보여줍니다.

## 수행 순서

1. **Bash 툴로 두 엔드포인트 조회** (플러그인 `bin/`이 PATH에 있으므로 이름으로 호출):
   - 잔액: `tokenstream-api.sh /api/credits/balance`
   - 배정 셀러 상태: `tokenstream-api.sh /api/credits/assignment`

2. **각 JSON 응답을 한글로 간결하게 요약해서 유저에게 보여주세요.** 예시 포맷:

   ```
   💰 잔액
     - 현재 크레딧: <balance> 토큰
     - 이번 달 사용: <used_this_month> 토큰
     - 총 충전: <total_topup> 토큰

   🔗 셀러 연결
     - 배정된 셀러: <seller_display_name>
     - OAuth 상태: <connected / disconnected>
     - 동시접속: <current_active_users> / <max_concurrent_users>
   ```

   실제 JSON 필드명은 서버 응답에 따라 적절히 매핑하세요. 응답에 없는 필드는 표시 생략.

3. **오류 처리:**
   - `tokenstream-api.sh`가 exit code 10 (설정 없음)을 반환하면 유저에게 `/tokenstream:setup` 실행을 안내.
   - HTTP 401/403이면 API Key가 만료됐을 수 있음 → `/tokenstream:login`으로 교체 안내.
   - HTTP 5xx이면 TokenStream 서버 상태 확인 요청.

## 주의

- API Key 원문을 출력하지 마세요.
- 응답 JSON 원문은 유저가 요청하지 않는 한 그대로 덤프하지 말고, 위 요약 포맷으로 가공해서 보여주세요.
