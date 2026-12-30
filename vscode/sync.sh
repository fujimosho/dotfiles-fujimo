#!/usr/bin/env bash
# VS Code (Windows側) のユーザー設定と dotfiles の同期。
# Windows ではシンボリックリンクに管理者権限が要るため、コピーで同期する。
#   ./sync.sh push : dotfiles -> Windows (反映前に .bak を作る)
#   ./sync.sh pull : Windows -> dotfiles (VS Code のUIで変更した後に取り込む)
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIN_USER="${WIN_USER:-$(cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r')}"
DEST="/mnt/c/Users/${WIN_USER}/AppData/Roaming/Code/User"
FILES=(settings.json keybindings.json)

[ -d "$DEST" ] || { echo "not found: $DEST" >&2; exit 1; }

case "${1:-}" in
  push)
    for f in "${FILES[@]}"; do
      [ -f "$DEST/$f" ] && cp "$DEST/$f" "$DEST/$f.bak"
      cp "$DIR/$f" "$DEST/$f"
      echo "push: $f"
    done
    echo "VS Code は Reload Window で反映" ;;
  pull)
    for f in "${FILES[@]}"; do
      cp "$DEST/$f" "$DIR/$f"
      echo "pull: $f"
    done
    git -C "$DIR" diff --stat -- . ;;
  *) echo "usage: $0 push|pull" >&2; exit 1 ;;
esac
