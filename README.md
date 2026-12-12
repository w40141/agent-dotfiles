# agent-dotfiles

AI エージェント（Claude Code／Antigravity）の共通基盤を、正本1か所の Git リポジトリで管理する。

通常の dotfiles と分ける理由：中身の中心はシェル設定ではなく、AI の共通ルール・設定・hook であり、リポジトリ名だけで用途が分かる方がよいため。

プロジェクト固有のルールは各リポジトリの `AGENTS.md` に置き、ここには全プロジェクト共通のものだけを置く。

## 構成

```
agent-dotfiles/
  agents/AGENTS.md        正本。グローバル共通ルール（10条）はここだけを編集する
  claude/CLAUDE.md        橋渡し予備（リンクが使えない場合）
  claude/settings.json    Claude Code 設定（theme、フック、env）
  gemini/GEMINI.md        橋渡し予備（同上）
  gemini/hooks.json       Antigravity のグローバルフック（版記録）
  hooks/notify-owner.sh   Claude Code の Notification／Stop フック先
  hooks/record-version.sh 版記録（セッション開始時にコミットハッシュを記録）
  git/ignore              ~/.config/git/ignore の中身
  shell/nvm-load.sh       .bashrc の nvm 読み込み3行
  skills/README.md        グローバル skill の置き場（未使用）
  examples/               最小化試行の物差し（例のセット）
  PROCEDURE.md            最小化試行の手順
  install.sh              配置スクリプト
  README.md               本ファイル
```

## 入れないもの（public 前提のため厳格に守る）

- トークン、認証情報、SSH 鍵、固有値、個人名・プロジェクト名などの固有名詞。迷うものは入れない
- `~/.gemini/antigravity-cli/settings.json`（許可リスト。伝言の文面が入るため）
- `~/.claude.json`（machineID／userID／oauthAccount／プロジェクト履歴を含む）
- 履歴・ログ類、データ・道具の置き場（`go`、`tools`、`.agmsg` 等）
- プロジェクト固有のルール、コマンド、役割分担

## 配置

```bash
git clone <このリポジトリのURL> ~/agent-dotfiles
bash ~/agent-dotfiles/install.sh
```

配置方式はシンボリックリンク。取り込み記法はツールごとに違う（Claude は `@path`、Antigravity は `@[label](path)`）ため、記法差を避けられるリンクを既定にする。

- `~/.claude/CLAUDE.md` → `~/agent-dotfiles/agents/AGENTS.md`
- `~/.gemini/GEMINI.md` → `~/agent-dotfiles/agents/AGENTS.md`
- `~/.claude/settings.json` → `~/agent-dotfiles/claude/settings.json`
- `~/.gemini/config/hooks.json` → `~/agent-dotfiles/gemini/hooks.json`
- `~/agent-tools/notify-owner.sh` → `~/agent-dotfiles/hooks/notify-owner.sh`
- `~/agent-tools/record-version.sh` → `~/agent-dotfiles/hooks/record-version.sh`
- `~/.config/git/ignore` → `~/agent-dotfiles/git/ignore`
- 通知の宛先は環境固有のためリポジトリに入れず、`~/.config/agent-dotfiles/notify.conf` に置く（install.sh が雛形を作る。未設定なら通知は送られない）
- nvm 読み込みは、`.bashrc` に既にある環境では触らず、無い環境では `shell/nvm-load.sh` を読み込む行を追記する

`install.sh` は冪等。同名の実ファイルが既にある場合は上書きせず、`~/.agent-dotfiles-backup-<日時>/` へ元のパスを保ったまま退避してからリンクを張る。稼働中のセッションには触れず、反映は次に起動するセッションから。

## 版記録

セッションがどの版のルールで起動したかを後から特定できるよう、開始時に記録する。

- Claude Code：`claude/settings.json` の SessionStart フック
- Antigravity：`gemini/hooks.json` の SessionStart フック
- 記録先は `~/.agent-dotfiles-version.log`（1行1件：時刻、tool、コミットハッシュ、未コミット変更があれば `+dirty`、session id、cwd）
- `install.sh` の実行時も `tool=install` で1行記録する

## 運用

1. 変更はこのリポジトリへのコミットで行い、設置先では `git pull` して `install.sh` を再実行する
2. 検証：新しい Claude Code セッションで `/memory` に正本のパスが出ること、Antigravity がグローバルルールの内容を引用できること、版記録ログに両方の行が増えること
3. 最小化試行（PROCEDURE.md）もこのリポジトリで回す

