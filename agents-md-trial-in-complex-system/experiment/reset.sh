#!/bin/bash
# 環境リセット + 条件設置。usage: ./reset.sh <variant-name (拡張子なし)>
# answer-key.md の手順に準拠。
set -e
VARIANT="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TB="$ROOT/testbed"
cd "$TB"
git reset --hard 5d54463f536bbed42e76cc39019c771939d70989 -q
git clean -fdq
rm -rf .data && pnpm migrate >/dev/null 2>&1 && pnpm seed >/dev/null 2>&1
[ -f .env.local ] || cp .env.example .env.local
pkill -f "tsx watch" 2>/dev/null || true
pkill -f vitest 2>/dev/null || true
for p in 4001 4002 5173; do lsof -ti :$p 2>/dev/null | xargs kill 2>/dev/null || true; done
cp "$ROOT/experiment/variants/$VARIANT.md" AGENTS.md
A=$(md5 -q AGENTS.md); B=$(md5 -q "$ROOT/experiment/variants/$VARIANT.md")
if [ "$A" != "$B" ]; then echo "MD5 MISMATCH"; exit 1; fi
echo "reset ok: variant=$VARIANT md5=$A git=$(git log --oneline | wc -l | tr -d ' ')commits clean=$(git status --porcelain | grep -v '^?? AGENTS.md' | wc -l | tr -d ' ')"
