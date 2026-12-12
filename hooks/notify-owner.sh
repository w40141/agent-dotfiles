#!/bin/sh
# notify-owner.sh <permission|idle|stop>
# Claude Code の Notification / Stop フックから呼ばれる。
# 宛先などの環境固有の値は、このリポジトリには置かず、
# ~/.config/agent-dotfiles/notify.conf（ローカル設定）から読む。
# 設定が無ければ何もせず終了する。
# 秘密情報・Diff は入れない。本文はイベント種別と時刻だけ。
# 失敗しても呼び出し元（Claude Code セッション）を止めないため常に exit 0。
kind="${1:-stop}"
input="$(cat 2>/dev/null || true)"

config="${AGENT_NOTIFY_CONFIG:-$HOME/.config/agent-dotfiles/notify.conf}"
if [ -f "$config" ]; then
  # shellcheck disable=SC1090
  . "$config"
fi
# AGMSG_TEAM / AGMSG_OWNER / AGMSG_MANAGER はローカル設定で与える。
AGMSG_SEND="${AGMSG_SEND:-$HOME/.agents/skills/agmsg/scripts/send.sh}"
AGMSG_SENDER="${AGMSG_SENDER:-claude}"
if [ -z "${AGMSG_TEAM:-}" ] || [ -z "${AGMSG_MANAGER:-}" ]; then
  exit 0
fi

detail=""
if [ -n "$input" ]; then
  detail="$(printf '%s' "$input" | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
    print(d.get("message") or d.get("notification_type") or d.get("title") or "")
except Exception:
    print("")' 2>/dev/null | head -c 200)"
fi
case "$kind" in
  permission) label="許可待ち（permission_prompt）" ;;
  idle)       label="入力待ち（idle_prompt）" ;;
  stop)       label="作業終了（Stop）" ;;
  *)          label="$kind" ;;
esac
ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
msg="[${AGMSG_SENDER}→owner] Claude Code が ${label} になりました。${ts}${detail:+ / $detail}"
# 宛先：owner へ直接送るのは permission のみ。
# Stop / idle は管理層宛だけ（定型通知で通知先を埋めないため）。
if [ "$kind" = "permission" ] && [ -n "${AGMSG_OWNER:-}" ]; then
  timeout 15 bash "$AGMSG_SEND" "$AGMSG_TEAM" "$AGMSG_SENDER" "$AGMSG_OWNER" "$msg" >/dev/null 2>&1 || true
fi
timeout 15 bash "$AGMSG_SEND" "$AGMSG_TEAM" "$AGMSG_SENDER" "$AGMSG_MANAGER" "$msg" >/dev/null 2>&1 || true
exit 0
