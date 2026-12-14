<!-- codex-session-sha256: a6f70a7000fe122228ba944c0ae8b5071dfe38da2952fa54be9395b8bfdc2949 -->

## 合意事項

### 2026-12-14 16:13 : スキルの description 点検

- config/codex/skills 配下の SKILL.md を読み取り、使用場面と目的に加えて手順・手段の要約がある場合を NG とする。記述は変更しない。

### 2026-12-14 16:29 : description 修正の取り込み

- linbro-dev-platform の修正を dotfiles に取り込み、image-artifacts は使用場面と目的だけを記載する。

## Plan

### 2026-12-14 16:13 : スキルの description 点検

- [x] 対象を列挙し、description の全文を抽出する。
- [x] 判定と根拠を確認する。
- [x] lesson と照合し、結果を記録する。

### 2026-12-14 16:29 : description 修正の取り込み

- [x] linbro-dev-platform のローカル develop 最新 5df8a1b と dotfiles の対応ファイルを確認する。
- [x] ユーザー承認後、両方に存在し今回のコミットで変更された5件の description を取り込む。
- [x] その後、image-artifacts を `Use when a visual result would help a human reviewer, to provide a PNG for review.` に更新する。
- [x] 取り込み元との一致と、6件の差分が description の1行だけであることを確認する。
- **承認**　提示した対象・文言・検証手順についてユーザーから「はい」と回答を得た。

## Review

### 2026-12-14 16:13 : スキルの description 点検

- 全11件中、NGは6件。find-document、image-artifacts、create-pr、create-red-tests、commit、create-hld に参照先、ツール、操作順または確認工程の記述がある。
- OKは5件。plan、review-hld、review-source、task-workflow、lesson。レビューの独立性は成果に求める性質として扱い、独立性を確保する具体的な手段を判定対象とした。
- サブエージェントの点検と突き合わせた。lesson はベクトル検索の上位5件を照合し、判定に適用すべき指摘はなかった。

### 2026-12-14 16:29 : description 修正の取り込み

- 5df8a1b の5件を取り込み、image-artifacts に承認済みの文言を反映した。6件とも description だけが変わり、5件は取り込み元と一致した。git diff --check は成功した。
- lesson のベクトル検索上位5件を照合し、追加対応が必要な指摘はなかった。
