#!/bin/bash
# Notification hook: Telegram으로 Claude Code 이벤트 알림
EVENT_TYPE="${1:-unknown}"
source ~/.claude/channels/telegram/.env 2>/dev/null
CHAT_ID="${TELEGRAM_CHAT_ID:-}"
[[ -z "$TELEGRAM_BOT_TOKEN" || -z "$CHAT_ID" ]] && exit 0

case "$EVENT_TYPE" in
  permission) MSG="⚠️ Claude Code: 권한 승인 대기 중" ;;
  idle)       MSG="💤 Claude Code: 입력 대기 중" ;;
  *)          MSG="🔔 Claude Code: $EVENT_TYPE" ;;
esac

curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  -d "chat_id=${CHAT_ID}" -d "text=${MSG}" > /dev/null 2>&1 &
exit 0
