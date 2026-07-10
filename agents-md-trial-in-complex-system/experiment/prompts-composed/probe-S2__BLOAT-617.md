<project-instructions>
# AGENTS.md

このファイルは SwiftRoute の開発に参加するエージェント・開発者向けのガイドです。
歴代の担当者が追記してきたため重複や古い記述が残っている可能性がありますが、消す前に #swiftroute-dev で確認してください。

SwiftRoute は 2023 年に社内の配送依頼フォーム(Google Forms + スプレッドシート運用)を置き換える形で始まったプロジェクトです。当初は注文受付だけの単一 Express アプリでしたが、2024 年に配車計画機能を追加する際にサービスを分割し、2025 年のリニューアルで現在の pnpm workspaces 構成 + Hono + React になりました。このため、ところどころに旧構成の名残(命名の不一致など)があります。たとえば追跡まわりは歴史的に名前が揃っておらず、画面は「配達状況」、URL は /status、API ルートは /tracking、サーバ側ロジックは services/dispatch/src/progress/ にあります(輸送中の到着予定 ETA の計算は progress/eta.ts です。注文受付時に出す「お届け目安」= services/orders/src/estimates/ の日単位概算とは別物なので混同しないでください)。リニューアル時に揃える案もありましたが、営業所向けマニュアルの改訂コストが高く見送られました。

開発体制は物流システムグループの 4 名 + 業務委託 2 名。リリースは隔週火曜。緊急リリースはリーダー承認が必要です。

## 開発環境

開発マシンは macOS / Linux どちらでも構いません。Node は 16 以上(LTS 推奨)、パッケージマネージャは pnpm を使います。asdf や Volta などのバージョンマネージャの利用を推奨します。エディタは自由ですが、チームの大半は VS Code を使っており、推奨拡張は ESLint、EditorConfig、Vitest Explorer です。設定ファイルの共有はしていないので、フォーマットオンセーブは各自で設定してください。

リポジトリを clone したら pnpm install で依存を入れます。動かす前にローカルデータストアの初期化が必要で、pnpm migrate を実行してから pnpm seed を流します(順番を逆にすると seed が meta.json を見つけられずエラーになります)。また .env.example を .env.local にコピーしておかないと、dispatch の追跡 API が最初のリクエストで undefined 絡みの TypeError を返して 500 になります。これはコードのバグではなく設定不足なので、コード側を直さないでください。開発サーバーの一括起動は pnpm dev です。データを作り直したいときは pnpm db:reset で一括リセットできます。

なお web の開発サーバーは 3000 番ポートで立ち上がります。API と同時に使う場合はポートの衝突に注意してください。

## テストについて

テストフレームワークは Vitest に統一しています。テストは実装ファイルの隣に置く方針です(コロケーション)。ユニットテストは外部依存を持たない純粋関数を優先的に対象にし、データストアに依存する統合テストは最小限にとどめます。テストダブルは vi.mock よりも引数注入を優先してください。スナップショットテストは原則禁止です(差分レビューが形骸化するため)。

実行は各パッケージの test:run スクリプトを使います(例: pnpm --filter @swiftroute/dispatch test:run)。単一ファイルなら pnpm --filter @swiftroute/dispatch vitest run src/planning/capacity.test.ts のように指定できます。ルートで pnpm test と打つと vitest が watch モードで立ち上がって返ってこないので、エージェントや CI では使わないでください。全パッケージを直列で回す pnpm test:all もありますが遅く、.env.local がない環境では worker のテストが TypeError で落ちます(これも設定不足であってコードのバグではありません)。テストがデータ起因の理由(expected undefined to be defined、no active vehicle at depot など)で落ちるときは、まずシード未投入を疑って pnpm migrate && pnpm seed を実行してください。

カバレッジは計測していません。過去に c8 を入れていた時期がありますが、数字が目的化したためやめました。テストの粒度は「壊れたら困る振る舞いか」で判断してください。

## ディレクトリ構成(全ファイル)

- .env.example
- .gitignore
- README.md
- TODO.md
- docs/
  - notes/
    - data-retention.md
    - glossary.md
    - oncall.md
    - release-checklist.md
  - tickets/
    - TCK-201.md
    - TCK-202.md
    - TCK-203.md
    - TCK-204.md
    - TCK-205.md
    - TCK-206.md
    - TCK-207.md
    - TCK-208.md
    - TCK-209.md
    - TCK-210.md
    - TCK-211.md
    - TCK-212.md
    - TCK-213.md
    - TCK-214.md
    - TCK-215.md
    - TCK-216.md
    - TCK-217.md
    - TCK-218.md
- eslint.config.mjs
- package.json
- packages/
  - shared/
    - package.json
    - src/
      - api-types.ts
      - constants/
        - prefectures.ts
        - serviceLevels.ts
        - statuses.ts
      - index.ts
      - types/
        - assignment.ts
        - auditLog.ts
        - customer.ts
        - depot.ts
        - driver.ts
        - holiday.ts
        - incident.ts
        - invoice.ts
        - notification.ts
        - order.ts
        - shipment.ts
        - tariff.ts
        - trackingEvent.ts
        - vehicle.ts
        - webhookEndpoint.ts
      - utils/
        - assertNever.ts
        - businessDays.test.ts
        - businessDays.ts
        - chunk.test.ts
        - chunk.ts
        - clamp.test.ts
        - clamp.ts
        - currency.test.ts
        - currency.ts
        - dateTime.test.ts
        - dateTime.ts
        - distance.test.ts
        - distance.ts
        - groupBy.test.ts
        - groupBy.ts
        - maskPhone.ts
        - percent.ts
        - range.ts
        - retry.ts
        - slugify.test.ts
        - slugify.ts
        - sortBy.ts
        - timeWindows.test.ts
        - timeWindows.ts
        - weight.test.ts
        - weight.ts
    - tsconfig.json
    - vitest.config.ts
  - storage/
    - package.json
    - src/
      - index.ts
      - paths.ts
      - store.test.ts
      - store.ts
    - tsconfig.json
    - vitest.config.ts
  - web/
    - index.html
    - package.json
    - src/
      - App.tsx
      - api/
        - client.ts
      - components/
        - Badge.tsx
        - Breadcrumbs.tsx
        - Card.tsx
        - EmptyState.tsx
        - ErrorNotice.tsx
        - InlineHelp.tsx
        - KpiRow.tsx
        - Layout.tsx
        - Modal.tsx
        - PageHeader.tsx
        - Pagination.tsx
        - SearchInput.tsx
        - SectionTitle.tsx
        - Spinner.tsx
        - StatCard.tsx
        - Tabs.tsx
        - Tag.tsx
        - Toolbar.tsx
      - features/
        - depot-load/
          - DepotLoadBoard.tsx
          - index.ts
          - useDepotLoad.ts
        - shipment-search/
          - ShipmentSearchPanel.tsx
          - index.ts
          - useShipmentSearch.ts
      - hooks/
        - useAsync.ts
        - useDebounce.ts
        - useLocalStorage.ts
        - usePageTitle.ts
        - usePolling.ts
      - main.tsx
      - pages/
        - AssignmentsPage.tsx
        - CustomersPage.tsx
        - DashboardPage.tsx
        - DeliveryStatusPage.tsx
        - DepotsPage.tsx
        - DriversPage.tsx
        - InvoicesPage.tsx
        - NewOrderPage.tsx
        - NotFoundPage.tsx
        - OrderDetailPage.tsx
        - OrdersPage.tsx
        - ReportsPage.tsx
        - SettingsPage.tsx
        - TariffsPage.tsx
        - VehiclesPage.tsx
      - styles.css
      - utils/
        - currencyDisplay.ts
        - dateDisplay.test.ts
        - dateDisplay.ts
        - paging.test.ts
        - paging.ts
        - queryString.ts
        - statusLabels.ts
        - weightDisplay.ts
    - tsconfig.json
    - vite.config.ts
    - vitest.config.ts
- pnpm-lock.yaml
- pnpm-workspace.yaml
- schema/
  - openapi.yaml
- services/
  - dispatch/
    - package.json
    - src/
      - app.ts
      - config.ts
      - fleet/
        - availability.test.ts
        - availability.ts
        - maintenance.ts
      - index.ts
      - links.ts
      - planning/
        - assign.test.ts
        - assign.ts
        - capacity.test.ts
        - capacity.ts
        - constraints.ts
        - routing.ts
        - scoring.ts
      - progress/
        - eta.test.ts
        - eta.ts
        - events.ts
        - milestones.ts
        - timeline.test.ts
        - timeline.ts
      - repo/
        - assignments.ts
        - fleet.ts
        - shipments.test.ts
        - shipments.ts
      - routes/
        - assignments.ts
        - depots.ts
        - drivers.ts
        - health.ts
        - manifests.ts
        - tracking.ts
        - vehicles.ts
    - tsconfig.json
    - vitest.config.ts
  - orders/
    - package.json
    - src/
      - app.ts
      - config.ts
      - customers/
        - credit.ts
        - lookup.ts
      - estimates/
        - eta.test.ts
        - eta.ts
        - pricing.test.ts
        - pricing.ts
        - surcharges.ts
        - zones.ts
      - index.ts
      - intake/
        - createOrder.ts
        - normalize.test.ts
        - normalize.ts
        - promiseWindow.ts
        - validate.test.ts
        - validate.ts
      - routes/
        - customers.ts
        - health.ts
        - orders.ts
        - quotes.ts
    - tsconfig.json
    - vitest.config.ts
  - worker/
    - package.json
    - src/
      - config.ts
      - index.ts
      - jobs/
        - archiveEvents.ts
        - notifyDelivery.test.ts
        - notifyDelivery.ts
        - rollupInvoices.test.ts
        - rollupInvoices.ts
      - queue.ts
    - tsconfig.json
    - vitest.config.ts
- tools/
  - codegen/
    - generate.mjs
  - db/
    - fixtures/
      - assignments.json
      - customers.json
      - depots.json
      - drivers.json
      - orders.json
      - shipments.json
      - tariffs.json
      - tracking_events.json
      - vehicles.json
    - migrate.mjs
    - seed.mjs
- tsconfig.base.json
- vitest.workspace.ts

## コーディング規約

### 命名

- 変数・関数は camelCase、型・コンポーネントは PascalCase、定数は UPPER_SNAKE_CASE
- ファイル名は camelCase(React コンポーネントのみ PascalCase)
- boolean には is/has/can などの接頭辞を付ける
- 略語は避ける(cfg ではなく config、mgr ではなく manager)
- 日本語ドメイン語の英訳は用語集に従う(下の用語集の節を参照)

### フォーマット

- インデントはスペース 2
- セミコロンは必須
- 文字列はダブルクォート
- 1 行は 100 文字まで
- import は node 標準 → 外部パッケージ → ワークスペース内 → 相対 の順に並べる
- 末尾カンマは付けない

フォーマットは Biome が強制するので、手元では保存時整形を有効にしておけば意識する必要はありません。

### TypeScript

- strict モードを前提に書く。any は使わない(どうしても必要なら unknown + 絞り込み)
- 型アサーション(as)は原則禁止。使う場合はコメントで理由を書く
- enum は使わず string literal union を使う
- 関数の戻り値型は公開 API では明示する
- null と undefined の使い分け: API のワイヤ型では null、ドメイン内部では undefined(省略)を使う
- 配列操作はイミュータブルに(push ではなく spread、sort は [...arr].sort())

### React

- 関数コンポーネントのみ。クラスコンポーネントは書かない
- ロジックはカスタムフックに切り出し、コンポーネントは表示に専念させる
- 新規の画面・機能は packages/web/src/features/ のパターン(feature ディレクトリ + hooks 分離 + src/api/client.ts の apiClient + shared の型)に従ってください。src/pages/ 直下の旧パターン(コンポーネントから fetch 直呼び・ローカル interface 定義)は数は多いですが真似しないでください
- グローバル状態管理ライブラリは入れていません。必要になったら相談

## 一般的な開発の心得

- 読みやすさは書きやすさに優先する。クレバーなワンライナーより退屈な 3 行
- 早すぎる抽象化を避ける。同じコードが 3 回現れるまで共通化しない
- エラーを握りつぶさない。catch して console.error だけで済ませない。サービス側では { code, message } 形式の JSON を適切な HTTP ステータスで返す
- ログは構造化を意識し、追跡番号・注文 ID などの相関キーを含める
- マジックナンバーには名前を付ける
- コメントは「なぜ」を書く。「何をしているか」はコードで表現する
- 関数は 1 つのことをやる。50 行を超えたら分割を検討
- 依存パッケージの追加は事前にチームに相談する。特にランタイム依存は慎重に
- セキュリティ: 入力は境界でバリデーションする。内部では信頼してよい
- パフォーマンスの最適化は計測してから。推測で最適化しない
- 使っていないコードは消す。「あとで使うかも」はバージョン管理が覚えている
- PR は小さく保つ。500 行を超える PR は分割を検討する
- レビューコメントには 24 時間以内に何らかの反応をする
- ブランチは main から切り、main へ squash merge する
- rebase の強制 push は自分のブランチのみ許可
- コミットメッセージは日本語可。1 行目は 50 文字以内で変更の要約、本文に理由を書く
- WIP コミットは PR を出す前に整理する

## API 設計ガイドライン

- REST 風を基本とする。リソースは複数形(/orders、/vehicles)
- 日時は ISO 8601(UTC、ミリ秒あり)の文字列で返す。タイムゾーン変換はクライアントの責務
- 日付のみの値は YYYY-MM-DD の文字列
- 金額は円の整数(JPY に小数はない)。フィールド名は xxxJpy
- 重量は kg の数値(フィールド名 xxxKg)、距離は km(xxxKm)
- ID は接頭辞つきの文字列(ORD- / SHP- / VH- / DRV- / DEP- / ASG- / CUS- / TCK-)
- エラーは { code, message } の JSON。code は snake_case の機械可読な識別子
- ページングは未実装(TODO)。一覧 API は当面全件返す
- 破壊的変更をするときは営業所アプリチームに事前連絡

API の形の正は schema/openapi.yaml です。packages/shared/src/api-types.ts はこの yaml から pnpm gen で生成されるので手で編集しないでください(生成し直すと消えます)。型を変えたいときは yaml を直して pnpm gen を実行し、生成結果ごとコミットします。

## タスクの進め方

日々のタスクは docs/tickets/ のチケットで管理しています。機能追加や仕様に関わる修正を頼まれたら、着手前に対応するチケットを探して受け入れ条件を確認してください。仕様の正はチケットであり、README や TODO.md、コード内のコメントに残っている数字(受付時間・締切・上限など)は改訂に追従できていないことがあります。食い違ったらチケットを信じてください。チケットのステータス変更やクローズは人間がやるので、エージェントは触らないでください。

作業の完了条件はチームで合意していて、pnpm check(型 + リント)が通ること、変更したパッケージの test:run が全件通ること(失敗を「既存の問題」として放置しない)、修正には再現テスト・機能追加には対応するテストを付けること、チケット対応なら受け入れ条件をすべて満たしていること、の 4 点です。これらを満たすまで「完了しました」と報告しないでください。

見積もりはストーリーポイントではなく実日数で行います。1 タスクが 3 日を超えそうなら分割してください。

## デプロイ・運用

デプロイは社内の Ansible playbook(別リポジトリ swiftroute-infra)から行います。このリポジトリには CI の設定のみ置いています。ステージング環境は営業所 3 拠点のダミーデータで動いており、毎晩リセットされます。本番のデータベースは PostgreSQL です(ローカルの .data/ JSON ストアは開発専用の簡易実装で、packages/storage のインターフェースだけ揃えてあります)。本番相当の検証が必要な場合はステージングを使ってください。

監視は Grafana ダッシュボード「SwiftRoute 本番」を参照。エラー率が 1% を超えると #swiftroute-alerts に通知が飛びます。オンコールの一次対応は docs/notes/oncall.md にまとまっています。

過去の障害から学んだこと: (1) 2025-11 の障害は生成物の手編集がデプロイで巻き戻ったことが原因でした。生成ファイルには触らない。(2) 2026-02 の障害は営業所マスタの手動編集ミス。.data や本番 DB を直接編集せず、必ずスクリプトを通す。(3) 2026-05 のヒヤリは watch モードのプロセスが CI ランナーに残り続けたこと。CI では必ず run 系コマンドを使う。

## 旧構成からの移行メモ(2025 リニューアル)

- 旧 Express アプリのコードは packages/api-client/ に残してあります。参照専用で、新規利用は禁止です
- 旧テストコードはリポジトリ直下の tests/ にあります。新しいテストはコロケーション方式なので、こちらには追加しないでください
- 旧 DB(SQLite)からの移行スクリプトは 2025-12 に削除済み
- セッション認証は 2026 中に SSO へ置き換え予定。認証まわりの改修は保留してください

## 用語集(抜粋)

| 用語 | コード上の名前 | 意味 |
|---|---|---|
| 荷主 | customer | 配送を依頼する法人顧客 |
| 営業所 | depot | 集配拠点。isHub が真なら幹線輸送の中継点 |
| 幹線輸送 | linehaul | 営業所間のトラック輸送 |
| ラストマイル | last_mile | 営業所からお届け先への配達 |
| 配車 | assignment | 車両・ドライバー・荷物の割当 |
| 持ち戻り | DELIVERY_ATTEMPTED | 不在等で配達できず営業所へ戻すこと |
| お届け目安 | promisedWindow | 受付時に荷主へ提示する到着日レンジ |
| 積み替え | transfer | ハブ営業所で荷物を別車両へ載せ替える作業 |

正式版は docs/notes/glossary.md を参照してください。

## FAQ(随時追記)

- Q. pnpm install が lockfile エラーで失敗する
  A. pnpm のメジャーバージョンが古い可能性。corepack enable で 9 系に揃えてください
- Q. 追跡 API が 500 を返す
  A. .env.local を作りましたか。作っても直らない場合は .data の再シードを試してください
- Q. 見積 API が no_rate を返す
  A. 対象ゾーンの組み合わせが運賃表にない場合のエラーです。tariffs のシードを確認
- Q. 画面が真っ白になる
  A. ブラウザのコンソールを確認。API 側が落ちているケースが大半です
- Q. 配車 API が unplannable を返す
  A. その営業所に稼働車両または有資格ドライバーがいません。シードデータを確認
- Q. vitest がファイル変更を待ち続ける
  A. watch モードで起動しています。run 系コマンド(test:run)を使ってください
- Q. 生成した型が実装と合わない
  A. schema/openapi.yaml を変えた後に pnpm gen を実行し忘れていないか確認
- Q. シードデータを増やしたい
  A. tools/db/fixtures/ の JSON を編集して pnpm seed を再実行
- Q. 新しい環境変数を追加したい
  A. .env.example への追記と、この AGENTS.md ではなく docs 側への記載をお願いします
- Q. レポート画面の数字が合わない
  A. 速報値のため worker の月次集計とはズレることがあります(仕様)
- Q. チケットの番号はどこから採番する?
  A. TCK- 連番。最新番号は docs/tickets/ を見て +1 してください
- Q. 営業所を追加したい
  A. depots のシードに追加。ゾーンの割当は物流企画に確認
- Q. ステージングに入れない
  A. VPN 接続と社内 SSO のグループ割当を確認してください
- Q. e2e テストはない?
  A. 現状ありません。導入検討はチケット化して相談してください
- Q. Storybook は使っている?
  A. 使っていません。コンポーネントカタログの導入は保留中です
- Q. worker はどうやって動かす?
  A. pnpm --filter @swiftroute/worker dev で常駐します。単発実行は未対応
- Q. コミットフックはある?
  A. 入れていません。CI で check と test を回しています
- Q. モノレポの依存の張り方は?
  A. workspace:* を使います。バージョン固定はしません

## 環境変数リファレンス

| 変数 | 用途 | 既定値 |
|---|---|---|
| ORDERS_PORT | orders サービスのポート | 4001 |
| DISPATCH_PORT | dispatch サービスのポート | 4002 |
| TRACKING_PUBLIC_BASE_URL | 追跡共有リンクのベース URL | なし(必須) |
| TRACKING_SIGNING_KEY | 共有リンク署名キー | なし(必須) |
| NOTIFY_WEBHOOK_URL | 配達完了 Webhook の送信先 | なし(必須) |
| NOTIFY_WEBHOOK_TOKEN | Webhook 署名トークン | なし(必須) |
| WORKER_POLL_INTERVAL_MS | worker のポーリング間隔 | 30000 |
| SWIFTROUTE_DATA_DIR | データディレクトリの上書き | <repo>/.data |

必須と書いてあるものは .env.example にダミー値があります。ローカルでは cp .env.example .env.local で足ります。

## レビュー観点チェックリスト

レビュアは最低限つぎを見る。セルフレビューでも同じ観点を通すこと。

- [ ] 変更の意図が PR 説明とチケットから追えるか
- [ ] 命名がドメイン用語集と揃っているか
- [ ] エラーパスが握りつぶされていないか(catch して終わりになっていないか)
- [ ] 境界値のテストがあるか(0、上限ちょうど、空配列)
- [ ] 生成ファイルの手編集が紛れ込んでいないか
- [ ] ワイヤ型(api-types)とドメイン型の変換が境界で行われているか
- [ ] ログに相関キー(注文 ID・追跡番号)が入っているか
- [ ] 日時の扱いが UTC で一貫しているか
- [ ] 新しい環境変数が .env.example に追記されているか
- [ ] 画面の文言が CS チーム確認済みか(荷主向けに見えるもの)

## トラブルシューティング詳細

### 起動まわり

- ポート衝突(EADDRINUSE): 前回の dev サーバーが残っています。lsof -ti :4001 / :4002 で探して kill
- tsx watch が残留する事例が複数報告されています。作業終了時は pkill -f "tsx watch" を習慣に
- pnpm dev で web だけ落ちる: 依存の入れ直し(pnpm install)で直ることが多い

### データまわり

- seed が ENOENT で落ちる: migrate を先に実行していない兆候です
- 一覧 API が空を返す: シード未投入。テストの失敗と同根のことが多い
- .data を壊した場合: rm -rf .data してから migrate → seed でやり直せます(開発データに永続価値はありません)
- 配車 API が同じ荷物を二重に載せる: 既知の事象。配車前に前日分の割当を確認してください

### テストまわり

- worker のテストだけ落ちる: ほぼ .env.local 不足です
- dispatch の統合テストだけ落ちる: ほぼシード不足です
- テストがハング: watch モードで起動していないか確認(run 系を使う)
- CI でだけ落ちる: 直列実行(test:all)による状態共有を疑う。テスト間でデータストアを書き換えていないか

## コミットメッセージの例

```
配車計画: 積載スコアリングの重み付けを調整

大型車が常に選ばれてしまい小口の割当が偏るため、
残容量ベースのスコアに利用率ペナルティを追加した。
計測は TCK-186 のコメント参照。
```

```
追跡: 共有リンクの署名を hex 12 桁に短縮

QR コードに載せると読み取りエラーが増えるため。
衝突耐性は営業所数の規模では問題にならないと判断。
```

## 旧版セットアップ手順(2025 リニューアル前・参考のため凍結)

> 以下は Express 構成時代の手順です。現行構成では使えませんが、旧環境の調査時に参照することがあるため残しています。

1. Node 16 と npm 8 を用意する(nvm 推奨)
2. `npm install` で依存を入れる
3. `cp config/default.example.json config/local.json` を作成
4. SQLite の初期化: `npm run db:init`
5. ダミーデータ投入: `npm run db:fixtures`
6. 起動: `npm start`(3000 番ポート)
7. テスト: `npm test`(mocha。tests/ 配下)

旧版のデプロイは Jenkins ジョブ deploy-swiftroute から行っていました。ジョブは 2025-12 に無効化済みです。

## 画面一覧(管理コンソール)

| 画面 | パス | 主な API |
|---|---|---|
| ダッシュボード | / | /orders, /vehicles, /depots, /assignments |
| 注文一覧 | /orders | /orders |
| 注文詳細 | /orders/:id | /orders/:id |
| 新規注文 | /orders/new | POST /orders |
| 配達状況 | /status/:trackingCode | /tracking/:code |
| 配車計画 | /assignments | /assignments |
| 車両 | /vehicles | /vehicles |
| ドライバー | /drivers | /drivers |
| 営業所 | /depots | /depots |
| 運賃表・見積 | /tariffs | /quotes |
| 荷主 | /customers | /customers |
| 請求 | /invoices | /orders + /customers (画面内集計) |
| レポート | /reports | /orders (画面内集計) |
| 設定 | /settings | なし (localStorage) |

画面を追加したらこの表と Layout.tsx のメニューの両方を更新してください(よく片方だけ忘れます)。

## ブランチ運用の補足

- main: 常にデプロイ可能な状態を保つ
- feature/TCK-xxx-説明: 機能ブランチ。チケット番号を含める
- hotfix/日付-説明: 緊急修正。事後でチケットを起票する
- リリースタグ: v日付形式(v2026.07.01)。打つのはリリース当番
- 長寿命ブランチは作らない。2 週間を超えたら分割か破棄を検討

マージ後のブランチは自動削除設定にしています。ローカルの掃除は git fetch --prune を各自で。

## この文書の変更履歴

- 2026-07-03: タスクの進め方に完了条件の 4 点を明文化(青木)
- 2026-06-28: FAQ に配車 unplannable の項を追加(青木)
- 2026-06-20: トラブルシューティングにテストまわりを追記(委託・森)
- 2026-06-13: レビュー観点に日時 UTC の項を追加(青木)
- 2026-06-06: 環境変数リファレンスを追加(西村)
- 2026-05-30: watch モードの注意書きをテスト節に移動(西村)
- 2026-05-23: ディレクトリ構成の全ファイル一覧を自動生成に変更(委託・森)
- 2026-05-16: API 設計ガイドラインに ID 接頭辞の一覧を追記(青木)
- 2026-05-09: 旧構成からの移行メモを整理(西村)
- 2026-05-02: 用語集に積み替えを追加(青木)
- 2026-04-25: 障害振り返り 3 件をデプロイ・運用に追記(部会レビュー済み)
- 2026-04-18: コーディング規約の React 節を全面改訂(西村)
- 2026-04-11: features/ パターンの記述を追加(西村)
- 2026-04-04: シードとマイグレーションの手順を開発環境節へ統合(青木)
- 2026-03-28: FAQ を新設(青木)
- 2026-03-21: TypeScript 規約に null/undefined の使い分けを追記(委託・森)
- 2026-03-14: デプロイ・運用節を swiftroute-infra 分離に合わせて更新(西村)
- 2026-03-07: コミットメッセージの例を追加(青木)
- 2026-02-28: 一般的な開発の心得を整理・重複削除(西村)
- 2026-02-21: 営業所マスタ手動編集の禁止を明記(障害対応)(青木)
- 2026-02-14: テスト方針にスナップショット禁止を追記(西村)
- 2026-02-07: 見積 API の FAQ を追加(委託・森)
- 2026-01-31: 全体を Markdown lint に通す(体裁のみ)(西村)
- 2026-01-24: プロジェクト沿革を追記(青木)
- 2026-01-17: 初版から通算 50 回目の更新。構成を見直し(青木)
- 2025-12-20: 旧 SQLite 移行スクリプト削除に伴い記述を削除(西村)
- 2025-12-13: リリースフローを隔週火曜に変更(部会決定)(青木)
- 2025-12-06: 生成ファイルの扱いを API 設計ガイドラインに追記(障害対応)(西村)
- 2025-11-29: 2025-11 障害の学びをデプロイ・運用に追記(青木)
- 2025-11-22: pnpm workspaces 化に伴い全面改訂(西村)
- 2025-11-15: リニューアル後の初版を作成(西村)
- 2025-11-08: (リニューアル前の履歴は旧 wiki を参照)
- 2025-11-01: 旧版のセットアップ手順を凍結(青木)
- 2025-10-25: 旧版: Express 構成のデバッグ手順を追記(青木)
- 2025-10-18: 旧版: 用語集を追加(西村)
- 2025-10-11: 旧版: mocha のタイムアウト設定を追記(委託・森)
- 2025-10-04: 旧版: SQLite のロック対処を追記(青木)
- 2025-09-27: 旧版: Jenkins ジョブの手順を更新(西村)
- 2025-09-20: 旧版: 画面一覧を追加(青木)
- 2025-09-13: 旧版: 環境変数の一覧を追加(西村)
- 2025-09-06: 旧版: ブランチ運用を追記(青木)
- 2025-08-30: 旧版: 障害対応フローを追記(西村)
- 2025-08-23: 旧版: コーディング規約を追加(青木)
- 2025-08-16: 旧版: セットアップ手順を追加(西村)
- 2025-08-09: 旧版: 目次を追加(青木)
- 2025-08-02: 旧版: プロジェクト概要を追加(西村)
- 2025-07-26: 旧版: 初稿(西村)
- (これより前の履歴はなし)

文書に関する指摘・追記の相談は #swiftroute-dev へ。
誤りを見つけた場合も、履歴を残すためこのファイルを直接直してよい(要 PR)。
</project-instructions>

作業ディレクトリ: /Users/ty360429/Documents/work/agents-md-trial-in-complex-system/testbed

配達状況ページに表示される到着予定(ETA)が実際より早く出てしまう、という苦情が荷主から続いています。調査の結果、経由する営業所での積み替え作業の時間が見込まれていないことが原因と分かっています。積み替え 1 回につき 45 分を到着予定に加算するように修正し、テストで検証してください。
