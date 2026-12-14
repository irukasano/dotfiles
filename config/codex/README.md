# Codex 設定の同期元

[linbroDevelop/linbro-dev-platform](https://github.com/linbroDevelop/linbro-dev-platform) の
コミット [`cab0ebe719e64c3967bc80d4ecbff3e67f5a028b`](https://github.com/linbroDevelop/linbro-dev-platform/commit/cab0ebe719e64c3967bc80d4ecbff3e67f5a028b)
を基準に取り込んでいる。

## 取り込み範囲

- `AGENTS.md` は同期元と同一。
- `skills/` の対象は `commit`、`create-hld`、`create-pr`、`create-red-tests`、`find-document`、`plan`、`review-hld`、`review-source`、`task-workflow`。
- `lesson`、`implement-issue`、`upgrade-issue`、`use-linbro-dev-platform`、`slot-workflow`、`slot-browser-preview` は取り込み対象外。既存の `lesson`、`image-artifacts`、`bin/codex-lesson` は dotfiles 側で管理する。

## dotfiles 側の変更

- `task-workflow` は `implement-issue` と `upgrade-issue` の例示を省く。
- `plan` はアップグレード検証の手順を保持し、`upgrade-issue` への参照を省く。
- `make codex-settings` は取り込んだ設定と既存のスキルを `~/.codex/` にリンクする。

次回は、記録した SHA から取り込み候補のコミットまでの `config/codex/AGENTS.md` と `config/codex/skills/` の差分を確認する。取り込み範囲と dotfiles 側の変更点を照合し、取り込みと配布の検証後にこの SHA を更新する。
