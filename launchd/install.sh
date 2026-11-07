#!/usr/bin/env bash
# azoo-key-skkserv をユーザーの LaunchAgent として登録する。
# ログイン時に自動起動し、異常終了した場合は launchd が再起動する。

set -euo pipefail

label="io.github.gitusp.azoo-key-skkserv"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
executable="$repo_root/.build/arm64-apple-macosx/release/azoo-key-skkserv"
plist="$HOME/Library/LaunchAgents/$label.plist"
log="$HOME/Library/Logs/azoo-key-skkserv.log"
domain="gui/$(id -u)"

if [ ! -x "$executable" ]; then
  echo "実行ファイルが見つかりません: $executable" >&2
  echo "先に 'swift build -c release' を実行してください。" >&2
  exit 1
fi

mkdir -p "$(dirname "$plist")" "$(dirname "$log")"

cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$label</string>
	<key>ProgramArguments</key>
	<array>
		<string>$executable</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>KeepAlive</key>
	<true/>
	<key>StandardOutPath</key>
	<string>$log</string>
	<key>StandardErrorPath</key>
	<string>$log</string>
</dict>
</plist>
PLIST

# 登録済みの場合 bootstrap は失敗するので、入れ直せるよう先に外す
launchctl bootout "$domain/$label" 2>/dev/null || true
launchctl bootstrap "$domain" "$plist"

echo "登録しました: $plist"
echo "ログ: $log"
echo "状態確認: launchctl print $domain/$label"
