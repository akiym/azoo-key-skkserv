#!/usr/bin/env bash
# install.sh で登録した LaunchAgent を解除して plist を削除する。

set -euo pipefail

label="io.github.gitusp.azoo-key-skkserv"
plist="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"

launchctl bootout "$domain/$label" 2>/dev/null || true
rm -f "$plist"

echo "解除しました: $label"
