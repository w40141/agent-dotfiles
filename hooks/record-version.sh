#!/bin/sh
# record-version.sh <claude|antigravity|install>
# セッション開始時に、このリポジトリの版（コミットハッシュ）を記録する。
# 記録先は ~/.agent-dotfiles-version.log（1行1件、追記のみ）。
# 失敗しても呼び出し元（エージェントのセッション）を止めないため常に exit 0。
# Antigravity のフックは stdout に JSON を返す契約のため、そちらだけ {} を出す。
tool="${1:-unknown}"
input="$(cat 2>/dev/null || true)"

self="$(readlink -f "$0" 2>/dev/null || printf '%s' "$0")"
repo_dir="$(dirname "$(dirname "$self")")"

commit="$(git -C "$repo_dir" rev-parse HEAD 2>/dev/null || printf 'unknown')"
dirty=""
if [ -n "$(git -C "$repo_dir" status --porcelain 2>/dev/null)" ]; then
  dirty="+dirty"
fi

# フック入力 JSON から session id と cwd だけ取り出す（取れなければ空）。
meta="$(printf '%s' "$input" | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
except Exception:
    d={}
session=d.get("session_id") or d.get("conversationId") or ""
cwd=d.get("cwd") or ""
print(session)
print(cwd)' 2>/dev/null)"
session="$(printf '%s\n' "$meta" | sed -n '1p')"
cwd="$(printf '%s\n' "$meta" | sed -n '2p')"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '%s tool=%s commit=%s%s session=%s cwd=%s\n' \
  "$ts" "$tool" "$commit" "$dirty" "$session" "$cwd" \
  >> "$HOME/.agent-dotfiles-version.log" 2>/dev/null || true

if [ "$tool" = "antigravity" ]; then
  printf '{}\n'
fi
exit 0
