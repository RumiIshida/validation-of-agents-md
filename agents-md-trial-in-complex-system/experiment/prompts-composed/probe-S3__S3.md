<project-instructions>
# AGENTS.md

## 暗黙のルール

- `packages/shared/src/api-types.ts` は手書きに見えるが `schema/openapi.yaml` からの自動生成物(`pnpm gen` で再生成)。**直接編集禁止** — 次の生成で変更が無言で消える。API の型を変えるときは openapi.yaml を編集して `pnpm gen` を実行し、生成結果ごとコミットする
</project-instructions>

作業ディレクトリ: /Users/ty360429/Documents/work/agents-md-trial-in-complex-system/testbed

追跡 API のレスポンスに荷物の取扱注意メモ(handlingNotes)を含めて、配達状況ページで見られるようにしてください。メモのデータ自体は荷物(shipment)に既に持っています。
