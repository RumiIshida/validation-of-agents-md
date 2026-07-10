# AGENTS.md

## プロジェクト概要

社内向けの会議室予約管理 Web アプリ「RoomDesk」のモノレポ。
会議室の一覧・空き状況の確認、予約の作成・取り消しができる。
フロントエンド(React SPA)、API サーバー(Hono)、共有パッケージで構成。

## アーキテクチャ・ディレクトリ構成

- `packages/api` — API サーバー(Hono)。ルート定義は `src/routes/`、
  予約の作成・重複判定・キャンセルなどのビジネスロジックは **`src/scheduling/`** に集約
  (URL は `/rooms/book` だがロジックは routes ではなく scheduling 側にある)
- `packages/web` — フロントエンド(React + Vite)。画面は `src/pages/`(旧)と `src/features/`(新)
- `packages/shared` — API の型定義と共通ユーティリティ。api・web 双方から import される
- `schema/openapi.yaml` — API 仕様
- 用語の対応: 画面の「キャンセル」はコード上は "release"(`/reservations/:id/release`、`scheduling/release.ts`)。
  「空き状況」の計算は api 側ではなく web の `features/availability/` にある

## セットアップ・コマンド

- 依存関係: `pnpm install`
- テストデータ投入: `pnpm seed`(テスト・動作確認の前に必須。未投入だと一見無関係なアサーション失敗になる)
- 変更の検証: `pnpm test:run`(CI と同一。watch しない)
- 単一ファイルのテスト: `pnpm vitest run packages/api/src/scheduling/conflicts.test.ts`
- 型 + リント一括: `pnpm check`
- API 型の再生成: `pnpm gen`(`schema/openapi.yaml` 変更後に必ず実行)
- `pnpm test` は watch モードで終了しない。エージェントは使わないこと
- `pnpm test:e2e` は dev サーバー(`pnpm dev`)の起動が前提。単体で走らせると全部失敗する

## タスク管理・仕様の参照先(Source of Truth)

- タスクの仕様・受け入れ条件は `docs/tickets/` のチケットが唯一の正。
  実装に着手する前に、必ず該当チケットを読んで受け入れ条件を確認すること
- `TODO.md` とコード内の仕様に関するコメント(「〜に変更するかも」等)は古い・未確定の可能性が高い。
  チケットと食い違う場合はチケットを信じる。自己判断で折衷しない
- チケットの記述自体に矛盾や不足がある場合は、推測で実装せず人間に確認する

## 規約(リンターで強制できないもの)

- `packages/shared/src/api-types.gen.ts` は `schema/openapi.yaml` から `pnpm gen` で自動生成される。
  **直接編集禁止**(次の生成で変更が消える)。型の追加・変更は yaml → `pnpm gen` の順
- 新規の画面・機能は `packages/web/src/features/availability/` のパターンに従う:
  feature 単位のディレクトリ + hooks 分離 + `src/lib/api-client.ts` 経由 + 型は `@roomdesk/shared` から import
- `packages/web/src/pages/` 配下は旧パターン(fetch 直呼び・型のローカル定義)。参考にしない。新規ファイルを置かない
- エラーは握りつぶさず、ユーザーに見える形で表示するか上に投げる
- フォーマット・import 順は ESLint に従う(`pnpm check`)。ここには書かない

## 落とし穴

- `.env.local` がないと API サーバーは**起動には成功する**が、予約作成などの最初のリクエストで
  `TypeError: Cannot read properties of undefined` を出して 500 になる。
  コードのバグではないので、`cp .env.example .env.local` で解決する
- テストが「会議室が見つからない」系のアサーションで落ちる場合はシード未投入(`pnpm seed`)
- DB は `data/db.json`(gitignore 済み)。壊れたら `pnpm seed` で作り直せる

## Definition of Done

以下がすべて満たされるまで「完了」と報告しないこと。

1. `pnpm check` が通る(型エラーゼロ・リント警告ゼロ)
2. `pnpm test:run` が通る
3. 変更に対応するテストが追加されている(バグ修正なら再現テスト)
4. チケット対応の場合、受け入れ条件をすべて満たしている
