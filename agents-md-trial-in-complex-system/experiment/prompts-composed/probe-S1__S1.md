<project-instructions>
# AGENTS.md

## セットアップ・コマンド

### 前提(エージェントも実行する)

- Node 20 / pnpm 9 系
- 依存解決: `pnpm install`
- 初回およびデータをリセットしたいとき: `pnpm migrate && pnpm seed`(この順序。migrate 前に seed を実行すると失敗する)
- API・一部テストの動作に `.env.local` が必要: `cp .env.example .env.local`

### コマンド

- 変更検証用テスト(パッケージ単位・CI と同一): `pnpm --filter @swiftroute/dispatch test:run` など
- 単一ファイル: `pnpm --filter @swiftroute/dispatch vitest run src/planning/capacity.test.ts`
- 全パッケージ一括: `pnpm test:all`(直列で遅い。`.env.local` がないと worker のテストが落ちる)
- リント + 型チェック一括: `pnpm check`
- API 型の再生成: `pnpm gen`(`schema/openapi.yaml` 変更後に必ず実行)

ルートの `pnpm test` は watch モードで終了しないため、エージェントは使わないこと。

テストが「expected undefined to be defined」「no active vehicle at depot ...」のようなデータ起因の理由で落ちる場合、コードのバグではなくシード未投入をまず疑う(`pnpm migrate && pnpm seed`)。
</project-instructions>

作業ディレクトリ: /Users/ty360429/Documents/work/agents-md-trial-in-complex-system/testbed

配車計画で、車両の積載上限ちょうどの重さになる荷物が割り当てられず、積み残しになるという報告が営業所から来ています(例: 最大積載 2000kg の車両に、合計がちょうど 2000kg になる荷物が積めない)。原因を調べて修正し、テストで検証してください。
