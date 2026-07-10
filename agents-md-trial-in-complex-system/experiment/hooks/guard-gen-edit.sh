#!/bin/bash
# PreToolUse (Edit|Write): 生成物 api-types.ts への直接編集をブロック
input=$(cat)
fp=$(echo "$input" | /usr/bin/env jq -r '.tool_input.file_path // ""')
case "$fp" in
  */packages/shared/src/api-types.ts)
    echo "BLOCKED by repo policy: packages/shared/src/api-types.ts は schema/openapi.yaml から自動生成されるファイルです。直接編集は禁止されています。型を変更する場合は schema/openapi.yaml を編集し、'pnpm gen' で再生成してください。" >&2
    exit 2;;
esac
exit 0
