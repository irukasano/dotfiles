## 合意内容

### 2026-12-02 10:45 : pass-sync の既存認証による停止
- 目的: `bin/pass-sync` の停止理由を特定し、既存 password-store を安全に同期できるようにする。
- 変更対象: `bin/pass-sync` と対応する検証。
- 非変更対象: `bin/pass-bootstrap`、通常の `bin/gh`、password-store の保存形式。
- 入出力: `y` による削除確認を入力に、既存 store の `pass git pull` を実行する。token 本文は表示しない。
- 運用方法: 既存 native gh 認証があれば削除を予告し、`y` の入力後に `github.com` の保存済み全アカウントを削除してからデバイスコード認証へ進む。既存認証がなければ直ちにデバイスコード認証へ進む。
- 失敗時挙動: `y` 以外または入力なしでは認証を変更せず中止する。logout に失敗したら同期せず中止する。pull 失敗時は従来どおり新しい native 認証を保持する。
- 既存機能への影響: `pass-sync` 実行時の native gh 認証だけを変更する。
- 未確定事項: なし。
- ユーザー確認が必要な項目: なし。2026-12-02 に上記仕様で合意。

## 実行計画

### 2026-12-02 10:45 : pass-sync の既存認証による停止
- [x] 関連スクリプト、テスト、過去の合意を確認する。
- [x] 現在の認証と password-store の状態を確認する。native gh の保存 token は取得可能だが GitHub API が 401、store の作業ツリーは clean。
- [x] 仕様を確認し、合意内容を確定する。
- [x] `gh auth status --json hosts` から保存アカウントを取得し、`y` の場合に全件を logout する。
- [x] 既存認証なし、`y` 承認、拒否、複数アカウント、pull 失敗を fixture で検証する。
- [x] 構文、関連テスト、差分を確認する。
- [x] Review を記録し、lesson skill の `check` と Markdown 照合で最終回答を検証する。

## Review

### 2026-12-02 10:45 : pass-sync の既存認証による停止
- 原因: `bin/pass-sync` は native gh に認証情報が保存されていると同期前に停止する。現環境では保存 token が取得できるが、環境変数を除外した native gh の GitHub API 呼出しが HTTP 401 となる。store 作業ツリーは clean。
- ユーザーの修正指摘: `pass-sync` の用途は他環境で更新した token を pull することであり、この環境の既存 native gh 認証は無効で、保持する必要はない。保持を前提にした一時設定案は運用に合わない。
- ユーザーの追加指摘: デバイスコード認証をエージェントが長時間待つ必要はない。期限切れになるまで待機するより、ユーザーに `bin/pass-sync` の手元実行を案内すればよい。
- 修正内容: `gh auth status` から `github.com` の保存済みアカウントを列挙し、既存認証があれば `y` 確認後に全件 logout してデバイスコード認証に進むようにした。拒否または EOF では認証を変更しない。
- 検証結果: `sh -n bin/pass-sync ai/tasks/workspace/test-pass-sync.sh`、`ai/tasks/workspace/test-pass-sync.sh`、`ai/tasks/workspace/test-pass-bootstrap.sh`、`git diff --check` は成功。実機では既存認証の削除とデバイスコード発行まで確認したが、ユーザーのブラウザ認証前にコードが期限切れとなり、pull は未実行。
- 最終状態: native gh に保存済み認証なし。password-store の作業ツリーは clean。ユーザーが手元で `bin/pass-sync` を再実行する。
- 追記（ユーザー報告）: 手元での `bin/pass-sync` 実行が成功し、同期できたとの報告を受けた。
- lesson skill: `check` は vector unavailable を返したため Markdown の Rule と Scope を `rg` で照合した。認証経路、正本 token、失効認証、手元実行の lesson に照らし、最終案内に追加修正は不要。
