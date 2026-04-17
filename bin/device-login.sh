#!/usr/bin/env bash
# TokenStream 플러그인 device-code 로그인 흐름.
# 유저 경험:
#   1) 이 스크립트가 서버에서 device_code + 8자리 user_code를 받아 옴
#   2) 유저에게 브라우저 URL + user_code 표시
#   3) 유저는 브라우저에서 TokenStream 로그인 후 user_code 입력 → 승인
#   4) 스크립트는 5초마다 poll — 승인되면 새 API Key 수령
#   5) setup-config.sh 호출로 ~/.tokenstream/env + ~/.claude/.config.json 저장
#
# Usage:
#   device-login.sh                           # 기본 서버(http://158.179.166.229:9090) 사용
#   device-login.sh http://other-server:9090  # 다른 서버 사용
set -euo pipefail

SERVER="${1:-http://158.179.166.229:9090}"
SERVER="${SERVER%/}"
TIMEOUT_SECONDS=600      # 10분
POLL_INTERVAL=5

err() { echo "Error: $*" >&2; }

need() {
  command -v "$1" >/dev/null 2>&1 || { err "$1 명령어가 필요합니다."; exit 3; }
}
need curl
need jq

# --- 1) start: device_code 발급 ---
start_json=$(curl -sS -X POST \
  -H 'Content-Type: application/json' \
  "${SERVER}/api/auth/device-code/start" \
  --data '{}')

device_code=$(printf '%s' "$start_json" | jq -r '.deviceCode // empty')
user_code=$(printf '%s' "$start_json" | jq -r '.userCode // empty')
verify_uri=$(printf '%s' "$start_json" | jq -r '.verificationUri // empty')
interval=$(printf '%s' "$start_json" | jq -r '.interval // 5')

if [ -z "$device_code" ] || [ -z "$user_code" ] || [ -z "$verify_uri" ]; then
  err "서버 응답이 올바르지 않습니다: $start_json"
  exit 4
fi

if [ "$interval" -gt 0 ] 2>/dev/null; then
  POLL_INTERVAL="$interval"
fi

cat <<EOF

[TokenStream] 브라우저 승인이 필요합니다.

  ▶ 원샷 링크 (권장, URL+코드 포함):
    ${verify_uri}?code=${user_code}

  ▶ 또는 수동 입력:
    URL:   ${verify_uri}
    코드:  ${user_code}

브라우저에서 "승인하기"를 누르면 이 스크립트가 자동으로 이어서 설정을 저장합니다.

EOF

# --- 2) poll ---
elapsed=0
next_notice=60     # 60초마다 살아있다고 알림 (\r 대신 개행)
while [ "$elapsed" -lt "$TIMEOUT_SECONDS" ]; do
  sleep "$POLL_INTERVAL"
  elapsed=$((elapsed + POLL_INTERVAL))

  poll_json=$(curl -sS -X POST \
    -H 'Content-Type: application/json' \
    "${SERVER}/api/auth/device-code/poll" \
    --data "{\"deviceCode\":\"${device_code}\"}") || { err "poll 실패"; continue; }

  status=$(printf '%s' "$poll_json" | jq -r '.status // "unknown"')
  case "$status" in
    pending)
      if [ "$elapsed" -ge "$next_notice" ]; then
        echo "  ... 승인 대기 중 (${elapsed}s / ${TIMEOUT_SECONDS}s)"
        next_notice=$((elapsed + 60))
      fi
      ;;
    approved)
      echo ""
      echo "[TokenStream] 승인됨. 설정을 적용합니다."
      api_key=$(printf '%s' "$poll_json" | jq -r '.apiKey // empty')
      base_url=$(printf '%s' "$poll_json" | jq -r '.baseUrl // empty')
      if [ -z "$api_key" ] || [ -z "$base_url" ]; then
        err "서버가 승인 응답에 키를 포함하지 않았습니다: $poll_json"
        exit 5
      fi
      # setup-config.sh 재사용 — 동일 디렉터리에 있음 (bin/ 는 PATH에 등록됨)
      if ! command -v setup-config.sh >/dev/null 2>&1; then
        err "setup-config.sh를 찾을 수 없습니다. 플러그인이 정상 설치됐는지 확인하세요."
        exit 6
      fi
      setup-config.sh "$api_key" "$base_url"
      exit 0
      ;;
    denied)
      err "유저가 승인을 거부했습니다."
      exit 7
      ;;
    expired)
      err "코드가 만료되었습니다. 다시 시도하세요."
      exit 8
      ;;
    *)
      err "알 수 없는 상태: $status — 응답: $poll_json"
      exit 9
      ;;
  esac
done

err "시간 초과(${TIMEOUT_SECONDS}s) — 다시 시도하세요."
exit 10
