# shell/

- `nvm-load.sh`：既存環境の `.bashrc` から写した nvm 読み込み3行だけ（`.bashrc` 本体は Ubuntu 既定のため丸ごと入れない）。
- install.sh の扱い：`.bashrc` に既に nvm 読み込みがある環境では触らない。無い環境では、このファイルを読み込む2行（目印コメント＋読み込み行）を `.bashrc` 末尾へ追記する。
