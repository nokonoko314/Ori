## Status bar. Items read “name · state”; the name is “Language server” until a server is found.

lsp-idle = 言語サーバー · 未起動
lsp-idle-name = { $server } · 未起動
lsp-status-searching = 言語サーバー · 検索しています…
lsp-status-missing = 言語サーバー · 見つかりません
lsp-status-not-installed = 言語サーバー · 未インストール
lsp-unavailable-short = 言語サーバー · 利用できません
lsp-ready-more = { $server } +{ $count }
lsp-starting = { $server } · 起動しています…
lsp-stopping = { $server } · 停止しています…
lsp-progress = { $server } · 処理しています…
lsp-progress-percent = { $server } · { $percent }%
lsp-failed = { $server } · 起動できませんでした
lsp-elsewhere-short = { $server } · 別のウィンドウ

## Status item tooltips and search results.

lsp-searching = 言語サーバーを探しています…
lsp-missing = 言語サーバーが見つかりません
lsp-project-selection-unknown = プロジェクトの lsp.select で「{ $server }」が選ばれていますが、{ $language } では使えないサーバーです。代わりに既定のサーバーを使います
lsp-large-file = 言語サーバーは大きなファイルに対応していません
lsp-unavailable = この文書では言語サーバーを使えません
lsp-ready = { $server } · エラー { $errors } 件、警告 { $warnings } 件
lsp-progress-title = { $server } · { $title }
lsp-progress-title-percent = { $server } · { $title } · { $percent }%
lsp-elsewhere = このファイルの言語サーバーの機能は、別のウィンドウで動いています
lsp-origin-project = { $project } の言語サーバーを使っています

## Status bar menu and problem list.

lsp-menu = 言語サーバー
lsp-log = サーバーのログを表示
lsp-log-name = 「{ $server }」のログ
lsp-problems = 問題を表示
lsp-problems-title = 問題
lsp-no-problems = 言語サーバーから報告された問題はありません
lsp-problem-line = { $line } 行目
lsp-problems-hidden = ほかに { $count } 件の問題があります
lsp-revoke = このプロジェクトでは言語サーバーを無効にする
lsp-silence = このプロジェクトでは確認しない

## Enable prompt.

lsp-offer = 「{ $project }」で「{ $server }」を有効にしますか？
lsp-offer-project-options = このプロジェクトはサーバーのオプションを設定しています。言語サーバーは、このプロジェクトのコードを実行することがあります。
lsp-offer-trust = 言語サーバーは、このプロジェクトのコードを実行することがあります
lsp-enable = 有効にする

## Server start failures and exits.

lsp-exited = 言語サーバーが終了しました
lsp-command-empty = 言語サーバーのコマンドが空です
lsp-command-relative = 言語サーバーのコマンドは、絶対パスかプログラム名で指定してください
lsp-command-invalid = 言語サーバーのコマンドが正しくありません: { $error }
lsp-command-not-found = このコンピューターの「{ $command }」に実行ファイルがありません
lsp-host-unavailable = 言語サーバーのホストに問い合わせできません
lsp-install-window-unavailable = 選択したホストでエディターのウィンドウを開いてから、もう一度インストールしてください。
lsp-start-failed = 「{ $server }」を起動できませんでした
lsp-fell-back = 「{ $from }」を起動できませんでした: { $reason }。代わりに「{ $to }」を使えます

## Command status on the settings page.

lsp-cannot-run = 実行できません
lsp-command-missing = コマンドが見つかりません
lsp-server-detail = { $path } · { $detail }

## Formatting, code actions, and renaming.

lsp-format-failed = 言語サーバーは、このテキストを整形できませんでした
lsp-no-actions = この位置で使えるコードアクションはありません
lsp-quick-fix = クイックフィックス
lsp-diagnostic-copied = 診断をコピーしました
lsp-actions-refactor = リファクタリング
lsp-actions-other = その他
lsp-rename-hint = { common-key-enter } 変更 · Esc キャンセル
lsp-renaming = 名前を変更しています…
lsp-rename-unavailable = この位置のシンボル名は、言語サーバーでは変更できません
lsp-edit-failed = 言語サーバーの編集を適用できませんでした
lsp-missing-local = このコンピューターのログイン時の PATH に見つかりません · { $servers }
lsp-missing-wsl = WSL ディストリビューション「{ $distro }」に見つかりません · { $servers }
lsp-missing-ssh = SSH ホスト「{ $host }」に見つかりません · { $servers }
lsp-status-crashed = { $server } · 停止しました
lsp-crashed = 「{ $server }」が予期せず停止しました
lsp-launch-error = 実行ファイルのパスと、実行する権限を確認してください。
lsp-timeout-command = サーバーの応答がありません。ターミナルで「{ $command }」を実行し、ツールチェーンや版が合っているか確認してください。
lsp-timeout = サーバーの応答がありません。ターミナルでサーバーの版を表示するコマンドを実行し、ツールチェーンや版が合っているか確認してください。
lsp-invalid-capabilities = サーバーが返した機能の情報が正しくありません。サーバーを更新してみてください。
lsp-protocol-error = 言語サーバーの応答が正しくありません。サーバーを更新してみてください。
lsp-rejected = サーバーがリクエストを拒否しました。サーバーの設定とログを確認してください。
lsp-transport-error = サーバーとの通信が切れました。ログを確認してください。
lsp-exited-early = 準備が終わる前にサーバーが停止しました。
lsp-exit-code = 終了コード { $code }
lsp-show-log = ログを表示
lsp-retry = 再起動

## Language server installation.

lsp-install = インストール
lsp-install-plugin = 公式プラグインをインストール
lsp-install-server = { $server } をインストール
lsp-install-enable-terminal = ターミナルを有効にして { $server } をインストール
lsp-install-requires = 「{ $command }」の実行には { $tool } が必要です
lsp-install-path = インストールは終わりましたが、「{ $server }」が見つかりませんでした。そのフォルダーが PATH に入っているか確認してください。
lsp-install-with-terminal = ターミナルを有効にしてインストール
