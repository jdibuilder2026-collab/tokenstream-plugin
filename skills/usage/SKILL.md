---
description: 최근 TokenStream 사용량을 조회합니다. API Key별 요청 수, 총 토큰, 평균 응답시간 등을 요약해 보여줍니다. 기간은 기본 7일이며 인자로 일수를 지정할 수 있습니다.
---

# TokenStream 사용량 조회

유저가 최근 기간 동안 TokenStream을 얼마나 썼는지 API Key별로 요약합니다.

## 인자

- `$ARGUMENTS`: 조회 기간(일수). 비어 있으면 기본 7. 예: `/tokenstream:usage 30` → 30일.

## 수행 순서

1. **기간 결정:** `$ARGUMENTS`가 숫자면 그 값, 아니면 7. (범위: 1~365)

2. **Bash로 조회:**
   - `tokenstream-api.sh "/api/usage/by-api-key?days=<days>"`

3. **응답을 한글 표로 요약:** 각 API Key마다

   ```
   📊 최근 <N>일 사용량

   [Key 이름]  요청 <n>회  |  총 토큰 <sum>  |  평균 응답 <ms>ms
   ...
   총합: 요청 <sum>회 / 토큰 <sum>
   ```

   - 응답 배열이 비어 있으면 "최근 <N>일간 사용 기록이 없습니다."
   - 응답 필드명은 서버 응답에 맞게 매핑하세요.

4. **오류 처리:**
   - exit 10 → `/tokenstream:setup` 안내
   - HTTP 401/403 → `/tokenstream:login` 안내
   - 그 외는 오류 메시지와 함께 재시도 권장

## 주의

- API Key 원문은 출력 금지.
- 응답이 너무 길면 상위 10개 Key만 표시하고 나머지는 "...외 N개"로 축약.
