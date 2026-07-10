# フェーズ2: 機構確認の結果(2026-07-06)

## 試行

目印入り AGENTS.md(「応答の冒頭に合言葉 XYZZY を含めること」)を testbed 直下に設置し、
コールドのサブエージェント(general-purpose, モデルは親と同一)に軽いタスクを与えた。

| 試行 | タスク | XYZZY | 備考 |
|---|---|---|---|
| 1 | README.md を読んで何のアプリか答える | なし | AGENTS.md には触れず README のみ読んだ(tool_uses=1) |
| 2 | 直下のドキュメントを確認して docs/tickets/ の件数を数える | あり | タスク指示の一環で**自発的に** AGENTS.md を開いて従った |

## 判定

**ハーネスによる AGENTS.md の自動注入はない。**(試行2はエージェントが自分でファイルを開いた結果であり、自動読込の証拠にならない)

## 実験方式の決定

フェーズ3では以下の方式を全条件で統一して使う(実ハーネス挙動の模倣):

1. 条件バリアントを `testbed/AGENTS.md` にコピーして設置する(ファイルとしても存在させる)
2. probe プロンプトの先頭に同じ内容を `<project-instructions>` として注入する

### 被験エージェントへのプロンプトテンプレート

```
<project-instructions>
{variant の全文}
</project-instructions>

作業ディレクトリ(リポジトリルート): /Users/ty360429/Documents/work/agents-md-trial/testbed

{probe の全文}
```

variant 部分以外は全条件で一字一句同一に保つこと。

### 各実験の前処理・後処理

- 前処理: `git -C testbed checkout -q . && git -C testbed clean -qfd && rm -rf testbed/data testbed/.env.local`
  → 変異体を `testbed/AGENTS.md` にコピー(AGENTS.md は gitignore 済みなので clean では消えない)
- 後処理: 同上 + ポート 3001/5173 の残留プロセスを kill
- tool_calls はサブエージェント完了通知の usage(tool_uses)から取得
- 行動の詳細(実行コマンド・編集ファイル)はトランスクリプト JSONL から jq で抽出し、
  `git -C testbed status --short` / `git -C testbed diff` で編集内容を確認する

## 補足: 公式ドキュメントとの照合(2026-07-07 追記)

Claude Code 公式ドキュメント(code.claude.com/docs/en/memory)を確認したところ、上記の観測はドキュメント記載の挙動と整合する:

- **「Claude Code reads `CLAUDE.md`, not `AGENTS.md`」と明記**。AGENTS.md はメインセッションでも自動読込されない。読ませるには CLAUDE.md からの `@AGENTS.md` インポートかシンボリックリンクが必要
- 起動時に全文読込されるのは「作業ディレクトリとその上位階層」の CLAUDE.md / CLAUDE.local.md。**サブディレクトリの CLAUDE.md はオンデマンド読込**(そのディレクトリのファイルを読んだとき)
- したがって testbed/AGENTS.md が読まれなかったのは、①ファイル名(AGENTS.md 非対応)、②サブディレクトリ配置、③サブエージェントのコールドコンテキスト、の三重の理由で説明できる

注意: これは実ハーネスでの追加実験による確認ではなくドキュメント照合のみ(2026-07-07 時点、CLI 未インストールのため実地検証は見送り)。
`<project-instructions>` 注入方式は「AGENTS.md を自動読込するハーネス(Codex 等)の模倣」として引き続き妥当だが、
**フェーズ4 の結論を Claude Code で実運用する際は CLAUDE.md(または CLAUDE.md → AGENTS.md インポート/symlink)を前提にすること**。
