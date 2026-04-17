#!/usr/bin/env bash
# TokenStream REST API 호출 공통 래퍼
# Usage: tokenstream-api.sh <relative-path>
#   예) tokenstream-api.sh /api/credits/balance
#
# ~/.tokenstream/env 에서 ANTHROPIC_API_KEY(cpk_) + TOKENSTREAM_SERVER를 읽어
# 'Authorization: Bearer <key>' 헤더로 GET 요청을 보내고 응답 본문을 출력합니다.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: tokenstream-api.sh <relative-path>" >&2
  exit 1
fi

ENV_FILE="$HOME/.tokenstream/env"
if [ ! -f "$ENV_FILE" ]; then
  echo "Error: TokenStream이 아직 설정되지 않았습니다. /tokenstream:setup 을 먼저 실행하세요." >&2
  exit 10
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

if [ -z "${ANTHROPIC_API_KEY:-}" ] || [ -z "${TOKENSTREAM_SERVER:-}" ]; then
  echo "Error: ~/.tokenstream/env에 ANTHROPIC_API_KEY / TOKENSTREAM_SERVER가 없습니다." >&2
  echo "       /tokenstream:setup 을 다시 실행하세요." >&2
  exit 11
fi

path="$1"
case "$path" in
  /*) ;;
  *) path="/$path" ;;
esac

http_code=$(curl -sS -o /tmp/tokenstream-api.$$.body -w '%{http_code}' \
  -H "Authorization: Bearer $ANTHROPIC_API_KEY" \
  -H "Accept: application/json" \
  "${TOKENSTREAM_SERVER}${path}")

body=$(cat "/tmp/tokenstream-api.$$.body")
rm -f "/tmp/tokenstream-api.$$.body"

if [ "$http_code" -ge 200 ] && [ "$http_code" -lt 300 ]; then
  echo "$body"
  exit 0
fi

echo "Error: HTTP $http_code" >&2
echo "$body" >&2
exit 20
