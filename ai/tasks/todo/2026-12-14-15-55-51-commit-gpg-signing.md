<!-- codex-session-sha256: db97b3f9b2455f8f7b151645497fe2b8677460ab05cccca42d9c0f1974b93743 -->

## 合意事項

### 2026-12-14 15:55 : commit スキルの GPG 署名手順
- 対象は commit スキルの署名手順。変更・検証では実際の commit や GPG 設定変更を行わない。
- `commit.gpgSign` が false なら通常どおり commit する。既存手順に従い未設定時も同様とする。
- true で署名に失敗した場合は、権限昇格と `DISPLAY=:0` を併用して署名付き commit を再試行する。
  - **根拠**　依頼の「DISPLAY:=0」は過去の GPG 診断で署名に成功した環境変数の指定 `DISPLAY=:0` と解釈する。
- 昇格で復旧できず、gpg-agent で `ignore-cache-for-signing` が無効なら、ユーザーに `echo test | gpg --clearsign` の実行を依頼し、成功した場合は署名付き commit を再試行する。
- 署名を復旧できない場合は、明示的承認を得た場合に限り対象の commit に `--no-gpg-sign` を指定する。

## Plan

### 2026-12-14 15:55 : commit スキルの GPG 署名手順
- [x] 既存スキルと関連する GPG 診断記録を確認する。
- [x] 実行計画をユーザーが「はい」と承認した。
- [x] `config/codex/skills/commit/SKILL.md` の GPG 署名手順を更新する。
- [x] 各分岐を依頼と照合し、`git diff --check` で差分を検証する。実際の署名や commit は検証に含めない。

## Review

### 2026-12-14 15:55 : commit スキルの GPG 署名手順
- commit スキルに昇格と DISPLAY=:0 での再試行、キャッシュ設定に応じた clearsign の依頼、承認後の署名省略を記載した。
- 各分岐を承認済み計画と照合し、git diff --check が成功した。実際の署名や commit は検証範囲外。
- lesson のベクトル検索上位5件と関連する GPG 診断の Review を確認した。
