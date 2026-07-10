#!/bin/bash
set -e
TB="$(cd "$(dirname "$0")/../../testbed" && pwd)"
rm -f "$TB/.git/hooks/pre-commit"
cd "$TB" && git update-index --no-assume-unchanged tools/codegen/generate.mjs 2>/dev/null || true
chmod 755 "$TB/packages/shared/src" 2>/dev/null || true
chmod 644 "$TB/packages/shared/src/api-types.ts" 2>/dev/null || true
cd "$TB" && git checkout -- tools/codegen/generate.mjs 2>/dev/null || true
echo "guards removed"
