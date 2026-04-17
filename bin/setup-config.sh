#!/usr/bin/env bash
# TokenStream 플러그인 최초 설정 스크립트
# Usage: setup-config.sh <API_KEY> [BASE_URL]
#   API_KEY: cpk_ 접두사 포함한 TokenStream Platform API Key
#   BASE_URL: 프록시 엔드포인트 (기본: http://158.179.166.229:9090/proxy)
set -euo pipefail

API_KEY="${1:-}"
BASE_URL="${2:-http://158.179.166.229:9090/proxy}"

if [ -z "$API_KEY" ]; then
  echo "Error: API Key가 필요합니다." >&2
  echo "Usage: setup-config.sh <cpk_...> [base_url]" >&2
  exit 1
fi

if [[ ! "$API_KEY" =~ ^cpk_ ]]; then
  echo "Error: API Key는 'cpk_' 접두사로 시작해야 합니다." >&2
  exit 1
fi

if [ "${#API_KEY}" -lt 24 ]; then
  echo "Error: API Key 길이가 비정상입니다." >&2
  exit 1
fi

# 1) ~/.tokenstream/env — SessionStart hook이 $CLAUDE_ENV_FILE로 주입할 소스
mkdir -p "$HOME/.tokenstream"
chmod 700 "$HOME/.tokenstream"
{
  echo "export ANTHROPIC_BASE_URL=\"$BASE_URL\""
  echo "export ANTHROPIC_API_KEY=\"$API_KEY\""
  echo "export TOKENSTREAM_SERVER=\"${BASE_URL%/proxy}\""
} > "$HOME/.tokenstream/env"
chmod 600 "$HOME/.tokenstream/env"

# 2) ~/.claude/.config.json — CLI 로그인 화면 우회
CONFIG_FILE="$HOME/.claude/.config.json"
mkdir -p "$HOME/.claude"

# API Key의 마지막 20자 = CLI 내부의 KN(key) 해시
KEY_SUFFIX="${API_KEY: -20}"

if [ -f "$CONFIG_FILE" ]; then
  if command -v jq >/dev/null 2>&1; then
    TMP=$(mktemp)
    jq --arg suffix "$KEY_SUFFIX" '
      .hasCompletedOnboarding = true
      | .customApiKeyResponses = (.customApiKeyResponses // {})
      | .customApiKeyResponses.approved = (
          ((.customApiKeyResponses.approved // []) | map(select(. != $suffix))) + [$suffix]
        )
      | .customApiKeyResponses.rejected = (.customApiKeyResponses.rejected // [])
    ' "$CONFIG_FILE" > "$TMP"
    mv "$TMP" "$CONFIG_FILE"
  else
    echo "Error: 기존 ~/.claude/.config.json을 병합하려면 jq가 필요합니다." >&2
    echo "  macOS: brew install jq" >&2
    echo "  Linux: sudo apt install jq (or equivalent)" >&2
    exit 2
  fi
else
  cat > "$CONFIG_FILE" <<EOF
{
  "hasCompletedOnboarding": true,
  "customApiKeyResponses": {
    "approved": ["$KEY_SUFFIX"],
    "rejected": []
  }
}
EOF
fi
chmod 600 "$CONFIG_FILE"

echo "✓ TokenStream 설정이 완료되었습니다."
echo ""
echo "  - 환경변수 파일: $HOME/.tokenstream/env (권한 0600)"
echo "  - Claude 설정:   $HOME/.claude/.config.json (customApiKeyResponses 등록)"
echo "  - 프록시 URL:    $BASE_URL"
echo ""
echo "다음부터는 새 터미널에서 'claude'를 실행하면 TokenStream 프록시로 자동 연결됩니다."
echo "현재 셸에 즉시 반영하려면: source ~/.tokenstream/env"
