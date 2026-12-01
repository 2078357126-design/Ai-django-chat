#!/bin/sh
# 每次出完新版跑一次：把 dist/ 的最新安装包放进暂存区，
# 再交给 launchd 同步到桌面「AI云最新版」，新版本自动覆盖旧的
ROOT="/Users/mac/Documents/Trae-CN/temp_20261116_01"
STAGE="$HOME/Library/Caches/aichat_release/latest"
AGENT_DIR="$HOME/Library/Application Support/AIChatSync"
PLIST="$HOME/Library/LaunchAgents/com.aichat.desktop-sync.plist"

mkdir -p "$STAGE" "$AGENT_DIR" || exit 1
cd "$ROOT/dist" || exit 1

for f in AI-Chat-All-Platforms.zip AI-Chat-All-Platforms2.zip AIChat-android.apk 使用说明.pdf; do
  [ -f "$f" ] || continue
  cp -f "$f" "$STAGE/$f" || exit 1
done
cp -f "$ROOT/version.json" "$STAGE/version.json" || exit 1

python3 - "$STAGE/version.json" "$STAGE/版本.txt" "$STAGE/AI-Chat-All-Platforms.zip" <<'PY'
import json, os, sys, datetime
ver = json.load(open(sys.argv[1], encoding='utf-8'))
when = datetime.datetime.fromtimestamp(os.path.getmtime(sys.argv[3])).strftime('%Y-%m-%d %H:%M')
with open(sys.argv[2], 'w', encoding='utf-8') as f:
    f.write(f"当前版本 {ver['versionName']}（versionCode {ver['versionCode']}）\n")
    f.write(f"打包时间 {when}\n")
    f.write("出新版本后会自动替换成最新的一份。\n")
PY

# launchd 读不到「文稿」目录，所以同步脚本放到 Application Support 里
cp -f "$ROOT/scripts/desktop_sync.sh" "$AGENT_DIR/sync.sh" || exit 1
chmod +x "$AGENT_DIR/sync.sh"

if ! grep -q "AIChatSync/sync.sh" "$PLIST" 2>/dev/null; then
  cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>com.aichat.desktop-sync</string>
<key>ProgramArguments</key><array><string>/bin/sh</string><string>$AGENT_DIR/sync.sh</string></array>
<key>WatchPaths</key><array><string>$STAGE</string></array>
<key>RunAtLoad</key><true/>
<key>ThrottleInterval</key><integer>15</integer>
<key>StandardErrorPath</key>
<string>$HOME/Library/Caches/aichat_desktop_sync.err</string>
</dict></plist>
EOF
  launchctl unload "$PLIST" 2>/dev/null || true
  launchctl load "$PLIST" 2>/dev/null || true
fi

launchctl kickstart -k "gui/$(id -u)/com.aichat.desktop-sync" 2>/dev/null || sh "$AGENT_DIR/sync.sh"
