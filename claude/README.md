# claude/

- `CLAUDE.md`：橋渡し予備。シンボリックリンクが使えない場合に `~/.claude/CLAUDE.md` へ置く。
- `settings.json`：既存環境の設定を写したもの（theme、Notification／Stop フック、env `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1`）。実物との差分は版記録用の SessionStart フック1件だけ。install.sh が `~/.claude/settings.json` へリンクする。
