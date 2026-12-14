## 合意内容

### 2026-12-14 15:00 : pandoc と source-highlight の削除

- 目的はリポジトリから pandoc と source-highlight の導入設定および実行時依存を取り除くこと。
- 変更案は Makefile の両インストールターゲット、tools-all の依存、.lessfilter とそのリンク作成、Fish の旧設定コメント、および専用 Markdown プレビューの削除。
- 既存の作業履歴、ホストに導入済みのパッケージ、汎用 HTML プレビュー、Leaf と lesspipe の設定は変更対象外。
- 初期セットアップでは両パッケージを導入しなくなり、専用 Markdown プレビューのコマンドと HTML 出力は提供を終了する。専用コマンドの呼び出しはコマンド未検出になる。less のソースコード色付け用フィルターを廃止する。
- ユーザー合意済み。専用 Markdown プレビューを廃止する。未確定事項なし。

## 実行計画

### 2026-12-14 15:00 : pandoc と source-highlight の削除

- [x] 導入設定と実行時の参照を調査する。
- [x] 削除範囲について合意する。
- [x] Makefile と Fish 設定から参照を除き、.lessfilter と専用 Markdown プレビューの 4 スクリプトを削除する。
- [x] make -qp で対象ターゲットの有無と依存関係を検証し、稼働設定を検索して残存参照を確認する。git diff --check と差分レビューを実施する。
- [x] codex-lesson check で状態を確認する。ベクトル検索が利用可能でインデックスがない場合のみ init を実行する。利用可能なら最終回答で検索し、上位 5 件の Scope と該当 Review を確認する。利用できない場合は lessons.md の Rule と Scope を rg で確認する。指摘がなくなるまで回答を修正し、照合結果を Review に記録する。

## Review

### 2026-12-14 15:00 : pandoc と source-highlight の削除

- 導入ターゲットのほか、専用 Markdown プレビューと less のフィルターに実行時依存を確認。削除範囲の合意待ち。
- 合意に従い両パッケージの Makefile ターゲットと tools-all の依存を削除。less の専用フィルターと設定参照、Markdown 専用プレビューのスクリプト 4 本を削除した。
- make -qp で削除ターゲットが存在せず、tools-all の残りの依存が維持されていることを確認。稼働設定に関連参照が残っていないことと、汎用 HTML プレビューのスクリプトが存在することを確認。git diff --check と origin/master 基準の差分チェックに合格。
- lesson のベクトル検索上位 5 件の Scope を照合し、適用すべき指摘がないことを確認。
