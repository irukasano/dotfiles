## 合意内容

### 2026-12-14 15:23 : Codex 設定の比較

- dotfiles と linbro-dev-platform の AGENTS.md と Codex スキルを比較し、移植時に影響する差分を報告する。
- implement-issue と upgrade-issue は対象外。設定やスキルの変更は行わない。

### 2026-12-14 15:28 : Linbro の Codex 設定を取り込む

- 合意済み: Linbro の AGENTS.md を同一内容で取り込み、スキル9件を追加し、Makefile の配布対象への追加と make codex-settings による有効化を行う。lesson、implement-issue、upgrade-issue、use-linbro-dev-platform、slot-workflow、slot-browser-preview のコピーは対象外。既存の image-artifacts と codex-lesson は維持する。
- 合意済み: task-workflow から除外スキルの例示を削除し、plan はアップグレード検証の手順を残して upgrade-issue への参照だけを外す。
- 入力はローカル Linbro のクリーンな HEAD、出力は dotfiles 内の設定とホーム側のリンク。配布・検証に失敗した場合は原因を確認し、既存リンクを別の配布元で上書きする判断が必要なら確認する。
- 合意済み: config/codex/README.md に元リポジトリ、完全なコミットID、対象、除外、dotfiles 側の差分を記録する。確認した候補は cab0ebe719e64c3967bc80d4ecbff3e67f5a028b。


## 実行計画

### 2026-12-14 15:23 : Codex 設定の比較

- [x] AGENTS.md、スキル一覧、配布・有効化方法を確認する。
- [x] 共通スキルの本文と、追加スキルの責務・依存関係を比較する。
- [x] lesson スキルで回答を検証する。check で利用可否を調べ、必要に応じて初期化し、上位 5 件と該当 Review を照合する。ベクトルが使えない場合は Markdown の Rule と Scope を確認する。

### 2026-12-14 15:28 : Linbro の Codex 設定を取り込む

- [x] 除外スキルを確定し、task-workflow と plan に残る参照の扱いについて合意を得る。
- [x] 同期元の記録の配置を確定する。
- [x] 合意した範囲でスキル、AGENTS.md、Makefile を更新する。
- [x] 隔離したホームで make codex-settings を検証し、対象と除外、リンク先、再実行を照合する。
- [x] ホーム側に配布し、リンク先と実ファイルを確認する。
- [x] lesson の check でベクトルとインデックスの可否を確認する。利用可能なら必要に応じて初期化し、回答を検索して上位5件と該当 Review を照合する。利用不可なら Markdown を照合する。判定経路と結果を Review に記録する。

## Review

### 2026-12-14 15:23 : Codex 設定の比較

- 結論: AGENTS.md は 148 行から 45 行へ。task-workflow を入口にすることで共通手順が分離された一方、計画の着手条件、再開形式と署名失敗時の規約は変わる。
- 確認結果: 実ファイルの差分、スキル間の参照、Makefile、現在のホーム配布先を確認した。対象外の 2 スキルは本文の比較から除外し、対象スキルからの参照のみ記録した。codex-lesson 本体は cmp で一致。
- 検証: 設定ファイルの HEAD との差分なし。lesson はベクトル検索の上位 5 件の Rule と Scope を確認し、今回の読み取り比較に適用が必要な指摘はなかった。

### 2026-12-14 15:28 : Linbro の Codex 設定を取り込む

- 取り込みの範囲、同期元記録、Makefile による配布はユーザー承認済み。
- Linbro の cab0ebe719e64c3967bc80d4ecbff3e67f5a028b から AGENTS.md と9スキルを取り込み、除外したスキルへの参照だけを task-workflow と plan から削除した。同期元、対象、除外、差分を config/codex/README.md に記録した。
- 一時ホームで make codex-settings を2回実行し、配布先、取り込み元との差分、相対リンク、除外対象を照合した。実ホームで make codex-settings を実行し、AGENTS.md、11スキル、codex-lesson のリンク先と除外対象を確認した。git diff --check は成功した。
- lesson はベクトル検索の上位5件と該当 Review を照合した。昇格実行の結果とタスク記録の構造を確認した。Codex の次回起動でのスキル一覧表示は未確認。
