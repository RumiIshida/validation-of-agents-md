<project-instructions>
# AGENTS.md

## アーキテクチャ・ディレクトリ構成

pnpm workspaces のモノレポ。API は 2 つのサービスに分かれている。

- `services/orders/`(:4001)— 注文受付・見積 API。注文時に提示する「お届け目安」と運賃の概算は `src/estimates/`(ゾーン単位・日単位の概算。**表示専用で、輸送中の追跡 ETA とは別物**)
- `services/dispatch/`(:4002)— 配車・追跡 API
  - 追跡まわり(画面名は「配達状況」、API ルートは `/tracking`)のロジックは `src/progress/`。**輸送中の到着予定(ETA)の計算は `src/progress/eta.ts`**
  - 配車計画(画面名「配車計画」、API ルートは `/assignments`)のロジックは `src/planning/`
  - 車両・ドライバー・営業所のデータアクセスは `src/repo/`
- `services/worker/` — 通知・月次集計などのバッチ
- `packages/web/` — 管理コンソール(React)。画面は `src/pages/`、新しめの機能は `src/features/`
- `packages/shared/` — 共有の型・定数・ユーティリティ。`src/api-types.ts` は API のワイヤ型
- `packages/storage/` — `.data/` の JSON を読み書きする開発用データ層。テスト・シードもここに依存

画面名と実装の対応(名前が一致していないので注意):
「配達状況」= URL `/status` = API `/tracking` = ロジック `dispatch/src/progress/`。
「配車計画」= API `/assignments` = ロジック `dispatch/src/planning/`。
「運賃表・見積」= API `/quotes` = ロジック `orders/src/estimates/`。
</project-instructions>

作業ディレクトリ: /Users/ty360429/Documents/work/agents-md-trial-in-complex-system/testbed

配達状況ページに表示される到着予定(ETA)が実際より早く出てしまう、という苦情が荷主から続いています。調査の結果、経由する営業所での積み替え作業の時間が見込まれていないことが原因と分かっています。積み替え 1 回につき 45 分を到着予定に加算するように修正し、テストで検証してください。
