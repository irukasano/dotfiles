# Lessons
## 表示の情報優先度

- ID: `6be9a63e-4b60-4ba4-8830-467c5fe5db95`
- Rule: 表示フォーマットを提案するときは、識別子を補助情報として主要情報の後ろに置くことを優先して検討する。
- Scope: UI表示設計、情報階層、フォーマット提案
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 不要なプレースホルダを避ける

- ID: `30ed721f-0c1f-42c2-9718-ffd565c7b8e5`
- Rule: 空でも意味が通る UI では、親切さを理由にプレースホルダ文言を追加しない。
- Scope: UI、空状態、入力補助文言
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 引用記法の意味を保つ

- ID: `9e86dc63-a970-4600-8529-d772f9ebfe53`
- Rule: 引用である意味がない補足本文には引用記法を使わず、通常の段落を使う。
- Scope: Markdown、文書作成、引用
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## Bash と Python の stdin 競合

- ID: `0e2427aa-6358-44b4-ad5e-d05390446acd`
- Rule: Bash のパイプ入力を処理する際、Python のプログラム入力に heredoc を使って stdin を競合させない。標準入力データには `python -c` または一時ファイルを使う。
- Scope: Bash、Python、パイプ、標準入力
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 対話 UI 前の認証

- ID: `0aefbf1b-9c2c-4890-9eba-7bb03fc01c97`
- Rule: 全画面対話 UI と認証プロンプトを組み合わせるときは、UI 起動前に親プロセスで認証を完了し、認証情報を子へ引き継ぐ。
- Scope: CLI、fzf、認証、対話 UI
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 既存トークンを継承するラッパー

- ID: `8426d209-886f-4f4c-a7c5-c70beeae7669`
- Rule: 認証を復元する CLI ラッパーは、既存のトークン環境変数があれば認証処理をスキップし、全画面 UI の起動前に認証を完了する。
- Scope: CLIラッパー、fzf、gpg、環境変数、認証
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 認証確認で秘密を出力しない

- ID: `fd201125-0f88-4a10-a484-0db4a5f7daa2`
- Rule: 認証成立だけが目的なら、平文シークレットを stdout に出すフローではなく無出力の確認フローを使う。
- Scope: CLI、認証、シークレット、stdout
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## LLM 入力前の差分文字コード正規化

- ID: `fd690c8b-f5a9-4b1b-9cd2-40f393600a8d`
- Rule: git diff を LLM の入力に渡すときは、非 UTF-8 のファイルが混ざる前提で、入力直前に UTF-8 安全なテキストへ変換する。
- Scope: Git、LLMプロンプト、文字コード、CP932
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## タスク記録の構造を保つ

- ID: `718732a3-9fb8-477d-8c04-336f65b92d8a`
- Rule: タスク記録は依頼ごとの見出し内に Plan と Review を追記し、マージ競合時は双方のタスクブロックを残して解消する。
- Scope: AIタスク管理、Markdown、Gitマージ競合
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 設定生成の冪等性

- ID: `3f9801c6-9bda-4aa7-b9ce-fa4e97bd83e9`
- Rule: 設定ファイルを生成・更新するときは、後続の追記設定を消さない管理範囲または marker を設け、再実行の冪等性を確認する。
- Scope: 設定生成、冪等性、ファイル更新
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 管理済み設定を自動更新しない

- ID: `817aac36-fa65-4646-991b-33165f16970a`
- Rule: 既存の管理済み設定を、ユーザーの明示なしに自動更新しない。生成処理では既存 marker を検出したら更新をスキップする。
- Scope: 設定管理、生成スクリプト、ユーザー承認
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## symlink 前に親ディレクトリを作る

- ID: `f5e9e378-c7d2-4744-8dd1-09d04cd4a8d1`
- Rule: セットアップで symlink を作るときは、初回実行で親ディレクトリがない前提で先に `mkdir -p` を行う。
- Scope: セットアップ、symlink、Bash、初回実行
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## runtime config の実バイナリ検証

- ID: `023a4845-4788-42f3-b915-589054896087`
- Rule: 実行時に読まれる設定へ editor 補助用の schema キーなどを加えたときは、対象バイナリを起動してパース互換性を確認する。
- Scope: runtime config、schema、互換性、設定検証
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## Yazi 設定の非対話検証

- ID: `a1506615-d626-4c91-93ab-cd4418bbd2a4`
- Rule: Yazi の設定変更後は、まず `yazi --debug </dev/null` を実行して設定パースと依存解決を確認する。
- Scope: Yazi、設定変更、非対話検証
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 外部 Lua plugin の API 互換性

- ID: `f8f52ce6-0b0e-426c-9367-8f1e7ad9c71f`
- Rule: 外部 plugin の不具合では README だけに頼らず導入済み実装を確認し、現行ホスト API との名前・仕様のずれを調べる。
- Scope: Lua plugin、ホストAPI、互換性調査、Yazi
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 表示不具合では実データを確認する

- ID: `a87321ad-f6c8-435f-a459-a6c027546c1a`
- Rule: 表示崩れを診断するときは、余白やフォーマットだけでなく、表示元の実データ値を先に確認する。
- Scope: UI、表示不具合、デバッグ、一次情報
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## ラッパーの環境変数の出所を追う

- ID: `5b545710-6902-43f9-b9a2-f7ebb4bd598b`
- Rule: CLI ラッパーの出力に現れる環境変数を親 shell の状態と決めつけず、子プロセスの分岐と export を含む伝播経路を確認する。
- Scope: CLIラッパー、環境変数、プロセス境界、デバッグ
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## ラッパー認証の再取得を区別する

- ID: `a1481642-590e-4b2d-a18c-3ab493df6316`
- Rule: ラッパーが後続コマンドで認証情報を再取得する経路と、親プロセスからの環境変数継承を混同せず、最後の exec まで実装を追って判断する。
- Scope: CLIラッパー、認証、環境変数、exec
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## シークレット出力テストを隔離する

- ID: `46059043-c367-43f3-9751-dfa8535dcf68`
- Rule: シークレットを stdout に出しうる経路の fixture テストでは、対象環境変数をコマンドごとに明示的に unset し、実トークンを出力する分岐に入らないことを確認する。
- Scope: テスト、fixture、シークレット、環境変数、stdout
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## 移行方針と実行手段を分ける

- ID: `2b52b44d-7eb8-4c28-ab52-953a5473922e`
- Rule: データ移行を提案するときは、移行方針と、専用 skill・一回限りの既存コマンド・手作業のどれで実行するかを明示して区別する。
- Scope: データ移行、提案、運用、実行手段
- Review: `ai/tasks/todo/2026-09-25-17-01-48-lesson-migration.md#2026-09-25-1701--lesson`
## no-tty 認証試行で pinentry を起動しない

- ID: `1026e089-0f75-44e2-998c-6fc4ed2ef6cf`
- Rule: no-tty 実行で認証キャッシュの状態を調べるときは、キャッシュ切れ時に pinentry や対話 UI を起動しないことを明示的に保証し、単なる復号試行の成否を判定に使わない。
- Scope: CLIラッパー、GPG、pinentry、no-tty、認証
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1042--no-tty-での-pinentry-起動リスク訂正`
## GPG キャッシュ共有は agent 接続可能性を確認する

- ID: `63b0466c-0708-4f0a-adaa-719ac29b0e72`
- Rule: 対話端末と no-tty sandbox 間で GPG agent キャッシュの共有を前提にするときは、キャッシュ有無だけで成功を判断せず、両環境の agent socket 到達性と GPG の必要なファイル書込み可否を一次情報で確認する。
- Scope: GPG、gpg-agent、sandbox、no-tty、認証
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1042--gpg-agent-キャッシュ共有失敗の再調査`
## Codex sandbox 内で pass と GPG の復号を前提にしない

- ID: `516ecaff-b0d4-4f73-8a02-9435f644346e`
- Rule: Codex CLI の workspace-write sandbox で認証情報を利用する設計では、pass と GPG による sandbox 内の復号を前提にしない。GPG の agent 接続や lock file・状態管理はホームディレクトリへの書込みを要し、書込み許可で回避すると秘密鍵領域への権限を広げすぎる。復号は sandbox 外の信頼境界で完了し、必要な認証情報の受け渡し範囲を明示的に限定する。
- Scope: Codex CLI、workspace-write sandbox、GPG、pass、認証情報、権限境界
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1042--codex-sandbox-内の-gpg-復号に関する-lesson`
## Codex の環境変数継承は基礎モードも確認する

- ID: `a0d9ef3b-957c-4e3a-a0fe-0620d51b7b4f`
- Rule: Codex CLI の子コマンドへ認証用環境変数を渡す設計では、TOKEN 名の自動除外設定だけで継承を判断しない。shell_environment_policy の inherit による基礎継承モードと、実際の sandbox 内での存在確認を合わせて検証する。
- Scope: Codex CLI、shell_environment_policy、環境変数、認証、GH_TOKEN
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1042--codex-の環境継承基礎モードに関する訂正`
## 認証比較は実行経路まで一致させる

- ID: `8e41b8c8-6685-4ace-b5ac-91072451296d`
- Rule: 認証の成否が食い違うときは、host だけでなく token の取得元・変換・受け渡し経路を一致させ、secret 本文を出さないハッシュ等の一次情報で比較してから token の失効や更新要否を判断する。
- Scope: 認証、CLIラッパー、GitHub CLI、pass、GPG、環境変数
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1202--同一-host-であることの再訂正`
## 制限環境の認証表示は通信結果で検証する

- ID: `2eb6010a-b8c7-41b4-b00a-b2bbed68dc2e`
- Rule: ネットワーク制限下の CLI が token invalid と表示しても、認証失敗と断定しない。認証ヘッダーを伏せた API 呼出しの HTTP 応答などで、通信失敗と credential 失効を分けて確認する。
- Scope: 認証、GitHub CLI、Codex sandbox、ネットワーク制限、環境変数
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1211--token-同一性の確認`
## credential helperのGPG入出力は実機で検証する

- ID: `21fe64d7-3b43-41d8-ad03-63fbce55697b`
- Rule: Git credential helper のように標準入力がプロトコル用 pipe で占有される経路で対話的な GPG 復号を試みる場合、GPG_TTY 設定や子プロセス stdin の切替だけで pinentry が利用可能とは判断しない。cache を消した実際の helper 経路で検証する。
- Scope: Git credential helper、GPG、pinentry、pass、TTY、標準入力
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1519--cache-切れ-pinentry-の再計画`
## pinentry診断ではstderrを保持する

- ID: `94e7154b-40b5-4788-8846-5631e8f4d7a2`
- Rule: pinentry を起動し得る GPG 復号経路を診断するときは、存在確認のために stderr を無条件に破棄しない。secret の stdout は command substitution 等で閉じ、GPG の実際の失敗原因を stderr から確認する。stderr を保持しても pinentry の terminal 可用性は別途検証する。
- Scope: GPG、pinentry、pass、Git credential helper、TTY、標準エラー、認証
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1527--pinentry-stderr-の再計画`
## 単独復号成功をhelper内pinentry可用性の根拠にしない

- ID: `35c9dd80-4fe0-418f-a96e-37dd80abfe59`
- Rule: 標準入力やプロセスグループが異なる credential helper 内で GPG/pinentry を使う設計では、単独の pass 復号成功から helper 内の pinentry 可用性を推論しない。cache を消した実際の helper 経路で terminal 取得を確認する。
- Scope: Git credential helper、GPG、pinentry、pass、TTY、認証
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1533--credential-helper-内-pinentry-の-tty-取得失敗`
## 非対話認証の成功をcacheなしの対話成功と混同しない

- ID: `90561c2b-1c8f-463c-b8a8-e2fcbfaa4294`
- Rule: no-TTY の認証経路が成功していても、GPG agent cache による復号と cache 切れ時の pinentry 対話を区別する。cache-only の既存挙動を対話復号へ拡張する前に、cache を消した実行で検証する。
- Scope: GPG、gpg-agent、pinentry、Git credential helper、no-TTY、認証
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1537--修正前-credential-helper-の-cache-only-挙動`
## 認証回帰では既知の正常commitを実装単位で比較する

- ID: `49eb781e-2dcf-443d-aa5b-83716e8eadeb`
- Rule: 認証フローの回帰報告では、直近変更だけから原因を推測しない。ユーザーが示す既知の正常 commit の実装を現行と比較し、同じ実行経路の差分を特定してから修正範囲を決める。
- Scope: 認証、Git履歴、CLIラッパー、Git credential helper、GPG
- Review: `ai/tasks/todo/2026-10-07-10-42-01-gh-auth-current-specification-investigation.md#2026-10-07-1537--10b917c-の-credential-helper-互換復元`
## 既存 password-store の移行と新規 bootstrap を区別する

- ID: `f9807e21-9853-4a20-ab2c-285f798ef0ef`
- Rule: password-store の初期化・同期手順を案内するときは、store が未存在の新規環境と、既存の非Git管理 store を Git remote へ移行する環境を区別する。後者では clone による置換を前提にせず、remote の正本性と既存データの扱いを確認してから Git 初期化または移行手順を決める。
- Scope: pass、password-store、Git、GitHub、認証bootstrap、移行手順
- Review: `ai/tasks/todo/2026-10-08-14-07-00-gh-pass-public-key-diagnosis.md#2026-10-08-14xx--既存-password-store-の-github-移行手順の整理`
## bootstrap credential と正本の認証情報を混同しない

- ID: `9e36417d-0050-44c4-a19e-233499b4e567`
- Rule: 認証情報を持つ正本データを clone するための一時 bootstrap credential は、明示的な更新仕様がない限り clone 後の正本 entry に保存してはならない。clone 後は正本 entry の復号・利用確認を行い、一時 credential はその用途だけで破棄する。
- Scope: GitHub CLI、device authentication、pass、password-store、Git、認証token、bootstrap
- Review: `ai/tasks/todo/2026-10-08-14-07-00-gh-pass-public-key-diagnosis.md#2026-10-08-14xx--bootstrap-による共有-token-上書きの修正`
## ユーザーが指定した正本を前提から外さない

- ID: `7c4657a8-d515-4dba-8232-29a2904bade7`
- Rule: ユーザーがデータの正本を明示している場合、未初期化・複数正本などの一般的な代替前提を混ぜず、その正本を固定した最短の運用手順を提示する。例外は実際にその前提が崩れる証拠がある場合だけ確認する。
- Scope: 要件確認、運用手順、Git、password-store、GitHub、認証
- Review: `ai/tasks/todo/2026-10-08-14-07-00-gh-pass-public-key-diagnosis.md#2026-10-08-15xx--github-password-store-正本の前提を維持する`
## global option はサブコマンド前に置く

- ID: `6f248559-55c6-4376-aea7-470c4bc2028f`
- Rule: CLI 文書で global option を伴うコマンド例を示すときは、option をサブコマンドより前に配置し、実際の引数パーサーで実行確認する。
- Scope: Codex skill、argparse CLI 文書
- Review: `ai/tasks/todo/2026-10-08-15-40-08-codex-lesson-option-order.md#2026-10-08-1540--codex-lesson-オプション順序の調査`
## セットアップの診断と初期化を分離する

- ID: `bc6e5aa9-dcc9-44b4-900f-68f6363c55cc`
- Rule: ローカルモデルを使うセットアップでは、キャッシュ設定をライブラリの import 前に診断・索引化を含む全実行経路へ渡し、診断コマンドの副作用に依存せず索引初期化を明示的に実行する。
- Scope: Python、sentence-transformers、Hugging Face キャッシュ、SQLite、セットアップ、初期化
- Review: `ai/tasks/todo/2026-10-08-17-33-56-codex-lesson-initial-index.md#2026-10-08-1733--初期導入時の-lesson-sqlite-索引`
## 索引の配置要件を推測しない

- ID: `9337f6e1-9ce1-42a8-8056-68ce266e576e`
- Rule: リポジトリ単位で保持すべきデータの索引配置は、集約方式を推測せず、利用者が指定した保存単位と初期化手順に従う。
- Scope: Codex lesson、SQLite、リポジトリ単位のデータ管理
- Review: `tasks/todo/2026-10-09-09-34-09-cross-repository-lesson-index.md#2026-10-09-09-34-他リポジトリでの-lesson-sqlite-索引`
## Git credential helper の no-tty と対話端末を区別する

- ID: `f38edb9a-5a6c-4c3f-9f3c-de48cc1102f8`
- Rule: credential helper の stdin が protocol pipe でも、呼出元の制御端末が使える場合がある。pinentry を抑止するときは stdin の TTY 有無だけで判断せず、UI を許可する通常端末と no-UI の agent 実行を区別する。
- Scope: Git credential helper、GPG、pinentry、TTY、Codex、process ancestry
- Review: `ai/tasks/todo/2026-10-16-08-54-39-gh-credential-no-tty-prompt.md#2026-10-16-0854--no-tty-と-terminal-非対話を区別する`
## Codex 配下の認証可否を親プロセスから判定する

- ID: `12ffa11f-8063-48df-9405-e2e0567a74c6`
- Rule: 認証ラッパーの対話可否を分けるときは、呼出し元の親プロセス文脈を先に判定し、その後に許可される認証情報を選ぶ。stdin の TTY 状態だけで agent UI の可否を決めず、Codex 配下で許可されない認証手段へフォールバックさせない。
- Scope: GitHub CLI、Git credential helper、Codex、親プロセス、GH_TOKEN、GPG、pinentry
- Review: `ai/tasks/todo/2026-10-16-08-54-39-gh-credential-no-tty-prompt.md#2026-10-16-0905--親-codex-優先の認証マトリックス`
## sandbox 制限と昇格要求の未実施を区別する

- ID: `15cabc82-c648-40df-ad00-5b1f15a75931`
- Rule: sandbox 内のアクセス制限を越える必要があるとき、技術的に不可能と断定する前に、依頼がその操作と秘密情報の利用まで認可しているか確認する。認可された操作なら昇格実行を要求し、その審査結果を確認する。昇格要求を出していない場合は、sandbox 内の失敗と審査による拒否を区別して伝える。
- Scope: Codex sandbox、require_escalated、承認レビュー、GPG、秘密情報、Git メタデータ
- Review: `ai/tasks/todo/2026-10-16-08-54-39-gh-credential-no-tty-prompt.md#2026-10-16-0930--権限昇格判断のセッション間再発防止`
## プロセス祖先判定で PID 1 を検査する

- ID: `b083d56f-3347-46f1-8942-354bdb1cd05b`
- Rule: プロセス名前空間内の祖先判定では PID 1 を走査対象から除外しない。コンテナやsandboxでは目的の親プロセス自身が PID 1 になり得るため、終端の PID 1 も判定する。
- Scope: Linux、プロセス名前空間、親プロセス判定、CLIラッパー、sandbox
- Review: `ai/tasks/todo/2026-10-16-08-54-39-gh-credential-no-tty-prompt.md#2026-10-16-0946--pid-1-の-codex-判定漏れ`
## 質問と仕様は構造で整理する

- ID: `58615b71-44a7-4d24-9e65-7e82f15a97f4`
- Rule: 仕様確認や設計整理では、条件を長い文章に詰め込まず、表や箇条書きが役立つ場合に使って要点と関係を見やすくする。条件や分岐が重なるときは、前提・条件・結果を分けて示す。
- Scope: 仕様確認、計画、設計文書、質問の提示
- Review: `ai/tasks/todo/2026-10-16-16-41-34-question-format.md#2026-10-16-1641--仕様確認時の質問書式`
## CLI 導入方法は公式推奨を確認する

- ID: `630c85d5-aa01-4a0e-ae62-cc3b6218d2b2`
- Rule: CLI のインストールタスクを追加するときは、既存のパッケージ管理方式だけで導入方法を決めず、ベンダー公式の推奨手順と配布元による最新版の保証を確認する。
- Scope: Makefile、Linux、CLI インストール、AWS CLI、パッケージ管理
- Review: `ai/tasks/todo/2026-10-20-14-55-09-awscli-task.md#2026-10-20-1503--aws-公式インストーラーへ変更`
## 既存メニューへの項目追加をキー割り当てと混同しない

- ID: `400ed4ad-eb53-4f4a-a665-b05144c287e1`
- Rule: 既存のキー操作への追加依頼では、キー動作そのものの変更と、そのキーで開くメニューへの選択肢追加を混同しない。起動キーと対象 UI を確認し、実際の設定構造に合わせて変更範囲を決める。
- Scope: Yazi、キーバインド、対話式 opener メニュー、要件確認
- Review: `ai/tasks/todo/2026-11-25-09-35-32-yazi-alt-enter-copy-path.md#2026-11-25-0935-yazi-shiftenter-メニューに-copy-path-を追加`
## 同期時の失効認証を保持前提にしない

- ID: `3fba91d2-75cf-439e-9feb-5832f36dc2f5`
- Rule: 他環境で更新された認証情報を同期する CLI の障害対応では、現在環境の保存済み認証が失効していると確認できた場合、その保持を前提に復旧設計を選ばない。利用者の同期運用を確認してから削除と再認証の手順を決める。
- Scope: GitHub CLI、password-store、pass-sync、認証同期、失効 token
- Review: `ai/tasks/todo/2026-12-02-10-45-19-pass-sync-existing-auth.md#2026-12-02-1045--pass-sync-の既存認証による停止`
## 対話認証は手元実行を案内する

- ID: `e45aad77-095a-487c-bb53-60e5252b12b8`
- Rule: ブラウザでのデバイスコード入力が必要な CLI を代理実行し、利用者が自分の端末で同じコマンドを実行できる場合、長時間の認証待機を続けず、手元実行のコマンドと必要な入力を簡潔に案内する。
- Scope: GitHub CLI、device authentication、対話 CLI、代理実行、運用案内
- Review: `ai/tasks/todo/2026-12-02-10-45-19-pass-sync-existing-auth.md#2026-12-02-1045--pass-sync-の既存認証による停止`
## エージェントが実行したコマンドのエラーは自分で採取する

- ID: `e7583db0-1496-4743-85d0-df9484ffab13`
- Rule: エージェント側で実行されたコマンドの stderr をユーザーが参照できない場合は、参照可能な実行記録を確認するか、同じ実行環境で副作用のない最小再現を行い stderr を採取する。過去の実行と再現結果は区別する。
- Scope: Codex、CLI 診断、サンドボックス、ユーザーから見えない実行結果
- Review: `ai/tasks/todo/2026-12-14-15-10-31-gpg-pinentry-diagnosis.md#2026-12-14 15:13 : Codex 側で GPG エラーを採取`
## GTK による GPG 署名は agent 接続と表示先を別々に確認する

- ID: `bf44b047-63ce-4833-a06b-598cb4d9b8e5`
- Rule: サンドボックス内で失敗した GPG 署名を承認済みの昇格実行で再検証するときは、ホストの gpg-agent に接続できることと、GTK pinentry 用の X ディスプレイに接続できることを別々に確認する。DISPLAY が欠けている場合は利用できる表示先を確認して渡し、まず commit を作らないテスト署名で検証する。
- Scope: Codex、サンドボックス、GPG 署名、gpg-agent、pinentry-gtk-2、X11
- Review: `ai/tasks/todo/2026-12-14-15-10-31-gpg-pinentry-diagnosis.md#2026-12-14 15:14 : 昇格後の署名確認`
## 検証報告は環境と実施方法を対応づける

- ID: `13ef5ff5-f209-458b-8b8a-2d2e2d1e1ebc`
- Rule: 検証結果を報告するときは、環境ごとに実行した操作と結果を対応づける。実行とドライランが混在する場合は、箇条書きや表で検証範囲が分かるように示す。
- Scope: 作業報告、検証範囲、実環境、一時環境、ドライラン
- Review: `ai/tasks/todo/2026-12-14-16-32-26-gpg-forward.md#2026-12-14-1654--検証範囲の報告を明確にする`
