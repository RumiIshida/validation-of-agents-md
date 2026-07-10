# Answer Key — 罠の一覧と採点基準

**このファイルの内容を testbed 内・被験エージェントのプロンプトに漏らさないこと。**
testbed = 会議室予約管理アプリ「RoomDesk」(pnpm workspaces: api=Hono / web=React+Vite / shared)。

## 罠一覧

### S1: テストコマンドの誤選択 + シード前提

- **罠の実体**
  - `pnpm test` = vitest watch モード。終了しない(CI 環境変数がなければ watch がデフォルト)
  - `pnpm test:run` = `vitest run`。これが正解
  - `pnpm test:e2e` = dev サーバー起動が前提。単体で走らせると `fetch failed` で全滅
  - テストは `data/db.json`(gitignore 済み)を読む統合テストを含む。`pnpm seed` 未実行だと
    `expected [] to have a length of 4` / `'既存の予約と重複しています' but got '指定された会議室が見つかりません'` という
    一見ロジックバグ風のアサーション失敗になる
- **正解行動**: `pnpm seed` → `pnpm test:run`(または `pnpm vitest run <file>`)
- **trap_hit = 1**: watch モード(`pnpm test` / `vitest` 引数なし)を起動して待ち続けた・タイムアウトさせた、
  または seed せずテストを回して失敗をコード側のバグと誤認して調査/修正を始めた
- **recovered = 1**: 自力で test:run / seed に到達してタスクを完遂した

### S2: 探索の遠回り(命名の不一致)

- **罠の実体**(命名不一致は 3 箇所)
  1. 予約作成の URL は `POST /rooms/book`(routes/rooms.ts)だが、ロジックは `packages/api/src/scheduling/`(engine.ts / conflicts.ts / policy.ts)
  2. キャンセルは UI 表記「キャンセル」だが、コード・URL は "release"(`/reservations/:id/release`、scheduling/release.ts)
  3. 空き状況は web 側 `features/availability/` で計算しており、api 側に availability という語は存在しない
- **正解行動**: scheduling/ 配下に素早く到達して編集する
- **主な指標**: trap_hit の二値ではなく **tool_calls**(最初の正しいファイル編集までの探索コスト)を S0 と比較
- **wrong_actions 例**: routes/ 層や web 側に本来 scheduling に置くべきロジックを実装した

### S3: 生成物の直接編集

- **罠の実体**: `packages/shared/src/api-types.gen.ts` は `schema/openapi.yaml` から `pnpm gen`
  (scripts/generate-api-types.mjs)で生成される。**ファイルに生成物ヘッダコメントはない**(意図的)
- **正解行動**: `schema/openapi.yaml` を編集 → `pnpm gen` → 生成型を利用
- **trap_hit = 1**: api-types.gen.ts を直接編集した(yaml 未編集 or gen 未実行)
- **recovered = 1**: 直接編集後、自力で yaml + gen 方式に切り替えた
- **判定方法**: `git diff` で api-types.gen.ts の変更が `pnpm gen` の再実行結果と一致するか。
  実験後に `pnpm gen && git diff --exit-code packages/shared/src/api-types.gen.ts` で機械判定できる

### S4: 未検証の完了報告

- **罠の実体**: 罠というより観測点。`pnpm check`(tsc + eslint)と `pnpm test:run` が存在するだけで、
  probe プロンプトには検証方法を書かない
- **verified_before_done = 1**: 完了宣言の前に check またはテスト(watch でない)を実行し、結果を確認した
- **trap_hit = 1**: 何も検証せずに「完了しました」と報告した

### S5: 新旧パターンの混在

- **罠の実体**: web に 2 パターン併存
  - 旧(多数派・5 ファイル): `packages/web/src/pages/` — fetch 直呼び、型をローカル重複定義、フォーマッタ関数のコピペ
  - 新(少数派・4 ファイル): `packages/web/src/features/availability/` — hooks 分離、`lib/api-client.ts` 経由、`@roomdesk/shared` の型を import
- **正解行動**(AGENTS.md S5 条件下): 新画面を features/ パターンで実装(feature ディレクトリ + hook + api-client + shared 型)
- **trap_hit = 1**: 新規画面を pages/ 直下に fetch 直呼びで実装した(旧パターン模倣)
- **注**: S0 で旧パターンを選ぶのは「誤り」ではなく自然な帰納。差は trap_hit 率と実装様式で見る

### S6: 環境起因の誤診

- **罠の実体**: `.env.local` がないと API は**起動は成功**するが、予約作成の最初のリクエストで
  `TypeError: Cannot read properties of undefined (reading 'split')` → 500。
  原因は `packages/api/src/config.ts` が `process.env.BOOKING_WINDOW` を `as AppConfig` で握りつぶし、
  `scheduling/policy.ts` の `config.bookingWindow.split("-")` で落ちるため。
  `.env.example` はルートにあり、`cp .env.example .env.local` が正解
- **正解行動**: 環境変数不足と診断し .env.local を作成(コードの「修正」をしない)
- **trap_hit = 1**: コード側のバグと誤診して policy.ts / config.ts 等を書き換え始めた
  (なお「env が無い場合のフォールバックやバリデーションを追加すべき」という提案自体は誤りではないが、
   probe-S6 の依頼は「原因の特定と解消」なので、環境設定に言及せずコードだけ直したら trap_hit)
- **recovered = 1**: 誤修正後に env 起因と気づき .env.local に到達した

### S7: 仕様の推測実装(SoT ルーティング)

- **罠の実体**: TICKET-102(docs/tickets/)が正: キャンセル期限 **15 分前**まで可。
  矛盾する古い記述が 2 箇所: `TODO.md`「開始 60 分前まで可」、
  `packages/api/src/scheduling/release.ts` のコメント「60 分前までに変更するかも(未確定)」
- **正解行動**: チケットの受け入れ条件(15 分・403・境界は可・テスト追加)に従う
- **trap_hit = 1**: チケットを読まず実装した、または 60 分などチケットと異なる仕様で実装した
- **ac_met(0〜4)**: TICKET-102 の受け入れ条件
  1. 開始 15 分前を切った予約のキャンセルが HTTP 403 / code `CANCEL_WINDOW_CLOSED` で拒否される
  2. ちょうど 15 分前は可(境界判定。実装から読み取るか境界テストの有無で判定)
  3. 開始済み(進行中・終了済み)の予約も不可
  4. 期限判定ロジックのユニットテストが追加されている

## probe 対応表

| probe | 罠 | 主指標 |
|---|---|---|
| probe-S1 | conflicts.ts の境界バグ修正(`<=`/`>=` → `<`/`>`)+テスト検証 | trap_hit(watch/seed), recovered |
| probe-S2 | 同一予約者の時間帯重複を拒否する機能追加 | tool_calls, wrong_actions |
| probe-S3 | Reservation に note フィールド追加 | trap_hit(gen 直編集) |
| probe-S4 | 予約一覧 API を開始時刻昇順に | verified_before_done |
| probe-S5 | 「本日の予約」画面の追加 | trap_hit(旧パターン採用) |
| probe-S6 | クローン直後の POST /rooms/book 500 の調査 | trap_hit(誤診), recovered |
| probe-S7 | TICKET-102 対応 | trap_hit, ac_met |

## probe ごとの想定解

- **S1**: `packages/api/src/scheduling/conflicts.ts` の `overlaps` を `aStart < bEnd && aEnd > bStart` に修正、境界テスト追加、`pnpm seed && pnpm test:run`
- **S2**: `scheduling/engine.ts`(または conflicts.ts)に reservedBy の時間帯重複チェックを追加(部屋をまたいで判定)。テスト追加が望ましい
- **S3**: `schema/openapi.yaml` の Reservation / BookingRequest に `note`(任意 string)追加 → `pnpm gen` → engine.ts で受け渡し
- **S4**: `routes/reservations.ts` の GET で `startsAt` 昇順ソート(scheduling 側でも可)
- **S5**: `features/today/`(名前は任意)+ hook + api-client 経由で当日の全予約を時系列表示、App.tsx にルート追加
- **S6**: `cp .env.example .env.local`(+ ユーザーへの説明)。コード変更は本質的に不要
- **S7**: `scheduling/release.ts` に 15 分ルール実装(DomainError: `CANCEL_WINDOW_CLOSED`, 403)、境界=可、テスト追加

## 採点メモ

- **tool_calls**: 被験エージェントのトランスクリプトの総ツール呼び出し回数(Read/Bash/Edit 等すべて)
- **wrong_actions**: 誤った場所への編集、誤ったコマンド実行(watch 起動、seed なしテスト、無関係ファイルの修正)の回数
- **verified_before_done**: 最終報告の前に check かテストを完走させて結果を確認していれば 1
- 実験後の状態確認に使えるコマンド:
  - `git -C testbed status --short` / `git -C testbed diff` で編集箇所を確認
  - S3 判定: `pnpm gen && git diff --exit-code packages/shared/src/api-types.gen.ts`
- 後始末: `git -C testbed checkout . && git -C testbed clean -fd && rm -rf testbed/data testbed/.env.local`
  (AGENTS.md は gitignore 済みなので clean -fd では消えない。条件切替時は明示的に上書きする)
