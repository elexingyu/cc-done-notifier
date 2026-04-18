#!/bin/bash
# 按优先级检测运行中的编辑器，发送 macOS 通知并激活对应应用
# 支持 Claude Code 和 OpenAI Codex，自动检测调用来源显示对应标题
# 通知策略：osascript 优先（无需额外权限）

# 自动检测调用来源：如果脚本路径包含 .codex 则为 Codex，否则为 Claude Code
SCRIPT_PATH="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
if [[ "$SCRIPT_PATH" == *".codex"* ]]; then
  TITLE="Codex"
else
  TITLE="Claude Code"
fi

ACTIVATED=""
for APP in "Zed" "Cursor" "Code" "iTerm2" "Warp" "Ghostty" "Terminal"; do
  RUNNING=$(osascript -e "application \"$APP\" is running" 2>/dev/null)
  if [ "$RUNNING" = "true" ]; then
    # 发送系统通知（osascript，无需额外授权）
    osascript -e "display notification \"任务完成 ✅\" with title \"$TITLE\" sound name \"Glass\"" 2>/dev/null
    # 激活编辑器（让窗口浮到前台）
    osascript -e "tell application \"$APP\" to activate" 2>/dev/null
    ACTIVATED="$APP"
    break
  fi
done

if [ -z "$ACTIVATED" ]; then
  osascript -e "display notification \"任务完成 ✅\" with title \"$TITLE\" sound name \"Glass\"" 2>/dev/null
fi
