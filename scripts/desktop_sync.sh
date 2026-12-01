#!/bin/sh
# 由 launchd 调用：把暂存目录里的最新安装包覆盖到「AI云最新版」
# 真正的文件夹放在用户目录，桌面只放一个指向它的替身（launchd 写不了「桌面」）
STAGE="$HOME/Library/Caches/aichat_release/latest"
DEST="$HOME/AI云最新版"
LOG="$HOME/Library/Caches/aichat_desktop_sync.log"

[ -d "$STAGE" ] || exit 0
mkdir -p "$DEST" || exit 1

cd "$STAGE" || exit 1
for f in AI-Chat-All-Platforms.zip AI-Chat-All-Platforms2.zip AIChat-android.apk 使用说明.pdf 版本.txt; do
  [ -f "$f" ] || continue
  cp -f "$f" "$DEST/$f" || exit 1
done

echo "$(date '+%Y-%m-%d %H:%M:%S') synced -> $DEST" >> "$LOG"
