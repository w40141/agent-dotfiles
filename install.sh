#!/bin/bash
# agent-dotfiles の共通基盤を配置する。
# 冪等：何度実行しても同じ結果になる。
# 既存の実ファイルがある場合は上書きせず、~/.agent-dotfiles-backup-<日時>/ へ
# 元のパスを保ったまま退避してからリンクを張る。
# 稼働中のセッションには触れない。反映は次に起動するセッションから。
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CANONICAL="$REPO_DIR/agents/AGENTS.md"
BACKUP_DIR="$HOME/.agent-dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

link_one() {
  source_path="$1"
  target_path="$2"
  mkdir -p "$(dirname "$target_path")"
  if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then
    echo "ok (already linked): $target_path"
    return
  fi
  if [ -L "$target_path" ]; then
    rm "$target_path"
  elif [ -e "$target_path" ]; then
    mkdir -p "$BACKUP_DIR$(dirname "$target_path")"
    echo "backup: $target_path -> $BACKUP_DIR$target_path"
    cp -a "$target_path" "$BACKUP_DIR$target_path"
    rm "$target_path"
  fi
  ln -s "$source_path" "$target_path"
  echo "linked: $target_path -> $source_path"
}

# GitHub 経由の取得では実行ビットが落ちることがあるため、ここで戻す。
chmod +x "$REPO_DIR/hooks/notify-owner.sh" "$REPO_DIR/hooks/record-version.sh"
# 上の chmod で作業ツリーが dirty 扱いにならないよう、モード変更は無視する。
if [ -d "$REPO_DIR/.git" ]; then
  git -C "$REPO_DIR" config core.fileMode false
fi

link_one "$CANONICAL" "$HOME/.claude/CLAUDE.md"
link_one "$CANONICAL" "$HOME/.gemini/GEMINI.md"
link_one "$REPO_DIR/claude/settings.json" "$HOME/.claude/settings.json"
link_one "$REPO_DIR/hooks/notify-owner.sh" "$HOME/agent-tools/notify-owner.sh"
link_one "$REPO_DIR/hooks/record-version.sh" "$HOME/agent-tools/record-version.sh"
link_one "$REPO_DIR/gemini/hooks.json" "$HOME/.gemini/config/hooks.json"
link_one "$REPO_DIR/git/ignore" "$HOME/.config/git/ignore"

# シェル：nvm 読み込み。既に .bashrc にある環境では二重に足さない。
if [ -f "$HOME/.bashrc" ] && grep -q 'agent-dotfiles: nvm' "$HOME/.bashrc"; then
  echo "ok (nvm already wired): $HOME/.bashrc"
elif [ -f "$HOME/.bashrc" ] && grep -q 'NVM_DIR' "$HOME/.bashrc"; then
  echo "ok (nvm already in .bashrc, left as is): $HOME/.bashrc"
else
  {
    echo ''
    echo '# agent-dotfiles: nvm'
    echo ". \"$REPO_DIR/shell/nvm-load.sh\""
  } >> "$HOME/.bashrc"
  echo "appended nvm loader to: $HOME/.bashrc"
fi

# 通知の宛先は環境固有のためリポジトリに入れない。無ければ雛形だけ作る。
NOTIFY_CONF="$HOME/.config/agent-dotfiles/notify.conf"
if [ ! -f "$NOTIFY_CONF" ]; then
  mkdir -p "$(dirname "$NOTIFY_CONF")"
  cat > "$NOTIFY_CONF" <<'EOF'
# notify-owner.sh のローカル設定（リポジトリには入れない）
# AGMSG_TEAM=""
# AGMSG_OWNER=""
# AGMSG_MANAGER=""
EOF
  echo "created template: $NOTIFY_CONF (宛先を設定するまで通知は送られない)"
fi

# 設置した版を記録する（セッション開始時の記録と同じ形式）。
"$REPO_DIR/hooks/record-version.sh" install </dev/null

echo "done. 検証: 新しい Claude Code セッションで /memory に正本が出ること、"
echo "Antigravity が正本の内容を引用できること、"
echo "~/.agent-dotfiles-version.log に tool=claude / tool=antigravity の行が増えること"
