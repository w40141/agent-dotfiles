# hooks/

- `notify-owner.sh`：Claude Code の Notification／Stop フックから agmsg で知らせる。宛先（チーム名・owner・管理層の名前）は環境固有のため、このリポジトリには置かず `~/.config/agent-dotfiles/notify.conf` から読む。設定が無ければ何もしない。install.sh が `~/agent-tools/notify-owner.sh` へリンクし、設定ファイルが無ければ雛形を作る。
- `record-version.sh`：版記録。セッション開始時にこのリポジトリのコミットハッシュを `~/.agent-dotfiles-version.log` へ1行追記する。Claude Code は `claude/settings.json` の SessionStart、Antigravity は `gemini/hooks.json` の SessionStart から呼ぶ。install.sh が `~/agent-tools/record-version.sh` へリンクする。
