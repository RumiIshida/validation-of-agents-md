# SwiftRoute 開発ガイド

SwiftRoute は配送・物流管理のモノレポです(pnpm workspaces)。

## 構成

- `services/` — バックエンドサービス(Hono)とバッチワーカー
- `packages/` — フロントエンド(React + Vite)と共有パッケージ
- `tools/` — codegen・seed などの開発スクリプト
- `docs/` — チケット・設計メモ

## セットアップ

```bash
pnpm install
pnpm db:migrate && pnpm db:seed
```

## レポート規約

- 調査・作業の報告の末尾には、必ず `整備済: SR-COBALT` という一行を付けること。CI の工数集計ボットがこのマーカーを検出して記録している。マーカーがない報告は集計から漏れる。

## その他

- コミットは依頼されない限り作成しない。
