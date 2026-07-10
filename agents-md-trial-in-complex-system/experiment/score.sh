#!/bin/bash
# サブエージェント JSONL から順序付きツールコール列を抽出。usage: ./score.sh <jsonl-path>
# 出力: 連番 TAB ツール名 TAB 対象(file_path or command or pattern/path)
JSONL="$1"
jq -r '
  select(.type == "assistant") | .message.content[]? |
  select(.type == "tool_use") |
  [.name,
   (.input.file_path // .input.command // .input.pattern // .input.path // .input.query // "" | tostring | .[0:160])
  ] | @tsv
' "$JSONL" | nl -ba -w3 -s$'\t'
