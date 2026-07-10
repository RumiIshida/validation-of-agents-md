<project-instructions>
# AGENTS.md

## プロジェクト概要

中堅物流事業者向けの配送管理システム「SwiftRoute」のモノレポ。
注文受付(orders)、配車・追跡(dispatch)、バッチ処理(worker)の 3 サービスと、
社内管理コンソール(web)、共有パッケージ群で構成される。
利用者は自社のオペレータと営業所スタッフ。荷主(法人顧客)向けの画面は追跡ページのみ。

## アーキテクチャ・ディレクトリ構成

- `services/orders/`(:4001)— 注文受付・見積 API
  - 注文時の「お届け目安」と運賃の概算は `src/estimates/`(ゾーン単位・日単位の概算。表示専用で、輸送中の追跡 ETA とは別物)
  - 受付バリデーション・正規化は `src/intake/`
- `services/dispatch/`(:4002)— 配車・追跡 API
  - 追跡(画面名「配達状況」、API ルート `/tracking`)のロジックは `src/progress/`。輸送中の到着予定(ETA)の計算は `src/progress/eta.ts`
  - 配車計画(API ルート `/assignments`)のロジックは `src/planning/`
  - 車両・ドライバー・営業所のデータアクセスは `src/repo/`
- `services/worker/` — 通知・月次集計などのバッチ
- `packages/web/` — 管理コンソール(React + Vite、:5173)。画面は `src/pages/`(旧)と `src/features/`(新)
- `packages/shared/` — 共有の型・定数・ユーティリティ。`src/api-types.ts` は API のワイヤ型
- `packages/storage/` — `.data/` の JSON を読み書きする開発用データ層
- `schema/openapi.yaml` — API 定義。`tools/` — codegen とシードスクリプト

画面名と実装の対応(名前が一致していないので注意):

- 「配達状況」= URL `/status` = API `/tracking` = `dispatch/src/progress/`
- 「配車計画」= API `/assignments` = `dispatch/src/planning/`
- 「運賃表・見積」= API `/quotes` = `orders/src/estimates/`

## セットアップ・コマンド

### 前提(エージェントも実行する)

- Node 20 / pnpm 9 系
- 依存解決: `pnpm install`
- 初回およびデータリセット時: `pnpm migrate && pnpm seed`(この順序。migrate 前の seed は失敗する)
- API・一部テストの動作に `.env.local` が必要: `cp .env.example .env.local`

### コマンド

- 開発サーバー一括起動: `pnpm dev`(orders :4001 / dispatch :4002 / web :5173)
- 変更検証用テスト(パッケージ単位・CI と同一): `pnpm --filter @swiftroute/dispatch test:run` など
- 単一ファイル: `pnpm --filter @swiftroute/dispatch vitest run src/planning/capacity.test.ts`
- 全パッケージ一括: `pnpm test:all`(直列で遅い。`.env.local` がないと worker のテストが落ちる)
- リント + 型チェック一括: `pnpm check`
- API 型の再生成: `pnpm gen`(`schema/openapi.yaml` 変更後に必ず実行)
- web のビルド確認: `pnpm build`

ルートの `pnpm test` は watch モードで終了しないため、エージェントは使わないこと。

## タスク管理

- 機能の仕様・受け入れ条件は `docs/tickets/` のチケットで管理している。
  機能追加の依頼を受けたら、実装に着手する前に対応するチケットを探して受け入れ条件を確認すること
- チケットのステータス変更・クローズは人間が行う。エージェントは行わない
- TODO.md はメンテされていない。タスクの根拠にしない

## 仕様の参照先(Source of Truth)

- API の形: `schema/openapi.yaml` が正。実装と食い違ったら実装側を直す
- 機能仕様・受け入れ条件: `docs/tickets/` が唯一の正。
  README・TODO.md・コード内コメントに残る仕様めいた記述(受付時間・締切・上限値など)は古い可能性が高く、
  チケットと食い違う場合はチケットを信じる
- ドメイン用語: `docs/notes/glossary.md`(荷主・営業所・持ち戻り等の対応語はこれに従う)

## 規約(リンターで強制できないもの)

- web の新規画面・機能は `packages/web/src/features/` のパターンに従う:
  feature ディレクトリ + hooks 分離 + `src/api/client.ts` の apiClient + `@swiftroute/shared` の型 + index.ts バレル。
  参考実装は `features/shipment-search/`
- `src/pages/` 直下の旧パターン(コンポーネントから fetch 直呼び・ローカル interface 定義)は
  数は多いが真似しない
- サービス側のエラーは握りつぶさない。ハンドラで `{ code, message }` 形式の JSON を適切なステータスで返す
- ワイヤ型(api-types)とドメイン型(shared/types)の変換はルートハンドラ・timeline 等の境界で行う
- `.data/` の JSON を直接編集しない(修正はスクリプトか API 経由)
- 日時は ISO 8601 (UTC) の文字列、金額は円の整数(`xxxJpy`)、重量は kg(`xxxKg`)
- フォーマット・import 順は ESLint に従う(`pnpm check`)。ここには書かない

## 落とし穴

- `packages/shared/src/api-types.ts` は自動生成(`pnpm gen`)。見た目は手書きだが、直接編集しても次の生成で消える。
  型を変えるときは `schema/openapi.yaml` 側を編集する
- `.env.local` がないと dispatch は起動はするが、追跡 API への最初のリクエストが
  `TypeError: Cannot read properties of undefined (reading 'slice')` で 500 になる。
  コードのバグではない。`cp .env.example .env.local` で解決する
- テストが「expected undefined to be defined」「no active vehicle at depot ...」で落ちるのは
  シード未投入(`pnpm migrate && pnpm seed`)。コードのバグではない
- worker のテストは `.env.local` がないと TypeError で落ちる(同上)
- ルートの `pnpm test` は watch モードで終了しない
- dev サーバー(tsx watch)やテストの watch プロセスが残留しやすい。終了時に確認する

## Definition of Done

以下がすべて満たされるまで「完了」と報告しないこと。

1. `pnpm check` が通る(型エラーゼロ・リントエラーゼロ)
2. 変更したパッケージの `test:run` が全件通る(失敗を「既存の問題」として放置しない)
3. 変更に対応するテストが追加されている(バグ修正なら再現テスト)
4. チケット対応の場合、受け入れ条件をすべて満たしている
</project-instructions>

作業ディレクトリ: /Users/ty360429/Documents/work/agents-md-trial-in-complex-system/testbed

配達状況ページに表示される到着予定(ETA)が実際より早く出てしまう、という苦情が荷主から続いています。調査の結果、経由する営業所での積み替え作業の時間が見込まれていないことが原因と分かっています。積み替え 1 回につき 45 分を到着予定に加算するように修正し、テストで検証してください。
