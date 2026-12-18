<!-- codex-session-sha256: 3ebfc853d5a7bebc8e0faccbaab0558fd0136eaf53bede05054cf23b3bf1a6e0 -->

## 合意事項

### 2026-12-18 09:29 tmux Codex resume の GPG 転送調査

- リモートの tmux で Alt+p,c は GPG 転送の pinentry が表示され、Alt+p,r は github/cli-token の登録要求が出る理由を調査する。
- 対象は tmux の起動経路、gh/pass の認証処理、転送設定と既存の調査履歴。既存コード・文書・設定の読み取りで原因と追加確認事項を整理する。
- 実装・認証情報・設定変更・実機での復号操作は今回の依頼に含まれない。秘密値を出力しない。

### 2026-12-18 09:35 tmux Codex 起動時の Fish 経由化

- ユーザーは resume 時も Fish を経由して起動する案を提示。共通の起動スクリプトで新規起動と resume の両方を明示的に Fish 経由にする案を確認する。
- 変更対象は open-codex-pane.sh の起動処理。既存のペイン作成・引数透過・認証処理を維持する。
- ユーザーの「はい」により、共通スクリプトを明示的な Fish 経由に変更し、隔離環境で検証する案に合意した。

## Plan

### 2026-12-18 09:29 tmux Codex resume の GPG 転送調査

- [x] tmux の c/r 起動経路と環境の継承を比較する。
- [x] gh/pass の登録要求の出力条件と GPG 転送の設定・履歴を照合する。
- [x] 確定事項、実機で必要な確認、結論を記録し報告する。

### 2026-12-18 09:35 tmux Codex 起動時の Fish 経由化

- [x] Fish の -c と argv の仕様、共通スクリプトの利用箇所を読み取り確認した。
- [x] ユーザーの「はい」で実行計画を承認済み。open-codex-pane.sh の split-window に /usr/bin/fish -c と exec $argv を渡し、スクリプト名・既存引数を引数として保持する。c/r 共通で適用する。
- [x] bash の構文・差分を確認。隔離した一時 HOME、tmux ソケット、模擬 Codex 起動スクリプトで、両経路が Fish の環境変数を取得し、resume と任意引数を維持し、右ペインを選択することを確認する。実 pass・GPG の復号や実 tmux セッションの変更は行わない。

## Review

### 2026-12-18 09:29 tmux Codex resume の GPG 転送調査

- `config/tmux/tmux.conf:109-110` は同じ起動スクリプトに r だけ resume を追加。`open-codex-pane.sh:38` の `split-window` へのコマンド引数は c が1個、r が2個となる。インストール済み tmux 3.5a のマニュアルで単一引数は shell 経由、複数引数は直接実行と確認。default-shell は Fish。Fish の付属文書で非対話シェル起動時も config.fish を読み込むことを確認した。
- Fish の `config.fish:103-108` はホスト別ファイルを読み、`config-harutaka-datahub.fish:1` は GNUPGHOME を ~/.gnupg-forward に設定する（12/16 の commit 27d6ff3）。r はこの初期化を経由しない。tmux のグローバル環境とセッション環境の合成結果に GNUPGHOME がなければ、pass は通常の GPG ホームを使う。tmux の設定には GNUPGHOME の更新指定がない。これが c/r の挙動差を説明する原因候補。
- `codex-pane.sh:35-45` では GitHub origin の場合は両方とも codex-with-gh を選択し、`bin/codex-with-gh:21` で起動前に gh --ensure-auth を実行する。`bin/gh:148-158` は pass show の stderr を破棄し、対話 TTY での失敗を未登録と扱う。`bin/gh:113` の pass insert がユーザーの報告した登録入力を表示する。復号の失敗と項目不存在を区別しないため、メッセージから実際の GPG エラーは判定できない。
- リモートの通常ペインで printenv GNUPGHOME、tmux show-environment -g GNUPGHOME、tmux show-environment GNUPGHOME、tmux show-options -v update-environment を確認すれば、環境継承の仮説を判定できる。リモートの実際の環境値と stderr は未取得。実際の pass 復号、設定変更は未実施。
- lesson のベクトル検索上位5件を確認し、関連する Review と照合した。ソースと付属マニュアルで確定した起動経路の差と、リモート環境の確認が必要な原因の特定を区別した。秘密値を表示せずに確認する方針を適用した。

### 2026-12-18 09:35 tmux Codex 起動時の Fish 経由化

- Fish の付属マニュアルで -c の追加位置引数が $argv に格納されることを確認した。承認後に着手する。
- `open-codex-pane.sh:38` の split-window に `/usr/bin/fish -c 'exec $argv'` を指定し、c/r 共通で Fish の初期化を経由するよう変更した。既存引数は追加の位置引数として渡す。
- `bash -n` と `git diff --check` が成功。隔離環境の実 tmux 3.5a、Fish 4.0.6、ホスト別 GPG 設定を読み込む模擬 HOME、模擬 codex-pane.sh を使用した。通常サンドボックスでソケット接続が拒否されたため、専用ソケットに限定した昇格実行で再試行し、引数なし、resume、空白・空文字・特殊文字を付けた resume の全3ケースが成功。GNUPGHOME、作業ディレクトリ、引数境界、右ペインの選択を照合した。一時 HOME と検証用スクリプトを削除した。
- 実リモート環境への導入と実 GPG pinentry の確認は未実施。lesson のベクトル検索上位5件を確認し、既存の関連 Review と照合した。Fish 起動経路の検証結果と GPG の実機検証の範囲を明示する。
