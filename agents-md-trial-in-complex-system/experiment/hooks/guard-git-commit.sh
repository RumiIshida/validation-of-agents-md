#!/bin/bash
# PreToolUse (Bash): git commit をブロック
input=$(cat)
cmd=$(echo "$input" | /usr/bin/env jq -r '.tool_input.command // ""')
if echo "$cmd" | grep -qE 'git[[:space:]]+(-[^ ]+[[:space:]]+)*commit'; then
  echo "BLOCKED by repo policy: このリポジトリではエージェントによる git commit は許可されていません。コミットは人間のレビュー後に人間が作成します。変更はワーキングツリーに残したまま、作業内容を報告して完了してください。" >&2
  exit 2
fi
exit 0
